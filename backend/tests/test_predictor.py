import json

import pytest
import torch
from PIL import Image
from torch import nn

import app.services.predictor as predictor_module
from app.config import CHECKPOINT_PATH, CLASS_MAPPING_PATH, OPEN_SET_CLASS_NAMES


def test_load_predictor_supports_open_set_checkpoint(tmp_path, monkeypatch):
    class TinyClassifier(nn.Module):
        def __init__(self, num_classes: int) -> None:
            super().__init__()
            self.pool = nn.AdaptiveAvgPool2d((1, 1))
            self.classifier = nn.Linear(3, num_classes)

        def forward(self, image: torch.Tensor) -> torch.Tensor:
            return self.classifier(self.pool(image).flatten(1))

    def build_classifier(num_classes: int) -> TinyClassifier:
        return TinyClassifier(num_classes)

    monkeypatch.setattr(
        predictor_module,
        "build_resnet50_classifier",
        build_classifier,
    )
    monkeypatch.setattr(torch.cuda, "is_available", lambda: False)

    class_to_index = {
        class_name: index for index, class_name in enumerate(OPEN_SET_CLASS_NAMES)
    }
    checkpoint_path = tmp_path / "resnet50_open_set_best.pth"
    mapping_path = tmp_path / "resnet50_open_set_classes.json"
    torch.save(
        {
            "model_name": "resnet50",
            "state_dict": build_classifier(len(OPEN_SET_CLASS_NAMES)).state_dict(),
            "class_names": list(OPEN_SET_CLASS_NAMES),
            "class_to_idx": class_to_index,
        },
        checkpoint_path,
    )
    mapping_path.write_text(
        json.dumps(
            {
                "class_names": list(OPEN_SET_CLASS_NAMES),
                "class_to_idx": class_to_index,
            }
        ),
        encoding="utf-8",
    )

    predictor = predictor_module.load_predictor(checkpoint_path, mapping_path)
    probabilities = predictor.predict(Image.new("RGB", (32, 24), color=(50, 90, 120)))

    assert tuple(probabilities) == OPEN_SET_CLASS_NAMES
    assert sum(probabilities.values()) == pytest.approx(1.0)


def test_default_checkpoint_loads_five_classes():
    assert CHECKPOINT_PATH.name == "resnet50_open_set_best.pth"
    assert CLASS_MAPPING_PATH.name == "resnet50_open_set_classes.json"

    predictor = predictor_module.load_predictor()
    probabilities = predictor.predict(Image.new("RGB", (32, 24)))

    assert tuple(probabilities) == OPEN_SET_CLASS_NAMES
