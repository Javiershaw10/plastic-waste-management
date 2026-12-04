"""Shared configuration for model training and image inference."""

from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[3]
DATASET_ROOT = PROJECT_ROOT / "dataset"

CLASS_NAMES = ("HDPE", "PET", "PP", "PS")
CLASS_TO_INDEX = {class_name: index for index, class_name in enumerate(CLASS_NAMES)}

IMAGE_SIZE = 224
IMAGE_MEAN = (0.485, 0.456, 0.406)
IMAGE_STD = (0.229, 0.224, 0.225)

TEST_SPLIT_RATIO = 0.15
SPLIT_RANDOM_SEED = 42
BATCH_SIZE = 64

IMAGE_EXTENSIONS = {".bmp", ".jpeg", ".jpg", ".png", ".tif", ".tiff", ".webp"}
