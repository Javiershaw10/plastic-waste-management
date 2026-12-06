"""Train a plastic waste classifier and save its best validation checkpoint."""

import argparse
import json
import random
from datetime import datetime
from itertools import islice
from pathlib import Path
from typing import Any

import torch
from sklearn.metrics import accuracy_score, f1_score
from torch import nn
from torch.utils.data import DataLoader
from tqdm import tqdm

from plastic_waste_ml.config import (
    BATCH_SIZE,
    CLASS_NAMES,
    DATASET_ROOT,
    NON_PLASTIC_CLASS_NAME,
    OPEN_SET_CLASS_NAMES,
    PROJECT_ROOT,
)
from plastic_waste_ml.datasets import PlasticWasteImageFolder, validate_class_mapping
from plastic_waste_ml.models import build_model, set_training_mode
from plastic_waste_ml.preprocessing import (
    build_inference_transform,
    build_train_transform,
)

MODEL_NAMES = ("custom_cnn", "resnet50", "mobilenet_v2")
LEARNING_RATES = {
    "custom_cnn": 1e-3,
    "resnet50": 1e-4,
    "mobilenet_v2": 1e-4,
}
SEED = 42


def _validate_dataset(
    dataset: PlasticWasteImageFolder,
    split_name: str,
    class_names: tuple[str, ...],
) -> None:
    validate_class_mapping(dataset, split_name, class_names)
    if not dataset:
        raise ValueError(f"No images found in dataset/{split_name}")


def _build_optimizer(model: nn.Module, model_name: str) -> torch.optim.AdamW:
    trainable_parameters = [
        parameter for parameter in model.parameters() if parameter.requires_grad
    ]
    if not trainable_parameters:
        raise ValueError(f"Model {model_name} has no trainable parameters")
    return torch.optim.AdamW(
        trainable_parameters,
        lr=LEARNING_RATES[model_name],
    )


def _build_class_weights(targets: list[int], class_count: int) -> torch.Tensor:
    if class_count <= 0:
        raise ValueError("class_count must be greater than zero")
    if not targets:
        raise ValueError("Cannot calculate class weights without training samples")

    counts = torch.bincount(
        torch.tensor(targets, dtype=torch.long),
        minlength=class_count,
    )
    if torch.any(counts == 0):
        raise ValueError("Every configured class must have training samples")
    return counts.sum() / (class_count * counts)


def _run_epoch(
    model: nn.Module,
    loader: DataLoader,
    criterion: nn.Module,
    device: torch.device,
    scaler: torch.amp.GradScaler,
    progress_description: str,
    class_names: tuple[str, ...],
    optimizer: torch.optim.Optimizer | None = None,
    max_batches: int | None = None,
    amp_enabled: bool = False,
) -> dict[str, float]:
    is_training = optimizer is not None
    set_training_mode(model, is_training)
    total_loss = 0.0
    correct = 0
    targets: list[int] = []
    predictions: list[int] = []
    sample_count = 0

    batch_count = len(loader) if max_batches is None else min(len(loader), max_batches)
    batches = islice(loader, batch_count)
    progress = tqdm(
        batches,
        total=batch_count,
        desc=progress_description,
        unit="batch",
        dynamic_ncols=True,
        leave=True,
    )
    for images, labels in progress:
        images = images.to(device)
        labels = labels.to(device)
        if optimizer is not None:
            optimizer.zero_grad(set_to_none=True)

        with torch.set_grad_enabled(is_training):
            with torch.amp.autocast(
                device_type=device.type,
                enabled=amp_enabled,
            ):
                outputs = model(images)
                loss = criterion(outputs, labels)
            if optimizer is not None:
                scaler.scale(loss).backward()
                scaler.step(optimizer)
                scaler.update()

        batch_size = labels.size(0)
        total_loss += loss.item() * batch_size
        batch_predictions = outputs.argmax(dim=1)
        correct += (batch_predictions == labels).sum().item()
        targets.extend(labels.detach().cpu().tolist())
        predictions.extend(batch_predictions.detach().cpu().tolist())
        sample_count += batch_size
        progress.set_postfix(
            loss=f"{total_loss / sample_count:.4f}",
            accuracy=f"{correct / sample_count:.3f}",
        )

    if sample_count == 0:
        raise ValueError(
            "No batches were processed; check the dataset and --max-batches"
        )
    return {
        "loss": total_loss / sample_count,
        "accuracy": accuracy_score(targets, predictions),
        "f1_macro": f1_score(
            targets,
            predictions,
            labels=list(range(len(class_names))),
            average="macro",
            zero_division=0,
        ),
        "samples": sample_count,
    }


