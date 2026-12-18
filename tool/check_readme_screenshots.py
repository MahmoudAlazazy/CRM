#!/usr/bin/env python3
"""Check that README.md and docs/screenshots agree.

Run from the repository root:

    python3 tool/check_readme_screenshots.py

It fails when
  * the README points at an image that is not on disk,
  * a file under docs/screenshots is not shown in the README,
  * a role block shows the same image twice, or shows another role's image,
  * something other than an image sits inside a role block (the block must be
    one continuous run of images),
  * a block does not start with an auth screen,
  * a frame is not the expected size (390x844, or 1440x900 for the web mockups).
"""

from __future__ import annotations

import pathlib
import re
import sys

try:
    from PIL import Image
except ImportError:  # pragma: no cover - Pillow is present in the dev image
    Image = None

ROOT = pathlib.Path(__file__).resolve().parent.parent
README = ROOT / 'README.md'
SHOTS = ROOT / 'docs/screenshots'
PHONE = (390, 844)
WEB = (1440, 900)
IMG = re.compile(r'<img src="(docs/screenshots/[A-Za-z0-9._/-]+\.png)"')
ANY_PATH = re.compile(r'docs/screenshots/[A-Za-z0-9._/-]+\.png')
AUTH = ('login', 'register')

errors: list[str] = []
text = README.read_text(encoding='utf-8')
lines = text.splitlines()

# 1. every path the README mentions exists
for rel in sorted(set(ANY_PATH.findall(text))):
    if not (ROOT / rel).is_file():
        errors.append(f'README points at a missing image: {rel}')
for rel in sorted(set(re.findall(r'design/[A-Za-z0-9._/-]+\.png', text))):
    if not (ROOT / rel).is_file():
        errors.append(f'README points at a missing design frame: {rel}')

# 2. role sections: one continuous block each
sections = []
current = None
for i, line in enumerate(lines):
    if line.startswith('### '):
        current = {'title': line[4:], 'start': i, 'lines': []}
        sections.append(current)
    elif line.startswith('## ') and current is not None:
        current = None
    if current is not None and i != current['start']:
        current['lines'].append((i, line))

shown: list[str] = []
for section in sections:
    title = section['title']
    folder = re.search(r'—\s*(\d+)\s*frames', title)
    role = {'Company owner': 'owner', 'Team manager': 'manager', 'Sales rep': 'sales',
            'Assistant': 'assistant', 'Platform owner': 'system'}.get(title.split(' —')[0])
    if role is None:
        errors.append(f'unknown role section: {title}')
        continue

    img_lines = [(n, l) for n, l in section['lines'] if '<img src="docs/screenshots/' in l]
    if not img_lines:
        errors.append(f'{title}: no image block')
        continue

    # contiguous: the image lines must be one run with nothing in between
    numbers = [n for n, _ in img_lines]
    if numbers != list(range(numbers[0], numbers[0] + len(numbers))):
        errors.append(f'{title}: the image block is broken by other content')
    before = [l for n, l in section['lines'] if n < numbers[0] and ANY_PATH.search(l)]
    after = [l for n, l in section['lines'] if n > numbers[-1] and '<img src="docs/screenshots/' in l]
    if before or after:
        errors.append(f'{title}: images outside the block')

    in_block = [rel for _, l in img_lines for rel in IMG.findall(l)]
    shown.extend(in_block)
    for rel in in_block:
        if rel.split('/')[2] != role:
            errors.append(f'{title}: shows another role frame {rel}')
    if len(set(in_block)) != len(in_block):
        dupes = {r for r in in_block if in_block.count(r) > 1}
        errors.append(f'{title}: image shown twice in the block: {sorted(dupes)}')
    if not any(word in in_block[0] for word in AUTH):
        errors.append(f'{title}: the block does not start with an auth screen ({in_block[0]})')

    # the table under the block lists the same files, once each
    table_links = [l for n, l in section['lines'] if n > numbers[-1] and ANY_PATH.search(l)]
    listed = [rel for l in table_links for rel in ANY_PATH.findall(l)]
    if sorted(set(listed)) != sorted(set(in_block)):
        missing = sorted(set(in_block) - set(listed))
        extra = sorted(set(listed) - set(in_block))
        if missing:
            errors.append(f'{title}: in the block but not in the table: {missing}')
        if extra:
            errors.append(f'{title}: in the table but not in the block: {extra}')
    if len(listed) != len(set(listed)):
        errors.append(f'{title}: a file is listed twice in the table')

# 3. every image on disk is shown
on_disk = sorted(p.relative_to(ROOT).as_posix() for p in SHOTS.rglob('*.png'))
for rel in on_disk:
    if rel not in shown:
        errors.append(f'image never shown in a role block: {rel}')

# 4. sizes
if Image is not None:
    for rel in on_disk:
        expected = WEB if 'web-console' in rel else PHONE
        with Image.open(ROOT / rel) as im:
            if im.size != expected:
                errors.append(f'{rel} is {im.size[0]}x{im.size[1]}, expected {expected[0]}x{expected[1]}')
else:
    errors.append('Pillow is not installed, so the image sizes were not checked')

# 5. report the shape of each block
summary = []
for section in sections:
    title = section['title']
    imgs = [rel for _, l in section['lines'] for rel in IMG.findall(l)]
    if imgs:
        summary.append(f'{title}: first {pathlib.Path(imgs[0]).name}, last {pathlib.Path(imgs[-1]).name}')

if errors:
    print(f'{len(errors)} problem(s):')
    for line in errors:
        print('  -', line)
    sys.exit(1)

print(f'ok: {len(on_disk)} images, all shown in one continuous block per role, all the right size')
for line in summary:
    print('  ', line)
