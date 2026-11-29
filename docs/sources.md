# Sources et inspirations

## Métier et organisation

- [France Compétences – technicien informatique de proximité](https://www.francecompetences.fr/recherche/rncp/40799/) et [fiche historique d’assistance informatique](https://www.francecompetences.fr/recherche/rncp/37681/) : assistance, suivi des incidents et mise en service des équipements.
- [O*NET – Computer User Support Specialists](https://www.onetonline.org/link/details/15-1232.00) : le dépannage, l’installation du matériel, l’aide aux utilisateurs et la traçabilité des incidents donnent le périmètre de départ. Le référentiel décrit le métier ; ce dépôt ne prétend pas mesurer la fréquence de chaque panne.
- [MSEndpointMgr / Intune](https://github.com/MSEndpointMgr/Intune) : inspiration pour le classement par tâche ; les outils du kit ne supposent pas Intune.
- [PowerShell-Docs](https://github.com/MicrosoftDocs/PowerShell-Docs) : séparation des exemples exécutables et des explications ; sorties objets plutôt que tableaux formatés dans les scripts.
- [NetBox / traçage des câbles](https://netboxlabs.com/docs/netbox/models/dcim/cable/) : représenter les extrémités et suivre le chemin réel. Le CSV du kit convient à un petit plan, pas à toutes les topologies.

Aucun code de ces projets n’est incorporé.

## Références de dépannage

| Domaine | Documentation primaire |
|---|---|
| Réseau | [Cisco : ports d’accès et trunks](https://www.cisco.com/c/en/us/support/docs/smb/switches/Cisco-Business-Switching/kmgmt-2528-assign-interface-vlan-as-access-or-trunk-port-cbs.html), [Microsoft : client DHCP](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-problems-dhcp-client), [Microsoft : client DNS](https://learn.microsoft.com/windows-server/networking/dns/troubleshoot/troubleshoot-dns-client) |
| Identité | [Jonction AD](https://learn.microsoft.com/en-us/troubleshoot/windows-server/identity/active-directory-domain-join-troubleshooting-guidance), [GPO](https://learn.microsoft.com/fr-fr/troubleshoot/windows-server/group-policy/applying-group-policy-troubleshooting-guidance), [Entra et dsregcmd](https://learn.microsoft.com/fr-fr/entra/identity/devices/troubleshoot-device-dsregcmd) |
| Récupération | [Windows LAPS](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview), [Récupération BitLocker](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/recovery-overview) |
| Impression | [Dépannage impression Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices), [Manuel CUPS : lpstat](https://openprinting.github.io/cups/doc/man-lpstat.html) |
| Fichiers | [Dépannage SMB](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-smb-guidance), [Manuel Samba : testparm](https://www.samba.org/samba/docs/current/man-html/testparm.1.html) |
| Exploitation | [ANSSI : guide d’hygiène informatique](https://cyber.gouv.fr/sites/default/files/2017/01/guide_hygiene_informatique_anssi.pdf) |

## Repères pour les cas terrain

Les [cas guidés](cas-terrain.md) sont fictifs : les sources documentent les mécanismes et les procédures, pas leur fréquence dans un parc.

- **Écoles** : [CARINE et référentiel Wi-Fi du ministère de l’Éducation nationale](https://www.education.gouv.fr/les-referentiels-450069) · [authentification 802.1X et corrélation NPS](https://learn.microsoft.com/fr-fr/troubleshoot/windows-client/networking/802-1x-authentication-issues-troubleshooting).
- **Partages et mappages** : [bouclage GPO](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-processing) · [accès DFSN](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/dfsn-access-failures) · [signature SMB](https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-signing).
- **Exploitation** : [résolution DNS sur VPN](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/vpn/vpn-name-resolution) · [dépannage de l’impression](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printer-guidance).

## Intégration AD et EOLE

- [Microsoft : Add-Computer](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/add-computer?view=powershell-5.1) et [Remove-Computer](https://learn.microsoft.com/en-us/powershell/module/Microsoft.PowerShell.Management/remove-computer?view=powershell-5.1).
- [realmd : realm](https://www.freedesktop.org/software/realmd/docs/realm.html) et [Ubuntu : SSSD avec AD](https://ubuntu.com/server/docs/how-to/sssd/with-active-directory/). Le chemin d’un [serveur Samba membre avec Winbind](https://ubuntu.com/server/docs/samba-active-directory/) est distinct.
- [Portail EOLE](https://pcll.ac-dijon.fr/eole/documentations/), [compatibilité EOLE / postes Windows](https://pcll.ac-dijon.fr/eole/compatibilite-eole-client-windows-10/) et [Évolution de Scribe 2.7](https://pcll.ac-dijon.fr/eole/amelioration-scribe-2-7/) : choisir la documentation de la version installée.
