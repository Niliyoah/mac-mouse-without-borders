"""Offline checks for repository-relative Markdown links and the screenshot set."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent.parent
errors = []
pages = [*root.glob('*.md'), *root.glob('docs/*.md'), *root.glob('.github/*.md')]
for page in pages:
    source = page.read_text(encoding='utf-8')
    for url in re.findall(r'\]\(([^ )]+)\)|<img\b[^>]*\bsrc="([^"]+)"', source):
        target = (url[0] or url[1]).split('#')[0]
        if not target or target.startswith('https://'):
            continue
        path = (page.parent / target).resolve()
        if not path.exists() or root not in path.parents:
            errors.append(f'{page.name}: invalid link {target}')
for lang in ('en', 'zh'):
    for page in ('basics', 'transfer'):
        image = root / 'docs' / 'images' / f'{page}-{lang}.png'
        if not image.is_file() or not image.read_bytes().startswith(b'\x89PNG\r\n\x1a\n'):
            errors.append(f'Missing or invalid screenshot {image.name}')
if errors:
    sys.exit('\n'.join(errors))
print(f'PASS links in {len(pages)} documents and 4 PNG screenshots')
