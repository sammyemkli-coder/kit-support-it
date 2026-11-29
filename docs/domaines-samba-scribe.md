# Joindre ou quitter un domaine : Windows, Linux, Samba et Scribe

## Choisir selon le rôle réel

| Situation | Parcours |
|---|---|
| Poste Windows client et domaine AD DS Microsoft | [`Join-DomaineAD.ps1`](../scripts/identite/Join-DomaineAD.ps1) ou [`Exit-DomaineAD.ps1`](../scripts/identite/Exit-DomaineAD.ps1). Pas de prise en charge de Windows Home, des serveurs ou d’une jonction Entra seule. |
| Poste Linux destiné à ouvrir des sessions avec AD | Scripts Bash `realmd` + `adcli` + `SSSD`. Prérequis et autorisations de connexion conformes à la distribution et au site. |
| Poste client d’un établissement EOLE/Scribe | Identifier version EOLE, domaine, méthode de préparation et client de l’établissement. La notice EOLE du 25 juillet 2025 distingue Seth (jonction Windows standard) de Scribe/AmonEcole (préparation via installMinion et validation de la clé du poste côté serveur). Des versions plus anciennes utilisaient d’autres outils. Suivre la procédure du site ; une jonction AD générique ne configure pas les fonctions pédagogiques, lecteurs, profils ou scripts de session. |
| Serveur Samba autonome ou membre AD avec Winbind | Vérifier son rôle et sa procédure d’exploitation. Une jonction SSSD de poste client ne configure pas un serveur de fichiers membre ; ne pas mélanger les méthodes. |
| Contrôleur Samba AD, serveur EOLE/Scribe ou Scribe ancien | **Ne pas lancer les scripts de jonction/sortie sur ce serveur.** Suivre le parcours EOLE/Samba correspondant à la version et faire valider toute migration. L’annonce EOLE 2.7 décrit le passage du module Scribe à un domaine AD ; ne pas supposer que toutes les versions ont le même modèle. |

## Contrôles communs avant de changer l’appartenance

- Vérifier mandat, fenêtre, console locale, compte administrateur de secours **testé**, données sauvegardées, nom unique, DNS du domaine et horloge. Vérifier la cible attendue et l’OU avec le propriétaire de l’AD. Un simple enregistrement DNS ne prouve pas les permissions de jonction.
- Préparer un compte délégué : aucun mot de passe dans les arguments, fichiers, captures ou tickets. Tester avec un poste pilote. Pour une sortie, inventorier accès aux données du profil, GPO, logiciels, Wi-Fi, chiffrement et VPN ; un profil local n’est pas une migration de profil domaine.

## Windows

```powershell
# Simulation sans appel AD ; retirer uniquement -WhatIf après validation.
.\Join-DomaineAD.ps1 -Domaine ad.example.test -WhatIf
.\Exit-DomaineAD.ps1 -Domaine ad.example.test -WhatIf
# Opération réelle, après test du compte local et sauvegarde :
.\Exit-DomaineAD.ps1 -Domaine ad.example.test -AccesSecoursVerifie
```

Les scripts sont locaux, demandent confirmation et n’imposent pas de redémarrage immédiat. La sortie via `Remove-Computer` désactive aussi l’objet ordinateur : prévoir sa remise en état ou le processus de réenrôlement avec l’équipe AD. Après redémarrage, vérifier `Get-ContexteIdentite.ps1` puis ouverture de session, stratégies et accès dans la session attendue. Si échec, relever `NetSetup.log` et ne pas supprimer l’objet ordinateur au hasard.

## Linux

```bash
bash joindre-domaine-ad.sh ad.example.test tech
bash quitter-domaine-ad.sh ad.example.test
# En maintenance, après test du secours local :
sudo bash joindre-domaine-ad.sh ad.example.test tech --appliquer
sudo bash quitter-domaine-ad.sh ad.example.test --appliquer --secours-verifie
```

Sans `--appliquer`, les scripts affichent la commande sans la lancer. La sortie locale ne demande pas la suppression distante ; `--compte-distant utilisateur` demande explicitement le retrait ou la désactivation de l’objet selon le domaine. Vérifier `realm list`, `id utilisateur@ad.example.test`, puis une vraie session et l’accès aux dossiers attendus. Une identité trouvée par NSS n’est pas une preuve que PAM autorise l’ouverture de session ou que le répertoire personnel existe. En cas d’échec, conserver la console de secours, examiner les traces de `realmd`/SSSD et faire valider une restauration ou réinscription ; ne pas effacer la configuration à l’aveugle.

## Diagnostic Scribe/Samba, sans modification

1. Sur le poste : identifier le chemin UNC réellement utilisé, comparer deux comptes de même rôle et tester DNS puis le service. Un accès à la racine ne valide ni le client pédagogique ni les droits sur un dossier particulier.
2. Depuis Linux : [tester un partage autorisé](../scripts/linux/test-partage-samba.sh). Le test liste la racine mais ne l’affiche pas. Il peut déclencher une authentification SMB.
3. Sur un serveur autorisé : [lire le rôle Samba et vérifier que la configuration est chargeable](../scripts/linux/inspecter-samba.sh). Sur une installation avec conteneur AD, identifier le bon composant avec l’administrateur EOLE. Ne pas éditer un fichier généré, redémarrer Samba, ni activer SMB1 pour tester.

[Sources : EOLE, realmd, Ubuntu et Microsoft](sources.md#intégration-ad-et-eole)
