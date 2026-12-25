"""Generate the original phone app icon. Requires Pillow."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


SIZE = 1024
SCALE = 3


def rounded_line(draw, points, fill, width):
    draw.line(points, fill=fill, width=width, joint="curve")
    radius = width // 2
    for x, y in points:
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=fill)


def make_icon() -> Image.Image:
    size = SIZE * SCALE
    background = Image.new("RGB", (size, size), "#68CA6A")
    pixels = background.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * size)
            r = int(123 - 33 * t)
            g = int(220 - 28 * t)
            b = int(128 - 25 * t)
            pixels[x, y] = (r, g, b)

    glow = Image.new("RGBA", (size, size))
    draw_glow = ImageDraw.Draw(glow)
    draw_glow.ellipse(
        (-size * 0.2, -size * 0.3, size * 0.65, size * 0.55),
        fill=(255, 255, 255, 30),
    )
    draw_glow.ellipse(
        (size * 0.52, size * 0.62, size * 1.25, size * 1.35),
        fill=(22, 119, 68, 28),
    )
    background = Image.alpha_composite(background.convert("RGBA"), glow)

    handset = Image.new("RGBA", (size, size))
    draw = ImageDraw.Draw(handset)
    center = size // 2
    arc_box = (
        int(size * 0.23),
        int(size * 0.34),
        int(size * 0.77),
        int(size * 0.88),
    )
    arc_width = int(size * 0.105)
    draw.arc(arc_box, 190, 350, fill="white", width=arc_width)
    cap_radius = int(size * 0.093)
    for angle_x, angle_y in ((0.285, 0.59), (0.715, 0.59)):
        x, y = int(size * angle_x), int(size * angle_y)
        draw.ellipse(
            (x - cap_radius, y - cap_radius, x + cap_radius, y + cap_radius),
            fill="white",
        )

    shadow = handset.filter(ImageFilter.GaussianBlur(size * 0.018))
    shadow_color = Image.new("RGBA", (size, size), (16, 90, 42, 0))
    shadow_color.putalpha(shadow.getchannel("A").point(lambda a: int(a * 0.24)))
    handset = handset.rotate(-39, resample=Image.Resampling.BICUBIC, center=(center, center))
    shadow_color = shadow_color.rotate(
        -39, resample=Image.Resampling.BICUBIC, center=(center, center)
    )
    background.alpha_composite(shadow_color, (0, int(size * 0.025)))
    background.alpha_composite(handset)

    return background.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    output = (
        root
        / "Phone"
        / "Resources"
        / "Assets.xcassets"
        / "AppIcon.appiconset"
        / "AppIcon-1024.png"
    )
    make_icon().save(output, optimize=True)
    print(output)
