# Catalogue des scripts

Chaque lien ouvre un fichier texte autonome. Les commandes supposent que le fichier a été téléchargé dans le dossier courant. Exemples fictifs : remplacer les cibles uniquement par celles du périmètre autorisé. Les scripts Windows s’exécutent dans Windows PowerShell 5.1 ; les scripts Linux se lancent avec Bash et vérifient leurs prérequis.

**Lecture par défaut**, sauf les quatre scripts AD explicitement signalés. Avant une modification, consulter le [parcours Windows/Linux/Scribe](../docs/domaines-samba-scribe.md). Avant de partager une sortie, retirer les données du site. Les commandes de diagnostic utilisent les droits de la session, et un résultat vide n’est pas une preuve d’absence de panne.

## Réseau

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [Get-EtatInterfaces.ps1](reseau/Get-EtatInterfaces.ps1) | IP, DHCP, passerelles et DNS par interface. | `.\Get-EtatInterfaces.ps1` |
| [Get-BailDHCPv4.ps1](reseau/Get-BailDHCPv4.ps1) | Bail annoncé, APIPA et état du lien. Aucun renouvellement. | `.\Get-BailDHCPv4.ps1 -Interface "Ethernet"` |
| [Get-RouteVersIP.ps1](reseau/Get-RouteVersIP.ps1) | Route et interface vers une IP ; pas de paquet envoyé. | `.\Get-RouteVersIP.ps1 -Adresse 192.0.2.21` |
| [Test-SubnetIPv4.ps1](reseau/Test-SubnetIPv4.ps1) | Appartenance IPv4/CIDR, sans requête. | `.\Test-SubnetIPv4.ps1 -Adresse 192.0.2.9 -SousReseau 192.0.2.0/24` |
| [Resolve-NomDNS.ps1](reseau/Resolve-NomDNS.ps1) | A/AAAA, résolveur au choix (`-Serveur`). | `.\Resolve-NomDNS.ps1 -Nom fichiers.example.test` |
| [Test-PortTCP.ps1](reseau/Test-PortTCP.ps1) | Une connexion TCP, une cible, un port ; pas de test applicatif. | `.\Test-PortTCP.ps1 -Cible fichiers.example.test -Port 445` |
| [Test-PlanBrassage.ps1](reseau/Test-PlanBrassage.ps1) | Contrôle d’un plan CSV 1:1, jamais du câblage réel. | `.\Test-PlanBrassage.ps1 -FichierCsv .\brassage-exemple.csv` |

## Identité

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [Get-ContexteIdentite.ps1](identite/Get-ContexteIdentite.ps1) | Jonction AD et identité courante. Ne détecte pas Entra à lui seul. | `.\Get-ContexteIdentite.ps1` |
| [Test-CanalAD.ps1](identite/Test-CanalAD.ps1) | Canal sécurisé d’un membre AD ; pas de test sur un DC ni de réparation. | `.\Test-CanalAD.ps1` |
| [Find-ControleursAD.ps1](identite/Find-ControleursAD.ps1) | SRV AD publiés, DNS au choix (`-ServeurDNS`), sans RSAT. | `.\Find-ControleursAD.ps1 -Domaine ad.example.test` |
| [Get-ResumeGPO.ps1](identite/Get-ResumeGPO.ps1) | RSoP et code retour ; portée ordinateur généralement élevée. | `.\Get-ResumeGPO.ps1 -Portee user` |
| [Get-EtatHorloge.ps1](identite/Get-EtatHorloge.ps1) | Heure, fuseau, service et source. Sans resynchronisation. | `.\Get-EtatHorloge.ps1` |
| [Join-DomaineAD.ps1](identite/Join-DomaineAD.ps1) | **Écriture** : poste Windows local, console élevée, compte délégué. | `.\Join-DomaineAD.ps1 -Domaine ad.example.test -WhatIf` |
| [Exit-DomaineAD.ps1](identite/Exit-DomaineAD.ps1) | **Écriture** : accès local testé avant sortie et redémarrage manuel. | `.\Exit-DomaineAD.ps1 -Domaine ad.example.test -WhatIf` |

