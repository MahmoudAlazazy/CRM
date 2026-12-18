#!/usr/bin/env python3
"""Check that README.md and docs/screenshots agree.

Run from the repository root:

    python3 tool/check_readme_screenshots.py

It fails when
  * the README points at an image that is not on disk,
  * a file under docs/screenshots is not listed in the README,
  * the same image is listed twice inside one role section,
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

errors: list[str] = []

text = README.read_text(encoding='utf-8')
linked = re.findall(r'docs/screenshots/[A-Za-z0-9._/-]+\.png', text)

# 1. every path in the README exists
for rel in sorted(set(linked)):
    if not (ROOT / rel).is_file():
        errors.append(f'README points at a missing image: {rel}')

# 1b. the design frames the README points at also exist
for rel in sorted(set(re.findall(r'design/[A-Za-z0-9._/-]+\.png', text))):
    if not (ROOT / rel).is_file():
        errors.append(f'README points at a missing design frame: {rel}')

# 2. every image on disk is listed
on_disk = sorted(p.relative_to(ROOT).as_posix() for p in SHOTS.rglob('*.png'))
for rel in on_disk:
    if rel not in linked:
        errors.append(f'image not listed in the README: {rel}')

# 3. no image twice inside one role section
sections = re.split(r'\n### ', text)
for section in sections:
    title = section.splitlines()[0]
    if 'docs/screenshots/' not in section:
        continue
    seen: set[str] = set()
    for line in section.splitlines():
        # one table row shows the image and links it: count it once per row
        for rel in set(re.findall(r'docs/screenshots/[A-Za-z0-9._/-]+\.png', line)):
            if rel in seen:
                errors.append(f'{rel} is listed twice in the section "{title}"')
            seen.add(rel)

# 4. sizes
if Image is not None:
    for rel in on_disk:
        expected = WEB if 'web-console' in rel else PHONE
        with Image.open(ROOT / rel) as im:
            if im.size != expected:
                errors.append(f'{rel} is {im.size[0]}x{im.size[1]}, expected {expected[0]}x{expected[1]}')
else:
    errors.append('Pillow is not installed, so the image sizes were not checked')

if errors:
    print(f'{len(errors)} problem(s):')
    for line in errors:
        print('  -', line)
    sys.exit(1)

roles = sorted({rel.split('/')[2] for rel in on_disk})
print(f'ok: {len(on_disk)} images in {len(roles)} role folders ({", ".join(roles)}), all listed and all the right size')
