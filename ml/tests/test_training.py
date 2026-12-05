import pytest
from plastic_waste_ml.train import _build_class_weights


def test_class_weights_balance_uneven_class_counts():
    weights = _build_class_weights([0, 0, 1, 1, 1, 1], class_count=2)

    assert weights[0].item() == pytest.approx(1.5)
    assert weights[1].item() == pytest.approx(0.75)
    assert weights[0].item() * 2 == pytest.approx(weights[1].item() * 4)


def test_class_weights_reject_missing_classes():
    with pytest.raises(ValueError, match="Every configured class"):
        _build_class_weights([0, 0, 0], class_count=2)
