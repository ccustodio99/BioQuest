from pathlib import Path
from PIL import Image

strip_path = Path('assets/map_nodes/station_nodes_strip.png')
if not strip_path.exists():
    raise SystemExit('station_nodes_strip.png not found under assets/map_nodes/')

img = Image.open(strip_path).convert('RGBA')
width, height = img.size
slice_width = width // 5
if slice_width * 5 != width:
    raise SystemExit(f'Expected strip width divisible by 5, got {width}.')

pad = max(2, slice_width // 40)

names = [
    'station_unlocked.png',
    'station_locked.png',
    'station_completed_1.png',
    'station_completed_2.png',
    'station_completed_3.png',
]

out_dir = strip_path.parent
for i, name in enumerate(names):
    left = i * slice_width
    right = left + slice_width
    raw = img.crop((left, 0, right, height))
    target_w = max(1, slice_width - (pad * 2))
    target_h = max(1, height - (pad * 2))
    resized = raw.resize((target_w, target_h), Image.LANCZOS)
    canvas = Image.new('RGBA', (slice_width, height), (0, 0, 0, 0))
    offset_x = (slice_width - target_w) // 2
    offset_y = (height - target_h) // 2
    canvas.paste(resized, (offset_x, offset_y), resized)
    canvas.save(out_dir / name, optimize=True)

print('Wrote:', ', '.join(names))
