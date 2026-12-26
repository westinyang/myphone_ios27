"""Turn the provided Phone icon into an opaque 1024px AppIcon.

The shortcut-extracted source is already an opaque 512px square. Older
transparent-source handling is retained for reference artwork with alpha.
"""

from __future__ import annotations

import io
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageCms


ROOT = Path(__file__).resolve().parent.parent
# System Phone icon extracted with Shortcuts on iOS 27.3.1 (512px opaque).
SOURCE = ROOT / "artwork" / "AppIconSource-v2.png"
OUTPUT = (
    ROOT
    / "Phone"
    / "Resources"
    / "Assets.xcassets"
    / "AppIcon.appiconset"
    / "AppIcon-1024.png"
)


def convert_to_srgb(image: Image.Image) -> Image.Image:
    profile = image.info.get("icc_profile")
    rgb = image.convert("RGB")
    if not profile:
        return rgb
    source_profile = ImageCms.ImageCmsProfile(io.BytesIO(profile))
    return ImageCms.profileToProfile(
        rgb,
        source_profile,
        ImageCms.createProfile("sRGB"),
        outputMode="RGB",
    )


def make_opaque_square(image: Image.Image, size: int = 1024) -> Image.Image:
    if "A" not in image.getbands():
        return convert_to_srgb(image).resize((size, size), Image.Resampling.LANCZOS)

    alpha = np.array(image.getchannel("A"))
    rgb = np.array(convert_to_srgb(image))

    transparent = (alpha < 255).astype(np.uint8) * 255
    edge_extension = cv2.inpaint(rgb, transparent, 7, cv2.INPAINT_TELEA)

    opacity = alpha[..., None].astype(np.float32) / 255.0
    composited = (
        rgb.astype(np.float32) * opacity
        + edge_extension.astype(np.float32) * (1.0 - opacity)
    )
    opaque = Image.fromarray(np.clip(composited, 0, 255).astype(np.uint8))
    return opaque.resize((size, size), Image.Resampling.LANCZOS)


if __name__ == "__main__":
    source = Image.open(SOURCE)
    icon = make_opaque_square(source)
    icon.save(OUTPUT, optimize=True)
    print(f"{OUTPUT} ({icon.width}x{icon.height}, {icon.mode})")