def _save_json(path: Path, payload: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as file:
        json.dump(payload, file, indent=2)
        file.write("\n")


def _load_resume_checkpoint(
    path: Path,
    model_name: str,
    class_names: tuple[str, ...],
) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(f"Resume checkpoint not found: {path}")
    checkpoint = torch.load(path, map_location="cpu", weights_only=True)
    if not isinstance(checkpoint, dict):
        raise ValueError(f"Checkpoint {path} must contain a mapping")
    if checkpoint.get("model_name") != model_name:
        raise ValueError(f"Checkpoint {path} does not contain model {model_name}")
    class_to_idx = {class_name: index for index, class_name in enumerate(class_names)}
    if checkpoint.get("class_names") != list(class_names):
        raise ValueError(f"Checkpoint {path} has an unexpected class order")
    if checkpoint.get("class_to_idx") != class_to_idx:
        raise ValueError(f"Checkpoint {path} has an unexpected label mapping")
    if not isinstance(checkpoint.get("epoch"), int) or checkpoint["epoch"] < 1:
        raise ValueError(f"Checkpoint {path} has an invalid epoch")
    if not isinstance(checkpoint.get("state_dict"), dict):
        raise ValueError(f"Checkpoint {path} does not contain model weights")
    if not isinstance(checkpoint.get("val_f1_macro"), (int, float)):
        raise ValueError(f"Checkpoint {path} does not contain validation F1")
    if not isinstance(checkpoint.get("val_accuracy"), (int, float)):
        raise ValueError(f"Checkpoint {path} does not contain validation accuracy")
    return checkpoint


def train(
    model_name: str,
    epochs: int,
    max_batches: int | None = None,
    batch_size: int = BATCH_SIZE,
    pretrained: bool = True,
    include_non_plastic: bool = False,
    resume: bool = False,
) -> Path:
    """Train a model and return the path to its best checkpoint."""
    if model_name not in MODEL_NAMES:
        raise ValueError(f"model_name must be one of {MODEL_NAMES}")
    if epochs <= 0:
        raise ValueError("epochs must be greater than zero")
    if max_batches is not None and max_batches <= 0:
        raise ValueError("max_batches must be greater than zero")
    if batch_size <= 0:
        raise ValueError("batch_size must be greater than zero")

    class_names = OPEN_SET_CLASS_NAMES if include_non_plastic else CLASS_NAMES
    random.seed(SEED)
    torch.manual_seed(SEED)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(SEED)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    amp_enabled = device.type == "cuda"
    if amp_enabled:
        torch.backends.cudnn.benchmark = True

    train_dataset = PlasticWasteImageFolder(
        root=str(DATASET_ROOT / "train"),
        transform=build_train_transform(),
        class_names=class_names,
    )
    val_dataset = PlasticWasteImageFolder(
        root=str(DATASET_ROOT / "val"),
        transform=build_inference_transform(),
        class_names=class_names,
    )
    _validate_dataset(train_dataset, "train", class_names)
    _validate_dataset(val_dataset, "val", class_names)

    generator = torch.Generator().manual_seed(SEED)
    train_loader = DataLoader(
        train_dataset,
        batch_size=batch_size,
        shuffle=True,
        num_workers=0,
        pin_memory=device.type == "cuda",
        generator=generator,
    )
    val_loader = DataLoader(
        val_dataset,
        batch_size=batch_size,
        shuffle=False,
        num_workers=0,
        pin_memory=device.type == "cuda",
    )

    class_weights = (
        _build_class_weights(train_dataset.targets, len(class_names)).to(device)
        if include_non_plastic
        else None
    )
    if class_weights is not None:
        class_counts = torch.bincount(
            torch.tensor(train_dataset.targets, dtype=torch.long),
            minlength=len(class_names),
        )
        print(
            "Class counts: "
            + ", ".join(
                f"{class_name}={count}"
                for class_name, count in zip(
                    class_names,
                    class_counts.tolist(),
                    strict=True,
                )
            ),
            flush=True,
        )
        print(
            "Class weights: "
            + ", ".join(
                f"{class_name}={weight:.4f}"
                for class_name, weight in zip(
                    class_names,
                    class_weights.tolist(),
                    strict=True,
                )
            ),
            flush=True,
        )

    model = build_model(
        model_name,
        pretrained=pretrained,
        num_classes=len(class_names),
    ).to(device)
    trainable_parameter_count = sum(
        parameter.numel() for parameter in model.parameters() if parameter.requires_grad
    )
    print(
        f"Device: {device}; AMP: {amp_enabled}; "
        f"trainable parameters: {trainable_parameter_count}",
        flush=True,
    )
    criterion = nn.CrossEntropyLoss(weight=class_weights)
    optimizer = _build_optimizer(model, model_name)
    scaler = torch.amp.GradScaler("cuda", enabled=amp_enabled)
    scheduler = torch.optim.lr_scheduler.ReduceLROnPlateau(
        optimizer,
        mode="max",
        factor=0.5,
        patience=2,
        min_lr=1e-6,
    )
    checkpoint_dir = PROJECT_ROOT / "ml" / "models"
    checkpoint_dir.mkdir(parents=True, exist_ok=True)
    artifact_name = f"{model_name}_open_set" if include_non_plastic else model_name
    checkpoint_path = checkpoint_dir / f"{artifact_name}_best.pth"
    label_mapping_path = checkpoint_dir / f"{artifact_name}_classes.json"
    history_path = (
        PROJECT_ROOT
        / "ml"
        / "experiments"
        / f"{artifact_name}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    )

    history: list[dict[str, Any]] = []
    best_validation_metrics = (-1.0, -1.0)
    start_epoch = 1
    if resume:
        checkpoint = _load_resume_checkpoint(
            checkpoint_path,
            model_name,
            class_names,
        )
        model.load_state_dict(checkpoint["state_dict"])
        completed_epoch = checkpoint["epoch"]
        if completed_epoch >= epochs:
            raise ValueError(
                f"Checkpoint is already at epoch {completed_epoch}; "
                f"--epochs must be greater than {completed_epoch} to resume"
            )
        start_epoch = completed_epoch + 1
        best_validation_metrics = (
            float(checkpoint["val_f1_macro"]),
            float(checkpoint["val_accuracy"]),
        )
        print(
            f"Loaded best checkpoint from epoch {completed_epoch}; "
            f"continuing at epoch {start_epoch}/{epochs}. "
            "Optimizer state will be reinitialized.",
            flush=True,
        )

    for epoch in range(start_epoch, epochs + 1):
        train_metrics = _run_epoch(
            model,
            train_loader,
            criterion,
            device,
            scaler,
            f"train {epoch}/{epochs}",
            class_names,
            optimizer=optimizer,
            max_batches=max_batches,
            amp_enabled=amp_enabled,
        )
        val_metrics = _run_epoch(
            model,
            val_loader,
            criterion,
            device,
            scaler,
            f"val   {epoch}/{epochs}",
            class_names,
            max_batches=max_batches,
            amp_enabled=amp_enabled,
        )
        epoch_metrics = {
            "epoch": epoch,
            "train_loss": train_metrics["loss"],
            "train_accuracy": train_metrics["accuracy"],
            "train_f1_macro": train_metrics["f1_macro"],
            "train_samples": int(train_metrics["samples"]),
            "val_loss": val_metrics["loss"],
            "val_accuracy": val_metrics["accuracy"],
            "val_f1_macro": val_metrics["f1_macro"],
            "val_samples": int(val_metrics["samples"]),
            "learning_rate": optimizer.param_groups[0]["lr"],
        }
        history.append(epoch_metrics)
        epoch_learning_rate = optimizer.param_groups[0]["lr"]
        scheduler.step(val_metrics["f1_macro"])
        print(
            f"Epoch {epoch}/{epochs} "
            f"train_loss={train_metrics['loss']:.4f} "
            f"train_accuracy={train_metrics['accuracy']:.4f} "
            f"val_loss={val_metrics['loss']:.4f} "
            f"val_accuracy={val_metrics['accuracy']:.4f} "
            f"val_f1_macro={val_metrics['f1_macro']:.4f} "
            f"lr={epoch_learning_rate:.2g}",
            flush=True,
        )

        validation_metrics = (
            val_metrics["f1_macro"],
            val_metrics["accuracy"],
        )
        if validation_metrics > best_validation_metrics:
            best_validation_metrics = validation_metrics
            torch.save(
                {
                    "model_name": model_name,
                    "state_dict": model.state_dict(),
                    "class_names": list(class_names),
                    "class_to_idx": {
                        class_name: index
                        for index, class_name in enumerate(class_names)
                    },
                    "pretrained": pretrained,
                    "epoch": epoch,
                    "val_f1_macro": val_metrics["f1_macro"],
                    "val_accuracy": val_metrics["accuracy"],
                },
                checkpoint_path,
            )
            _save_json(
                label_mapping_path,
                {
                    "class_names": list(class_names),
                    "class_to_idx": {
                        class_name: index
                        for index, class_name in enumerate(class_names)
                    },
                },
            )

    _save_json(
        history_path,
        {
            "model": model_name,
            "artifact": artifact_name,
            "class_names": list(class_names),
            "epochs": epochs,
            "max_batches": max_batches,
            "batch_size": batch_size,
            "pretrained": pretrained,
            "device": str(device),
            "best_val_f1_macro": best_validation_metrics[0],
            "best_val_accuracy": best_validation_metrics[1],
            "resumed_from_epoch": start_epoch - 1 if resume else None,
            "history": history,
        },
    )
    print(f"Best checkpoint: {checkpoint_path}")
    print(f"Label mapping: {label_mapping_path}")
    print(f"Training history: {history_path}")
    return checkpoint_path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", required=True, choices=MODEL_NAMES)
    parser.add_argument("--epochs", type=int, default=10)
    parser.add_argument(
        "--max-batches",
        type=int,
        help="Limit train and validation batches per epoch for a quick dry-run",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=BATCH_SIZE,
        help=f"Batch size (default: {BATCH_SIZE})",
    )
    parser.add_argument(
        "--no-pretrained",
        action="store_false",
        dest="pretrained",
        help="Skip ImageNet weights (useful for offline smoke tests)",
    )
    parser.add_argument(
        "--include-non-plastic",
        action="store_true",
        help=(
            f"Train a separate five-class model including "
            f"{NON_PLASTIC_CLASS_NAME}; requires its folder in train and val"
        ),
    )
    parser.add_argument(
        "--resume",
        action="store_true",
        help=(
            "Continue from the best saved checkpoint; --epochs is the total target "
            "and optimizer state is reinitialized"
        ),
    )
    parser.set_defaults(pretrained=True)
    args = parser.parse_args()
    train(
        model_name=args.model,
        epochs=args.epochs,
        max_batches=args.max_batches,
        batch_size=args.batch_size,
        pretrained=args.pretrained,
        include_non_plastic=args.include_non_plastic,
        resume=args.resume,
    )


if __name__ == "__main__":
    main()
