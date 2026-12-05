import pytest
from PIL import Image
from plastic_waste_ml.config import CLASS_NAMES, OPEN_SET_CLASS_NAMES
from plastic_waste_ml.datasets import PlasticWasteImageFolder, validate_class_mapping
from plastic_waste_ml.prepare_test_split import prepare_test_split


def _create_class_images(root, class_names):
    for class_name in class_names:
        class_directory = root / class_name
        class_directory.mkdir(parents=True)
        Image.new("RGB", (8, 8), color=(30, 120, 60)).save(
            class_directory / "sample.png"
        )


def test_image_folder_supports_open_set_class_mapping(tmp_path):
    _create_class_images(tmp_path, OPEN_SET_CLASS_NAMES)

    dataset = PlasticWasteImageFolder(
        root=str(tmp_path),
        class_names=OPEN_SET_CLASS_NAMES,
    )
    validate_class_mapping(dataset, "test", OPEN_SET_CLASS_NAMES)

    assert tuple(dataset.classes) == OPEN_SET_CLASS_NAMES
    assert dataset.class_to_idx == {
        class_name: index for index, class_name in enumerate(OPEN_SET_CLASS_NAMES)
    }


def test_image_folder_reports_missing_non_plastic_directory(tmp_path):
    _create_class_images(tmp_path, CLASS_NAMES)

    with pytest.raises(ValueError, match="NON_PLASTIC"):
        PlasticWasteImageFolder(
            root=str(tmp_path),
            class_names=OPEN_SET_CLASS_NAMES,
        )


def test_open_set_test_split_preserves_existing_plastic_test_images(tmp_path):
    for split in ("train", "val"):
        _create_class_images(
            tmp_path / split,
            ("NON_PLASTIC",),
        )
        class_directory = tmp_path / split / "NON_PLASTIC"
        Image.new("RGB", (8, 8), color=(60, 90, 120)).save(
            class_directory / f"{split}_second.png"
        )

    existing_plastic_test = tmp_path / "test" / "HDPE"
    existing_plastic_test.mkdir(parents=True)
    Image.new("RGB", (8, 8), color=(30, 120, 60)).save(
        existing_plastic_test / "plastic.png"
    )

    summary = prepare_test_split(
        tmp_path,
        test_ratio=0.25,
        include_non_plastic=True,
        apply=True,
    )

    assert summary["NON_PLASTIC"][1] == 1
    assert len(list((tmp_path / "test" / "NON_PLASTIC").iterdir())) == 1
    assert (existing_plastic_test / "plastic.png").is_file()
    remaining_non_plastic = sum(
        len(list((tmp_path / split / "NON_PLASTIC").iterdir()))
        for split in ("train", "val")
    )
    assert remaining_non_plastic == 3
