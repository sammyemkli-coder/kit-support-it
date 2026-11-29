#!/usr/bin/env bash
set -euo pipefail
racine=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd -- "$racine"
for f in scripts/linux/*.sh; do bash -n "$f"; done
join=scripts/linux/joindre-domaine-ad.sh
leave=scripts/linux/quitter-domaine-ad.sh
bash "$join" ad.example.test tech | grep -q 'Simulation'
bash "$leave" ad.example.test | grep -q 'Simulation'
if bash "$join" --help >/dev/null; then :; else exit 1; fi
if bash "$join" --option tech; then exit 1; fi
if bash "$join" ad.example.test 'tech%motdepasse'; then exit 1; fi
if bash "$leave" ad.example.test --appliquer; then exit 1; fi
if bash "$leave" ad.example.test --compte-dist tech; then exit 1; fi
if bash scripts/linux/test-partage-samba.sh '//serveur/../share' 'tech'; then exit 1; fi
printf '%s\n' 'OK : syntaxe Bash, simulations, validation des arguments et garde-fou de sortie.'
