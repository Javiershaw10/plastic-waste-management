"""Evaluate saved classifiers on the held-out test split."""

import argparse
import csv
import json
from pathlib import Path
from typing import Any

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import torch
from sklearn.metrics import (
    ConfusionMatrixDisplay,
    accuracy_score,
    confusion_matrix,
    precision_recall_fscore_support,
)
from torch.utils.data import DataLoader

from plastic_waste_ml.config import (
    BATCH_SIZE,
    CLASS_NAMES,
    CLASS_TO_INDEX,
    DATASET_ROOT,
    PROJECT_ROOT,
)
from plastic_waste_ml.datasets import PlasticWasteImageFolder, validate_class_mapping
from plastic_waste_ml.models import build_model
from plastic_waste_ml.preprocessing import build_inference_transform
from plastic_waste_ml.train import MODEL_NAMES


def _load_checkpoint(path: Path, model_name: str) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(
            f"Checkpoint not found: {path}. Train {model_name} before evaluation."
        )
    checkpoint = torch.load(path, map_location="cpu", weights_only=True)
    if checkpoint.get("model_name") != model_name:
        raise ValueError(f"Checkpoint {path} does not contain model {model_name}")
    if checkpoint.get("class_names") != list(CLASS_NAMES):
        raise ValueError(f"Checkpoint {path} has an unexpected class order")
    if checkpoint.get("class_to_idx") != CLASS_TO_INDEX:
        raise ValueError(f"Checkpoint {path} has an unexpected label mapping")
    mapping_path = path.with_name(f"{model_name}_classes.json")
    if not mapping_path.is_file():
        raise FileNotFoundError(f"Label mapping not found: {mapping_path}")
    with mapping_path.open(encoding="utf-8") as file:
        mapping = json.load(file)
    if mapping.get("class_names") != list(CLASS_NAMES):
        raise ValueError(f"Label mapping {mapping_path} has an unexpected class order")
    if mapping.get("class_to_idx") != CLASS_TO_INDEX:
        raise ValueError(f"Label mapping {mapping_path} does not match configuration")
    return checkpoint


def _predict(
    model: torch.nn.Module,
    loader: DataLoader,
    device: torch.device,
    max_batches: int | None,
) -> tuple[list[int], list[int]]:
    targets: list[int] = []
    predictions: list[int] = []
    model.eval()
    with torch.inference_mode():
        for batch_index, (images, labels) in enumerate(loader):
            if max_batches is not None and batch_index >= max_batches:
                break
            outputs = model(images.to(device))
            targets.extend(labels.tolist())
            predictions.extend(outputs.argmax(dim=1).cpu().tolist())
    if not targets:
        raise ValueError("No test batches were processed; check the dataset and --max-batches")
    return targets, predictions


def _write_comparison(rows: list[dict[str, Any]], report_dir: Path) -> None:
    columns = (
        "model",
        "accuracy",
        "precision_macro",
        "recall_macro",
        "f1_macro",
        "samples",
    )
    csv_path = report_dir / "model_comparison.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=columns)
        writer.writeheader()
        writer.writerows(rows)

    markdown_path = report_dir / "model_comparison.md"
    with markdown_path.open("w", encoding="utf-8") as file:
        file.write("| Model | Accuracy | Precision (macro) | Recall (macro) | F1 (macro) | Samples |\n")
        file.write("|---|---:|---:|---:|---:|---:|\n")
        for row in rows:
            file.write(
                f"| {row['model']} | {row['accuracy']:.4f} "
                f"| {row['precision_macro']:.4f} | {row['recall_macro']:.4f} "
                f"| {row['f1_macro']:.4f} | {row['samples']} |\n"
            )


def evaluate(
    model_names: list[str] | tuple[str, ...] = MODEL_NAMES,
    max_batches: int | None = None,
    batch_size: int = BATCH_SIZE,
) -> list[dict[str, Any]]:
    """Evaluate models, save confusion matrices, and write comparison tables."""
    if not model_names:
        raise ValueError("At least one model must be selected")
    if len(set(model_names)) != len(model_names):
        raise ValueError("Model names must not contain duplicates")
    if any(model_name not in MODEL_NAMES for model_name in model_names):
        raise ValueError(f"model_names must be selected from {MODEL_NAMES}")
    if max_batches is not None and max_batches <= 0:
        raise ValueError("max_batches must be greater than zero")
    if batch_size <= 0:
        raise ValueError("batch_size must be greater than zero")

    dataset = PlasticWasteImageFolder(
        root=str(DATASET_ROOT / "test"),
        transform=build_inference_transform(),
    )
    validate_class_mapping(dataset, "test")
    if not dataset:
        raise ValueError("No images found in dataset/test")
    loader = DataLoader(
        dataset,
        batch_size=batch_size,
        shuffle=False,
        num_workers=0,
        pin_memory=torch.cuda.is_available(),
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model_dir = PROJECT_ROOT / "ml" / "models"
    report_dir = PROJECT_ROOT / "ml" / "reports"
    report_dir.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, Any]] = []

    for model_name in model_names:
        checkpoint_path = model_dir / f"{model_name}_best.pth"
        checkpoint = _load_checkpoint(checkpoint_path, model_name)
        model = build_model(model_name, pretrained=False)
        model.load_state_dict(checkpoint["state_dict"])
        model.to(device)
        targets, predictions = _predict(model, loader, device, max_batches)
        precision, recall, f1, _ = precision_recall_fscore_support(
            targets,
            predictions,
            labels=list(range(len(CLASS_NAMES))),
            average="macro",
            zero_division=0,
        )
        row = {
            "model": model_name,
            "accuracy": accuracy_score(targets, predictions),
            "precision_macro": precision,
            "recall_macro": recall,
            "f1_macro": f1,
            "samples": len(targets),
        }
        rows.append(row)

        matrix = confusion_matrix(
            targets,
            predictions,
            labels=list(range(len(CLASS_NAMES))),
        )
        display = ConfusionMatrixDisplay(
            confusion_matrix=matrix,
            display_labels=CLASS_NAMES,
        )
        figure, axis = plt.subplots(figsize=(7, 6))
        display.plot(ax=axis, cmap="Blues", colorbar=False, values_format="d")
        axis.set_title(f"Confusion Matrix - {model_name}")
        figure.tight_layout()
        figure.savefig(report_dir / f"confusion_matrix_{model_name}.png", dpi=150)
        plt.close(figure)
        print(
            f"{model_name}: accuracy={row['accuracy']:.4f}, "
            f"precision={precision:.4f}, recall={recall:.4f}, "
            f"f1={f1:.4f}, samples={len(targets)}"
        )

    _write_comparison(rows, report_dir)
    print(f"Comparison table: {report_dir / 'model_comparison.csv'}")
    return rows


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--model",
        choices=MODEL_NAMES,
        action="append",
        help="Evaluate a specific model; repeat to select multiple (default: all)",
    )
    parser.add_argument(
        "--max-batches",
        type=int,
        help="Limit test batches for a quick dry-run; omit for full test evaluation",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=BATCH_SIZE,
        help=f"Batch size (default: {BATCH_SIZE})",
    )
    args = parser.parse_args()
    evaluate(
        model_names=args.model or MODEL_NAMES,
        max_batches=args.max_batches,
        batch_size=args.batch_size,
    )


if __name__ == "__main__":
    main()
