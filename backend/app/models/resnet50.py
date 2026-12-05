from torch import nn
from torchvision.models import resnet50

from app.config import CLASS_NAMES


def build_resnet50_classifier(num_classes: int = len(CLASS_NAMES)) -> nn.Module:
    if num_classes <= 0:
        raise ValueError("num_classes must be greater than zero")
    model = resnet50(weights=None)
    model.fc = nn.Linear(model.fc.in_features, num_classes)
    return model