## Impression

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [Get-FileImpression.ps1](impression/Get-FileImpression.ps1) | Files installées et port/pilote ; service Spooler. | `.\Get-FileImpression.ps1` |
| [Get-PortFileImpression.ps1](impression/Get-PortFileImpression.ps1) | Port, destination et protocole exposés par le poste qui gère la file. | `.\Get-PortFileImpression.ps1 -File "LAB-IMPR-01"` |
| [Get-TravauxImpression.ps1](impression/Get-TravauxImpression.ps1) | État des travaux, sans titres ni propriétaires. | `.\Get-TravauxImpression.ps1 -File "LAB-IMPR-01"` |

## Partages

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [Test-CheminSMB.ps1](partages/Test-CheminSMB.ps1) | Métadonnées du chemin exact ; authentification possible. | `.\Test-CheminSMB.ps1 -Chemin '\\fichiers.example.test\public'` |
| [Get-LecteursSMB.ps1](partages/Get-LecteursSMB.ps1) | Mappages visibles dans la session. | `.\Get-LecteursSMB.ps1` |
| [Get-EtatClientSMB.ps1](partages/Get-EtatClientSMB.ps1) | Politique locale et sessions déjà négociées ; aucune connexion créée. | `.\Get-EtatClientSMB.ps1 -Serveur nas.example.test` |
| [Get-DroitsDossier.ps1](partages/Get-DroitsDossier.ps1) | DACL locale, pas le droit effectif combiné SMB/NTFS. | `.\Get-DroitsDossier.ps1 -Dossier C:\Temp` |

## Poste

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [Get-EspaceDisque.ps1](poste/Get-EspaceDisque.ps1) | Volumes fixes avec lettre et seuil d’espace restant. | `.\Get-EspaceDisque.ps1 -SeuilPourcent 15` |
| [Get-SyntheseEvenements.ps1](poste/Get-SyntheseEvenements.ps1) | Échantillon borné par fenêtre, sans texte des messages. | `.\Get-SyntheseEvenements.ps1 -Journal System -Heures 12` |
| [Get-ChronologieSupport.ps1](poste/Get-ChronologieSupport.ps1) | Fenêtre horodatée sur DHCP, 802.1X, GPO, impression ou SMB ; sans messages. | `.\Get-ChronologieSupport.ps1 -Scenario DHCP -Minutes 20` |
| [Test-EmpreinteSHA256.ps1](poste/Test-EmpreinteSHA256.ps1) | Compare à l’empreinte publiée par une source de confiance. | `.\Test-EmpreinteSHA256.ps1 -Fichier .\fichier.zip -SHA256Attendu <SHA256>` |

## Linux et Samba

| Fichier | Ce qu’il fait | Exemple |
|---|---|---|
| [joindre-domaine-ad.sh](linux/joindre-domaine-ad.sh) | **Écriture** uniquement avec `--appliquer` ; realmd/adcli/SSSD. | `bash joindre-domaine-ad.sh ad.example.test tech` |
| [quitter-domaine-ad.sh](linux/quitter-domaine-ad.sh) | **Écriture** uniquement avec `--appliquer` et secours testé ; realmd/SSSD. | `bash quitter-domaine-ad.sh ad.example.test` |
| [test-partage-samba.sh](linux/test-partage-samba.sh) | Liste une seule racine SMB autorisée, sans afficher les noms. | `bash test-partage-samba.sh //fichiers.example.test/public EXAMPLE/tech` |
| [inspecter-samba.sh](linux/inspecter-samba.sh) | Validation locale et rôle via testparm ; aucune relance. | `bash inspecter-samba.sh /etc/samba/smb.conf` |
