from io import BytesIO

from PIL import Image, UnidentifiedImageError

from app.config import MAX_IMAGE_PIXELS

SUPPORTED_IMAGE_FORMATS = {"BMP", "JPEG", "PNG", "TIFF", "WEBP"}


class InvalidImageError(ValueError):
    pass


def decode_image(image_bytes: bytes) -> Image.Image:
    if not image_bytes:
        raise InvalidImageError("File gambar kosong.")

    try:
        with Image.open(BytesIO(image_bytes)) as image:
            if image.format not in SUPPORTED_IMAGE_FORMATS:
                raise InvalidImageError("Format gambar tidak didukung.")
            if image.width * image.height > MAX_IMAGE_PIXELS:
                raise InvalidImageError("Resolusi gambar terlalu besar.")
            image.verify()

        with Image.open(BytesIO(image_bytes)) as image:
            if image.width * image.height > MAX_IMAGE_PIXELS:
                raise InvalidImageError("Resolusi gambar terlalu besar.")
            image.load()
            return image.convert("RGB")
    except InvalidImageError:
        raise
    except (
        UnidentifiedImageError,
        OSError,
        SyntaxError,
        Image.DecompressionBombError,
    ) as error:
        raise InvalidImageError("File tidak berisi gambar yang valid.") from error
