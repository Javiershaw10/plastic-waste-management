"""Move a stratified, source-grouped subset of train/val images to dataset/test."""

import argparse
import random
import re
import shutil
from collections import defaultdict
from pathlib import Path

from plastic_waste_ml.config import (
    CLASS_NAMES,
    DATASET_ROOT,
    IMAGE_EXTENSIONS,
    NON_PLASTIC_CLASS_NAME,
    SPLIT_RANDOM_SEED,
    TEST_SPLIT_RATIO,
)

_AUGMENTATION_SUFFIXES = (
    re.compile(r"_rotate_degree\d+$"),
    re.compile(r"_add_blur$"),
    re.compile(r"_change_brightness$"),
    re.compile(r"_change_contrast$"),
    re.compile(r"_combination_[+-]saturate-bright$"),
    re.compile(r"_flip_horizontal$"),
    re.compile(r"_sharpen$"),
)


def _source_group(image_path: Path) -> str:
    """Remove known augmentation suffixes to keep variants of a source together."""
    group = image_path.stem
    while True:
        shortened = next(
            (
                pattern.sub("", group)
                for pattern in _AUGMENTATION_SUFFIXES
                if pattern.search(group)
            ),
            group,
        )
        if shortened == group:
            return group
        group = shortened


def _collect_groups(
    dataset_root: Path,
    class_names: tuple[str, ...] = CLASS_NAMES,
) -> dict[str, dict[str, list[Path]]]:
    groups_by_class: dict[str, dict[str, list[Path]]] = {}
    for class_name in class_names:
        groups: dict[str, list[Path]] = defaultdict(list)
        for split in ("train", "val"):
            class_dir = dataset_root / split / class_name
            if not class_dir.is_dir():
                raise FileNotFoundError(
                    f"Dataset class directory not found: {class_dir}"
                )
            for image_path in class_dir.iterdir():
                if (
                    image_path.is_file()
                    and image_path.suffix.lower() in IMAGE_EXTENSIONS
                ):
                    groups[_source_group(image_path)].append(image_path)
        if not groups:
            raise ValueError(f"No supported images found for class {class_name}")
        groups_by_class[class_name] = dict(groups)
    return groups_by_class


def prepare_test_split(
    dataset_root: Path,
    test_ratio: float = TEST_SPLIT_RATIO,
    random_seed: int = SPLIT_RANDOM_SEED,
    apply: bool = False,
    include_non_plastic: bool = False,
) -> dict[str, tuple[int, int]]:
    """Plan or apply a per-class source-grouped split; return (groups, images)."""
    if not 0 < test_ratio < 1:
        raise ValueError("test_ratio must be greater than 0 and less than 1")

    test_root = dataset_root / "test"
    class_names = (NON_PLASTIC_CLASS_NAME,) if include_non_plastic else CLASS_NAMES
    existing_test_images = (
        test_root / NON_PLASTIC_CLASS_NAME if include_non_plastic else test_root
    )
    if existing_test_images.exists() and any(
        path.is_file() and path.suffix.lower() in IMAGE_EXTENSIONS
        for path in existing_test_images.rglob("*")
    ):
        raise FileExistsError(
            f"{existing_test_images} is not empty; refusing to overwrite existing test images"
        )

    groups_by_class = _collect_groups(dataset_root, class_names)
    selected_by_class: dict[str, list[Path]] = {}
    summary: dict[str, tuple[int, int]] = {}

    for class_index, class_name in enumerate(class_names):
        groups = groups_by_class[class_name]
        group_names = sorted(groups)
        selected_count = max(1, round(len(group_names) * test_ratio))
        if selected_count >= len(group_names):
            raise ValueError(f"Not enough source groups to split class {class_name}")
        selected_groups = set(
            random.Random(random_seed + class_index).sample(group_names, selected_count)
        )
        selected_files = [
            image_path
            for group_name in sorted(selected_groups)
            for image_path in groups[group_name]
        ]
        selected_by_class[class_name] = selected_files
        summary[class_name] = (len(selected_groups), len(selected_files))

    if apply:
        for class_name in class_names:
            destination_dir = test_root / class_name
            destination_dir.mkdir(parents=True, exist_ok=True)
            for source_path in selected_by_class[class_name]:
                destination = destination_dir / source_path.name
                if destination.exists():
                    raise FileExistsError(f"Refusing to overwrite {destination}")
                shutil.move(str(source_path), str(destination))

    return summary


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--dataset-root",
        type=Path,
        default=DATASET_ROOT,
        help="Dataset directory containing train, val, and test",
    )
    parser.add_argument(
        "--test-ratio",
        type=float,
        default=TEST_SPLIT_RATIO,
        help="Fraction of source groups per class to reserve for test (default: 0.15)",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=SPLIT_RANDOM_SEED,
        help="Random seed used for reproducible stratified selection",
    )
    parser.add_argument(
        "--apply",
        action="store_true",
        help="Move selected images to test; without this flag only print the plan",
    )
    parser.add_argument(
        "--include-non-plastic",
        action="store_true",
        help=(
            "Prepare only the NON_PLASTIC test split while preserving the existing "
            "plastic test folders"
        ),
    )
    args = parser.parse_args()

    summary = prepare_test_split(
        dataset_root=args.dataset_root,
        test_ratio=args.test_ratio,
        random_seed=args.seed,
        apply=args.apply,
        include_non_plastic=args.include_non_plastic,
    )
    action = "Prepared" if args.apply else "Planned"
    for class_name, (group_count, image_count) in summary.items():
        print(
            f"{action} {class_name}: {group_count} source groups, {image_count} images"
        )
    if not args.apply:
        print("Dry run only. Re-run with --apply to move the selected files.")


if __name__ == "__main__":
    main()
