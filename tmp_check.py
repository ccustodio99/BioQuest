import json
from pathlib import Path
world = json.loads(Path('assets/content/world_1.json').read_text(encoding='utf-8'))
for station in world['stations']:
    ml = station.get('microLesson', {})
    bullets = ml.get('bullets')
    if bullets is None:
        continue
    if not isinstance(bullets, list):
        continue
    if len(bullets) < 3 or len(bullets) > 7:
        print('station', station['id'], 'bullets count', len(bullets))
