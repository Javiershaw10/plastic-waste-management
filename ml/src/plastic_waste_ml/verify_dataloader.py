"""Load every supported image from train, val, and test to verify the dataset."""

import argparse

from PIL import Image
from torch.utils.data import DataLoader

from plastic_waste_ml.config import (
    CLASS_NAMES,
    DATASET_ROOT,
    IMAGE_SIZE,
    OPEN_SET_CLASS_NAMES,
)
from plastic_waste_ml.datasets import PlasticWasteImageFolder, validate_class_mapping
from plastic_waste_ml.preprocessing import (
    build_inference_transform,
    build_train_transform,
)


def _keep_pil_batch(
    batch: list[tuple[Image.Image, int]],
) -> list[tuple[Image.Image, int]]:
    return batch


def verify_split(split_name: str, class_names: tuple[str, ...]) -> int:
    dataset = PlasticWasteImageFolder(
        root=str(DATASET_ROOT / split_name),
        class_names=class_names,
    )
    validate_class_mapping(dataset, split_name, class_names)
    if not dataset:
        raise ValueError(f"No supported images found in dataset/{split_name}")

    loader = DataLoader(
        dataset,
        batch_size=1,
        shuffle=False,
        num_workers=0,
        collate_fn=_keep_pil_batch,
    )
    loaded_count = 0
    observed_labels: set[int] = set()
    for batch in loader:
        for image, label in batch:
            if image.mode != "RGB":
                raise ValueError(f"Image is not RGB in dataset/{split_name}")
            if not 0 <= label < len(class_names):
                raise ValueError(f"Unexpected class label {label} in {split_name}")
            observed_labels.add(label)
            loaded_count += 1
            if loaded_count % 1000 == 0:
                print(
                    f"Loading dataset/{split_name}: {loaded_count}/{len(dataset)}",
                    flush=True,
                )

    if loaded_count != len(dataset):
        raise ValueError(
            f"Loaded {loaded_count} of {len(dataset)} images in dataset/{split_name}"
        )
    if observed_labels != set(range(len(class_names))):
        raise ValueError(f"One or more classes have no images in dataset/{split_name}")

    sample_path_by_class: dict[int, str] = {}
    for image_path, label in dataset.samples:
        sample_path_by_class.setdefault(label, image_path)
    inference_transform = build_inference_transform()
    train_transform = build_train_transform()
    for image_path in sample_path_by_class.values():
        image = dataset.loader(image_path)
        for transform in (inference_transform, train_transform):
            transformed = transform(image)
            if tuple(transformed.shape) != (3, IMAGE_SIZE, IMAGE_SIZE):
                raise ValueError(
                    f"Unexpected transformed image shape: {tuple(transformed.shape)}"
                )

    print(f"Verified dataset/{split_name}: {loaded_count} images")
    return loaded_count


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--include-non-plastic",
        action="store_true",
        help="Verify the five-class dataset including NON_PLASTIC",
    )
    args = parser.parse_args()
    class_names = OPEN_SET_CLASS_NAMES if args.include_non_plastic else CLASS_NAMES
    total = sum(
        verify_split(split_name, class_names) for split_name in ("train", "val", "test")
    )
    print(f"All splits verified: {total} images")


if __name__ == "__main__":
    main()
