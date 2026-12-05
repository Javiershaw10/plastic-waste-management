"""Model architectures for four-class plastic waste classification."""

from torch import nn
from torchvision.models import (
    MobileNet_V2_Weights,
    ResNet50_Weights,
    mobilenet_v2,
    resnet50,
)

from plastic_waste_ml.config import CLASS_NAMES


def build_custom_cnn(num_classes: int | None = None) -> nn.Module:
    """Create a compact CNN for the configured plastic classes."""
    class_count = len(CLASS_NAMES) if num_classes is None else num_classes
    return nn.Sequential(
        nn.Conv2d(3, 32, kernel_size=3, padding=1),
        nn.BatchNorm2d(32),
        nn.ReLU(inplace=True),
        nn.MaxPool2d(2),
        nn.Conv2d(32, 64, kernel_size=3, padding=1),
        nn.BatchNorm2d(64),
        nn.ReLU(inplace=True),
        nn.MaxPool2d(2),
        nn.Conv2d(64, 128, kernel_size=3, padding=1),
        nn.BatchNorm2d(128),
        nn.ReLU(inplace=True),
        nn.MaxPool2d(2),
        nn.Conv2d(128, 256, kernel_size=3, padding=1),
        nn.BatchNorm2d(256),
        nn.ReLU(inplace=True),
        nn.AdaptiveAvgPool2d((1, 1)),
        nn.Flatten(),
        nn.Dropout(p=0.3),
        nn.Linear(256, class_count),
    )


def build_resnet50(
    pretrained: bool = True,
    num_classes: int | None = None,
) -> nn.Module:
    """Create ResNet50, optionally initialized with ImageNet weights."""
    class_count = len(CLASS_NAMES) if num_classes is None else num_classes
    weights = ResNet50_Weights.DEFAULT if pretrained else None
    model = resnet50(weights=weights)
    model.fc = nn.Linear(model.fc.in_features, class_count)
    for parameter in model.parameters():
        parameter.requires_grad = False
    for parameter in model.fc.parameters():
        parameter.requires_grad = True
    return model


def build_mobilenet_v2(
    pretrained: bool = True,
    num_classes: int | None = None,
) -> nn.Module:
    """Create MobileNetV2, optionally initialized with ImageNet weights."""
    class_count = len(CLASS_NAMES) if num_classes is None else num_classes
    weights = MobileNet_V2_Weights.DEFAULT if pretrained else None
    model = mobilenet_v2(weights=weights)
    classifier = model.classifier[-1]
    if not isinstance(classifier, nn.Linear):
        raise TypeError("MobileNetV2's final classifier layer must be linear")
    model.classifier[-1] = nn.Linear(classifier.in_features, class_count)
    for parameter in model.features.parameters():
        parameter.requires_grad = False
    return model


def set_training_mode(model: nn.Module, training: bool) -> None:
    """Keep frozen feature-extractor batch normalization layers in eval mode."""
    model.train(training)
    if not training:
        return
    for module in model.modules():
        if isinstance(
            module,
            (nn.BatchNorm1d, nn.BatchNorm2d, nn.BatchNorm3d),
        ) and all(
            not parameter.requires_grad
            for parameter in module.parameters(recurse=False)
        ):
            module.eval()


def build_model(
    model_name: str,
    pretrained: bool = True,
    num_classes: int | None = None,
) -> nn.Module:
    """Build a classifier that returns raw logits for CrossEntropyLoss."""
    class_count = len(CLASS_NAMES) if num_classes is None else num_classes
    if class_count <= 0:
        raise ValueError("num_classes must be greater than zero")
    if model_name == "custom_cnn":
        return build_custom_cnn(num_classes=class_count)
    if model_name == "resnet50":
        return build_resnet50(pretrained=pretrained, num_classes=class_count)
    if model_name == "mobilenet_v2":
        return build_mobilenet_v2(pretrained=pretrained, num_classes=class_count)
    raise ValueError(f"Unsupported model: {model_name}")
