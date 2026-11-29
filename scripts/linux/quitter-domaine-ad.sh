#!/usr/bin/env bash
# Client Linux local inscrit via realmd/SSSD, sans suppression distante par défaut.
set -euo pipefail
usage() { printf '%s\n' 'Usage : bash quitter-domaine-ad.sh domaine.dns [--appliquer --secours-verifie] [--compte-distant utilisateur]'; }
erreur() { printf '%s\n' "$1" >&2; exit 2; }
[[ ${1:-} != --help ]] || { usage; exit 0; }
(( $# >= 1 )) || { usage >&2; exit 2; }
domaine=${1%.}; shift
label='[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
[[ $domaine =~ ^$label(\.$label)+$ && ${#domaine} -le 253 && ! $domaine =~ ^[0-9.]+$ ]] || erreur 'Domaine DNS invalide.'
appliquer=false; secours=false; compte=''
while (( $# )); do
    case $1 in
        --appliquer) appliquer=true; shift ;;
        --secours-verifie) secours=true; shift ;;
        --compte-distant)
            [[ $# -ge 2 && $2 =~ ^[A-Za-z0-9_][A-Za-z0-9_.@-]{0,127}$ ]] || erreur 'Identifiant délégué sans mot de passe attendu.'
            compte=$2; shift 2 ;;
        *) erreur "Option non reconnue : $1" ;;
    esac
done
args=(leave --client-software=sssd --server-software=active-directory)
if [[ -n $compte ]]; then args+=(--remove "--user=$compte"); fi
args+=("$domaine")
if ! $appliquer; then printf 'Simulation : realm'; printf ' %q' "${args[@]}"; printf '\n'; exit 0; fi
$secours || erreur 'Valider une connexion administrateur locale avant --secours-verifie.'
(( EUID == 0 )) || erreur 'Opération locale : utiliser sudo depuis la console.'
command -v realm >/dev/null || erreur 'Prérequis absent : realmd.'
actuel=$(realm list --name-only)
printf '%s\n' "$actuel" | grep -Fxiq -- "$domaine" || erreur 'Le domaine AD/SSSD demandé ne figure pas dans les inscriptions locales.'
realm "${args[@]}"
realm list
printf '%s\n' 'Vérifier la connexion locale et faire traiter l’objet ordinateur selon la politique du site.'
