"""Image transforms shared by training, evaluation, and inference."""

from torchvision import transforms

from plastic_waste_ml.config import IMAGE_MEAN, IMAGE_SIZE, IMAGE_STD


def build_train_transform() -> transforms.Compose:
    """Build stochastic augmentation and normalization for training images."""
    return transforms.Compose(
        [
            transforms.RandomResizedCrop(IMAGE_SIZE, scale=(0.8, 1.0)),
            transforms.RandomHorizontalFlip(),
            transforms.ColorJitter(
                brightness=0.15,
                contrast=0.15,
                saturation=0.1,
                hue=0.02,
            ),
            transforms.ToTensor(),
            transforms.Normalize(mean=IMAGE_MEAN, std=IMAGE_STD),
        ]
    )


def build_inference_transform() -> transforms.Compose:
    """Build deterministic preprocessing for validation, testing, and inference."""
    return transforms.Compose(
        [
            transforms.Resize(256),
            transforms.CenterCrop(IMAGE_SIZE),
            transforms.ToTensor(),
            transforms.Normalize(mean=IMAGE_MEAN, std=IMAGE_STD),
        ]
    )
