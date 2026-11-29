"""Vérifie les liens Markdown locaux et la présence de tous les scripts au catalogue."""
import re
import unicodedata
from pathlib import Path
from urllib.parse import unquote

root = Path(__file__).resolve().parents[1]
markdown = [p for p in root.rglob('*.md') if '.git' not in p.parts]
errors = []


def anchors(path):
    ids = set()
    for title in re.findall(r'^#{1,6} (.+)$', path.read_text(encoding='utf-8'), re.M):
        slug = ''.join(c for c in title.lower() if c in ' -_' or unicodedata.category(c)[0] in 'LMN').replace(' ', '-')
        unique = slug
        number = 0
        while unique in ids:
            number += 1
            unique = f'{slug}-{number}'
        ids.add(unique)
    return ids


for page in markdown:
    body = page.read_text(encoding='utf-8')
    for dest in re.findall(r'\]\(([^)\s]+)\)', body):
        if '://' in dest or dest.startswith('mailto:'):
            continue
        rel, _, anchor = unquote(dest).partition('#')
        target = (page.parent / rel).resolve() if rel else page
        if not target.is_relative_to(root) or not target.exists():
            errors.append(f'{page.relative_to(root)}: {dest}')
        elif anchor and target.suffix == '.md' and anchor not in anchors(target):
            errors.append(f'{page.relative_to(root)}: ancre inconnue {dest}')

catalog = (root / 'scripts/README.md').read_text(encoding='utf-8')
scripts = sorted(p for p in (root / 'scripts').rglob('*') if p.suffix in {'.ps1', '.sh'})
for script in scripts:
    rel = script.relative_to(root / 'scripts').as_posix()
    if f']({rel})' not in catalog:
        errors.append(f'Absent du catalogue : {rel}')
if errors:
    raise SystemExit('\n'.join(errors))
print(f'OK : liens locaux de {len(markdown)} pages ; {len(scripts)} scripts au catalogue.')
