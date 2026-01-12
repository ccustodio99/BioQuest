import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

# Shared settings
SIZE = (1440, 2560)
OUTPUT_DIR = Path("assets/backgrounds")

def vertical_gradient(size, top_color, bottom_color):
    """Create a smooth vertical gradient from top_color to bottom_color."""
    width, height = size
    gradient = Image.new("RGB", (1, height))
    for y in range(height):
        ratio = y / (height - 1)
        pixel = tuple(
            int(top_color[i] * (1 - ratio) + bottom_color[i] * ratio)
            for i in range(3)
        )
        gradient.putpixel((0, y), pixel)
    return gradient.resize(size, Image.BILINEAR)


def scatter_bubbles(base, count, radius_range, color, alpha, blur):
    """Paint translucent bubble overlays and blur them for softness."""
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    width, height = base.size
    for _ in range(count):
        radius = random.randint(*radius_range)
        center = (
            random.randint(-radius, width + radius),
            random.randint(-radius, height + radius),
        )
        bbox = [
            center[0] - radius,
            center[1] - radius,
            center[0] + radius,
            center[1] + radius,
        ]
        draw.ellipse(bbox, fill=color + (alpha,))
    return Image.alpha_composite(base, overlay.filter(ImageFilter.GaussianBlur(blur)))


def organic_shapes(base, count, size_range, color, alpha):
    """Add small organic shapes to mimic cellular content."""
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    width, height = base.size
    for _ in range(count):
        radius = random.randint(*size_range)
        center = (
            random.randint(0, width),
            random.randint(0, height),
        )
        bbox = [
            center[0] - radius,
            center[1] - radius * 0.6,
            center[0] + radius,
            center[1] + radius * 0.6,
        ]
        draw.ellipse(bbox, fill=color + (alpha,))
    return Image.alpha_composite(base, overlay.filter(ImageFilter.GaussianBlur(4)))


def create_far_layer():
    """Far background with soft gradient and very faint bubbles."""
    base = vertical_gradient(SIZE, (195, 210, 255), (135, 110, 200)).convert("RGBA")
    base = scatter_bubbles(base, count=25, radius_range=(80, 220), color=(185, 195, 230), alpha=35, blur=40)
    base = scatter_bubbles(base, count=18, radius_range=(30, 90), color=(220, 230, 255), alpha=28, blur=16)
    return base


def create_mid_layer():
    """Mid background with organelle hints and a richer gradient."""
    base = vertical_gradient(SIZE, (180, 195, 255), (130, 115, 170)).convert("RGBA")
    base = scatter_bubbles(base, count=30, radius_range=(60, 180), color=(150, 170, 210), alpha=55, blur=30)
    base = organic_shapes(base, count=45, size_range=(18, 45), color=(255, 200, 220), alpha=80)
    base = organic_shapes(base, count=35, size_range=(25, 60), color=(200, 240, 255), alpha=70)
    return base


def draw_glossy_circle(draw, center, radius, color, highlight_offset=(-0.15, -0.25)):
    """Draw a glossy bubble with subtle highlight."""
    steps = 12
    for step in range(steps, 0, -1):
        factor = step / steps
        current_radius = radius * factor
        alpha = int(200 * factor)
        fill_color = tuple(int(color[i] * factor + 255 * (1 - factor)) for i in range(3))
        draw.ellipse(
            [
                center[0] - current_radius,
                center[1] - current_radius,
                center[0] + current_radius,
                center[1] + current_radius,
            ],
            fill=fill_color + (alpha,),
        )
    highlight_radius = radius * 0.5
    highlight_center = (
        center[0] + highlight_offset[0] * radius,
        center[1] + highlight_offset[1] * radius,
    )
    draw.ellipse(
        [
            highlight_center[0] - highlight_radius,
            highlight_center[1] - highlight_radius * 0.6,
            highlight_center[0] + highlight_radius,
            highlight_center[1] + highlight_radius * 0.6,
        ],
        fill=(255, 255, 255, 90),
    )


def create_fg_layer():
    """Foreground occlusion bubbles with transparency."""
    base = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    draw = ImageDraw.Draw(base)
    width, height = SIZE
    bubble_specs = [
        ((width * 0.2, height * 0.9), 360, (205, 235, 255)),
        ((width * 0.55, height * 0.95), 420, (255, 215, 245)),
        ((width * 0.8, height * 0.78), 310, (215, 245, 220)),
    ]
    for center, radius, color in bubble_specs:
        draw_glossy_circle(draw, center, radius, color)
    base = base.filter(ImageFilter.GaussianBlur(4))
    return base


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    create_far_layer().save(OUTPUT_DIR / "BG_FAR.png", "PNG")
    create_mid_layer().save(OUTPUT_DIR / "BG_MID.png", "PNG")
    create_fg_layer().save(OUTPUT_DIR / "FG_NEAR_BUBBLES.png", "PNG")


if __name__ == "__main__":
    main()
