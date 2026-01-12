import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

SIZE = (1440, 2560)
OUTPUT_PATH = Path("assets/backgrounds/FG_NEAR_BUBBLES.png")


def draw_glossy_circle(draw, center, radius, color, highlight_offset=(-0.25, -0.35)):
    """Paint a soft glossy bubble using stacking fills for depth."""
    shadow_radius = radius * 1.08
    shadow_bbox = (
        center[0] - shadow_radius,
        center[1] - shadow_radius * 0.5,
        center[0] + shadow_radius,
        center[1] + shadow_radius * 0.6,
    )
    draw.ellipse(shadow_bbox, fill=(210, 220, 255, 45))

    steps = 14
    for step in range(steps, 0, -1):
        factor = step / steps
        alpha = int(220 * factor * (0.8 + 0.2 * factor))
        current_radius = radius * factor
        fill_color = tuple(
            int(color[i] * factor + 255 * (1 - factor)) for i in range(3)
        )
        bbox = [
            center[0] - current_radius,
            center[1] - current_radius,
            center[0] + current_radius,
            center[1] + current_radius,
        ]
        draw.ellipse(bbox, fill=fill_color + (alpha,))

    highlight_radius = radius * 0.45
    highlight_center = (
        center[0] + highlight_offset[0] * radius,
        center[1] + highlight_offset[1] * radius,
    )
    highlight_bbox = [
        highlight_center[0] - highlight_radius,
        highlight_center[1] - highlight_radius * 0.6,
        highlight_center[0] + highlight_radius,
        highlight_center[1] + highlight_radius * 0.6,
    ]
    draw.ellipse(highlight_bbox, fill=(255, 255, 255, 110))


def add_bubble_cluster(draw, bounds, count, radius_range, colors):
    """Scatter bubbles within a vertical band defined by bounds."""
    min_x, max_x, min_y, max_y = bounds
    for _ in range(count):
        radius = random.uniform(*radius_range)
        center = (
            random.uniform(min_x, max_x),
            random.uniform(min_y, max_y),
        )
        color = random.choice(colors)
        draw_glossy_circle(draw, center, radius, color)


def apply_vertical_fade(alpha_channel):
    """Multiply the alpha channel by a smooth upward fade."""
    width, height = SIZE
    fade = Image.new("L", (1, height))
    fade_draw = ImageDraw.Draw(fade)
    for y in range(height):
        progress = (height - y) / (height * 1.0)
        tapered = max(0.0, min(1.0, progress))
        value = int((tapered**1.9) * 255)
        fade_draw.point((0, y), fill=value)
    return ImageChops.multiply(alpha_channel, fade.resize(SIZE, Image.LANCZOS))


def create_fg_layer():
    base = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    draw = ImageDraw.Draw(base)
    width, height = SIZE
    colors = [
        (220, 235, 255),
        (255, 225, 235),
        (215, 245, 235),
    ]

    clusters = [
        (width * 0.05, width * 0.45, height * 0.70, height * 0.98, 4, (160, 320)),
        (width * 0.55, width * 0.98, height * 0.65, height * 0.92, 4, (140, 280)),
        (width * 0.28, width * 0.78, height * 0.78, height * 0.995, 5, (90, 180)),
    ]
    for min_x, max_x, min_y, max_y, count, rad_range in clusters:
        add_bubble_cluster(draw, (min_x, max_x, min_y, max_y), count, rad_range, colors)

    # fine detail bubbles
    add_bubble_cluster(
        draw,
        (width * 0.1, width * 0.35, height * 0.82, height * 0.96),
        6,
        (40, 120),
        colors,
    )
    add_bubble_cluster(
        draw,
        (width * 0.65, width * 0.95, height * 0.82, height * 0.96),
        6,
        (35, 110),
        colors,
    )

    # Add airy glow near the bottom center
    glow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse(
        [
            width * 0.2,
            height * 0.75,
            width * 0.8,
            height * 1.03,
        ],
        fill=(255, 255, 255, 28),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(80))
    base = Image.alpha_composite(base, glow)

    alpha = base.split()[3]
    faded = apply_vertical_fade(alpha)
    base.putalpha(faded)
    base = base.filter(ImageFilter.GaussianBlur(1.25))
    return base


def main():
    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    create_fg_layer().save(OUTPUT_PATH, "PNG")


if __name__ == "__main__":
    main()
