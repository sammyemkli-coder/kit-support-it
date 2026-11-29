#!/usr/bin/env bash
# Client Linux local avec realmd/adcli/SSSD ; ne pas utiliser sur un serveur Samba/Scribe.
set -euo pipefail
usage() { printf '%s\n' 'Usage : bash joindre-domaine-ad.sh domaine.dns utilisateur [--ou DN] [--appliquer]'; }
erreur() { printf '%s\n' "$1" >&2; exit 2; }
[[ ${1:-} != --help ]] || { usage; exit 0; }
(( $# >= 2 )) || { usage >&2; exit 2; }
domaine=${1%.}; utilisateur=$2; shift 2
label='[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
[[ $domaine =~ ^$label(\.$label)+$ && ${#domaine} -le 228 && ! $domaine =~ ^[0-9.]+$ ]] || erreur 'Domaine DNS invalide.'
[[ $utilisateur =~ ^[A-Za-z0-9_][A-Za-z0-9_.@-]{0,127}$ ]] || erreur 'Saisir un identifiant délégué, jamais un mot de passe.'
args=(join --client-software=sssd --membership-software=adcli --server-software=active-directory "--user=$utilisateur")
appliquer=false
while (( $# )); do
    case $1 in
        --appliquer) appliquer=true; shift ;;
        --ou)
            [[ $# -ge 2 && $2 == [Oo][Uu]=* && ! $2 =~ [[:cntrl:]] ]] || erreur 'DN d’OU attendu.'
            args+=("--computer-ou=$2"); shift 2 ;;
        *) erreur "Option non reconnue : $1" ;;
    esac
done
args+=("$domaine")
if ! $appliquer; then printf 'Simulation : realm'; printf ' %q' "${args[@]}"; printf '\n'; exit 0; fi
(( EUID == 0 )) || erreur 'Opération locale : utiliser sudo depuis une console de secours disponible.'
for outil in realm adcli sssd; do command -v "$outil" >/dev/null || erreur "Prérequis absent : $outil"; done
actuel=$(realm list --name-only)
[[ -z $actuel ]] || erreur 'Un domaine est déjà configuré. Aucune migration automatique.'
realm discover --server-software=active-directory --client-software=sssd --membership-software=adcli "$domaine"
realm "${args[@]}"
realm list
printf '%s\n' 'Valider id avec un utilisateur de test et une vraie connexion autorisée.'
