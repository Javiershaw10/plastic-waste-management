from torch import nn
from torchvision.models import resnet50

from app.config import CLASS_NAMES


def build_resnet50_classifier() -> nn.Module:
    model = resnet50(weights=None)
    model.fc = nn.Linear(model.fc.in_features, len(CLASS_NAMES))
    return model
