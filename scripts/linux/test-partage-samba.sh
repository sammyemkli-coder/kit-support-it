#!/usr/bin/env bash
# Teste la liste de la racine d'un seul partage SMB autorisé, sans écrire.
set -euo pipefail
if [[ ${1:-} == --help ]]; then printf '%s\n' 'Usage : bash test-partage-samba.sh //serveur/partage [DOMAINE/utilisateur]'; exit 0; fi
if (( $# < 1 || $# > 2 )); then printf '%s\n' 'Voir --help.' >&2; exit 2; fi
cible=$1
motif='^//[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?/[^/\\[:cntrl:]:*?"<>|]+$'
if [[ ! $cible =~ $motif || $cible == */. || $cible == */.. || $cible == *. || $cible == *' ' ]]; then printf '%s\n' 'Un chemin //serveur/partage exact est requis.' >&2; exit 2; fi
args=()
if (( $# == 2 )); then
    if [[ ! $2 =~ ^([A-Za-z0-9][A-Za-z0-9_.-]*/)?[A-Za-z0-9_][A-Za-z0-9_.@-]*$ ]]; then printf '%s\n' 'Saisir un identifiant sans mot de passe.' >&2; exit 2; fi
    args+=("--user=$2")
fi
command -v smbclient >/dev/null || { printf '%s\n' 'Prérequis absent : smbclient.' >&2; exit 127; }
# smbclient demande le secret si nécessaire. Masquer le listing qui peut contenir des noms internes.
smbclient "$cible" "${args[@]}" --command=ls >/dev/null
printf '%s\n' 'Liste de la racine accessible ; aucune preuve de droit en écriture.'
