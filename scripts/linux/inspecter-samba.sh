#!/usr/bin/env bash
# À lancer sur le serveur Samba/Scribe autorisé. Pas de rechargement de service.
set -euo pipefail
if [[ ${1:-} == --help ]]; then printf '%s\n' 'Usage : bash inspecter-samba.sh [/chemin/vers/smb.conf]'; exit 0; fi
if (( $# > 1 )); then printf '%s\n' 'Un seul fichier de configuration attendu.' >&2; exit 2; fi
conf=${1:-/etc/samba/smb.conf}
[[ $conf == /* && -f $conf && -r $conf ]] || { printf '%s\n' 'Fichier absolu, régulier et lisible requis.' >&2; exit 2; }
command -v testparm >/dev/null || { printf '%s\n' 'Prérequis absent : testparm (Samba).' >&2; exit 127; }
# testparm valide la configuration lisible, pas le service actif ni les ACL côté client.
testparm -s --parameter-name='server role' "$conf"
