#!/usr/bin/env bash
set -euo pipefail
racine=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd -- "$racine"
for f in scripts/linux/*.sh; do bash -n "$f"; done
join=scripts/linux/joindre-domaine-ad.sh
leave=scripts/linux/quitter-domaine-ad.sh
[[ $(bash "$join" ad.example.test tech) == 'Simulation : realm join '* ]]
[[ $(bash "$leave" ad.example.test) == 'Simulation : realm leave '* ]]
[[ $(bash "$leave" ad.example.test --compte-distant tech) == *'--remove --user=tech '* ]]
bash "$join" --help >/dev/null
refus() {
    local message rc=0 attendu=$1
    shift
    message=$(bash "$@" 2>&1) || rc=$?
    if [[ $rc -ne 2 || $message != *"$attendu"* ]]; then
        printf 'Refus inattendu (%s) : %s\n' "$rc" "$message" >&2
        exit 1
    fi
}
refus 'Domaine DNS invalide' "$join" --option tech
refus 'jamais un mot de passe' "$join" ad.example.test 'tech%motdepasse'
refus 'connexion administrateur locale' "$leave" ad.example.test --appliquer
refus 'Option non reconnue' "$leave" ad.example.test --compte-dist tech
refus 'chemin //serveur/partage' scripts/linux/test-partage-samba.sh '//serveur/../share' 'tech'
refus 'identifiant sans mot de passe' scripts/linux/test-partage-samba.sh '//serveur/partage' 'tech%secret'
printf '%s\n' 'OK : syntaxe Bash, simulations, validation des arguments et garde-fou de sortie.'
