"""Turn the provided rounded, transparent icon into an opaque 1024px AppIcon.

The source already has its own rounded, glass-like mask. App icons must be
opaque squares, so the transparent corners are extended from the nearest
opaque edge colour and the original partial-alpha edge is composited over
that extension. iOS can then apply its own mask without white corner seams.
"""

from __future__ import annotations

import io
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageCms


ROOT = Path(__file__).resolve().parent.parent
# The original 400 px artwork had a broader, more neutral-white top/bottom
# rim than the system Phone icon on iOS 27.3.1. The v2 source blends the
# original with a measured edge correction: full strength on the outer ~1.5
# display pixels at the top, about half strength below that, and 85% at the
# bottom, following two simulator Home Screen renderings compared with the
# system icon. Handset artwork and alpha are unchanged.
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
