import json
from collections.abc import Mapping
from pathlib import Path
from typing import Protocol

import torch
from PIL import Image
from torchvision import transforms

from app.config import (
    CHECKPOINT_PATH,
    CLASS_MAPPING_PATH,
    CLASS_NAMES,
    CLASS_TO_INDEX,
)
from app.models import build_resnet50_classifier

IMAGE_SIZE = 224
IMAGE_MEAN = (0.485, 0.456, 0.406)
IMAGE_STD = (0.229, 0.224, 0.225)


def build_inference_transform() -> transforms.Compose:
    return transforms.Compose(
        [
            transforms.Resize(256),
            transforms.CenterCrop(IMAGE_SIZE),
            transforms.ToTensor(),
            transforms.Normalize(mean=IMAGE_MEAN, std=IMAGE_STD),
        ]
    )


class ResNet50Predictor:
    def __init__(
        self,
        model: torch.nn.Module,
        device: torch.device,
        transform: transforms.Compose,
    ) -> None:
        self._device = device
        self._model = model.to(device).eval()
        self._transform = transform

    def predict(self, image: Image.Image) -> dict[str, float]:
        image_tensor = self._transform(image).unsqueeze(0).to(self._device)
        with torch.inference_mode():
            logits = self._model(image_tensor)
            probabilities = torch.softmax(logits, dim=1).squeeze(0).cpu().tolist()
        return dict(zip(CLASS_NAMES, probabilities, strict=True))


def _validate_mapping_file(path: Path) -> None:
    if not path.is_file():
        raise FileNotFoundError(f"File urutan kelas tidak ditemukan: {path}")

    with path.open(encoding="utf-8") as mapping_file:
        mapping = json.load(mapping_file)

    if mapping.get("class_names") != list(CLASS_NAMES):
        raise ValueError(f"Urutan kelas pada {path} tidak sesuai.")
    if mapping.get("class_to_idx") != CLASS_TO_INDEX:
        raise ValueError(f"Pemetaan kelas pada {path} tidak sesuai.")


def load_predictor(
    checkpoint_path: Path = CHECKPOINT_PATH,
    mapping_path: Path = CLASS_MAPPING_PATH,
) -> ResNet50Predictor:
    if not checkpoint_path.is_file():
        raise FileNotFoundError(
            f"Checkpoint ResNet50 tidak ditemukan: {checkpoint_path}"
        )

    _validate_mapping_file(mapping_path)
    checkpoint = torch.load(checkpoint_path, map_location="cpu", weights_only=True)
    if checkpoint.get("model_name") != "resnet50":
        raise ValueError(f"Checkpoint {checkpoint_path} bukan model ResNet50.")
    if checkpoint.get("class_names") != list(CLASS_NAMES):
        raise ValueError(f"Urutan kelas checkpoint {checkpoint_path} tidak sesuai.")
    if checkpoint.get("class_to_idx") != CLASS_TO_INDEX:
        raise ValueError(f"Pemetaan kelas checkpoint {checkpoint_path} tidak sesuai.")

    model = build_resnet50_classifier()
    model.load_state_dict(checkpoint["state_dict"], strict=True)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    return ResNet50Predictor(
        model=model,
        device=device,
        transform=build_inference_transform(),
    )


class PredictorProtocol(Protocol):
    def predict(self, image: Image.Image) -> Mapping[str, float]: ...
