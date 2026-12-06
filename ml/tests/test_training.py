import pytest
import torch
from plastic_waste_ml.train import _build_class_weights, _load_resume_checkpoint


def test_class_weights_balance_uneven_class_counts():
    weights = _build_class_weights([0, 0, 1, 1, 1, 1], class_count=2)

    assert weights[0].item() == pytest.approx(1.5)
    assert weights[1].item() == pytest.approx(0.75)
    assert weights[0].item() * 2 == pytest.approx(weights[1].item() * 4)


def test_class_weights_reject_missing_classes():
    with pytest.raises(ValueError, match="Every configured class"):
        _build_class_weights([0, 0, 0], class_count=2)


def test_load_resume_checkpoint_accepts_matching_classes(tmp_path):
    checkpoint_path = tmp_path / "checkpoint.pth"
    torch.save(
        {
            "model_name": "resnet50",
            "state_dict": {},
            "class_names": ["HDPE", "PET"],
            "class_to_idx": {"HDPE": 0, "PET": 1},
            "epoch": 8,
            "val_f1_macro": 0.9,
            "val_accuracy": 0.9,
        },
        checkpoint_path,
    )

    checkpoint = _load_resume_checkpoint(
        checkpoint_path,
        "resnet50",
        ("HDPE", "PET"),
    )

    assert checkpoint["epoch"] == 8


def test_load_resume_checkpoint_rejects_mismatched_classes(tmp_path):
    checkpoint_path = tmp_path / "checkpoint.pth"
    torch.save(
        {
            "model_name": "resnet50",
            "state_dict": {},
            "class_names": ["HDPE", "PET"],
            "class_to_idx": {"HDPE": 0, "PET": 1},
            "epoch": 8,
            "val_f1_macro": 0.9,
            "val_accuracy": 0.9,
        },
        checkpoint_path,
    )

    with pytest.raises(ValueError, match="unexpected class order"):
        _load_resume_checkpoint(checkpoint_path, "resnet50", ("HDPE", "PET", "PP"))
