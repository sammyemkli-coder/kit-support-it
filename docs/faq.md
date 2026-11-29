# FAQ de terrain

Prendre le premier test qui distingue deux causes. Les observations ci-dessous ne valent que dans la session, sur l’interface et au moment testés.

| Symptôme | Premier test ou décision | Fiche |
|---|---|---|
| Pas le bon réseau sur une prise | IP/préfixe Ethernet + prise témoin du même usage, puis tracer prise → panneau → switch et VLAN effectif. | [Brassage](reseau.md#fiche-terrain--pas-le-bon-réseau-sur-la-prise) |
| Nouvelle prise sans lien | Cordon réputé bon et même appareil ; confirmer que la prise est réellement brassée. | [Réseau](reseau.md) |
| IPv4 en `169.254.x.x` | Vérifier DHCP attendu, lien et NAC avant de renouveler le bail. | [Réseau](reseau.md) |
| Deux appareils ont la même IP | Comparer baux, réservations et IP statiques ; concilier avec l’inventaire. Ne pas modifier les deux en même temps. | [Réseau](reseau.md) |
| Un PC fonctionne sur la prise, un autre pas | Comparer profil NAC, interface/dock et IP statique avant d’incriminer la prise. | [Réseau](reseau.md) |
| Le téléphone fonctionne, pas le PC derrière | Vérifier les chemins voix et données séparément ; tester le PC sur une prise de données autorisée. | [Réseau](reseau.md) |
| Le nom court échoue, le FQDN fonctionne | Comparer les suffixes DNS dans la session et sur le VPN. | [Réseau](reseau.md) |
| Ping en échec, application joignable | Rejouer le geste métier ; un échec ICMP isolé ne l’invalide pas. | [Réseau](reseau.md) |
| VPN connecté, intranet bloqué | Vérifier DNS interne puis route vers l’IP, notamment en cas de chevauchement de plages. | [Réseau](reseau.md) |
| AD introuvable à la jonction | Vérifier les DNS internes et les SRV puis le journal NetSetup et son code. | [Identité](identite.md) |
| Linux résout l’utilisateur AD mais la connexion est refusée | Contrôler la politique realmd/SSSD et les journaux de session ; `id` valide la résolution d’identité, pas PAM. | [Windows/Linux/Scribe](domaines-samba-scribe.md#linux) |
| Poste d’un établissement Scribe à préparer | Identifier le module et la version ; suivre la procédure académique, pas la jonction AD générique. | [Windows/Linux/Scribe](domaines-samba-scribe.md) |
| GPO absente pour une personne | Comparer RSoP utilisateur/ordinateur, OU, filtrage et loopback. | [Identité](identite.md) |
| GPO déclarée mais lecteur absent | Tester UNC dans la session et vérifier ciblage/mappage de la préférence. | [Identité](identite.md) |
| Mot de passe valide mais compte verrouillé à nouveau | Relever les horaires et chercher les anciens usages de la session avec l’équipe identité. | [Identité](identite.md) |
| Pas d’admin local disponible | Windows LAPS si prévu, compte de secours validé ou récupération officielle. | [Récupération](identite.md#récupération-autorisée) |
| Écran BitLocker après maintenance | Relever l’identifiant de clé et suivre le canal approuvé ; ne pas désactiver le chiffrement. | [Récupération](identite.md#récupération-autorisée) |
| Une imprimante hors ligne | Comparer le port de la file à la configuration réelle de l’imprimante. | [Impression](impression.md) |
| Tous les travaux attendent dans une file | Tester une page interne, vérifier état/port puis journal/file serveur. | [Impression](impression.md) |
| Une file ne s’installe pas | Relever l’erreur ; contrôler package signé et stratégie d’installation. | [Impression](impression.md) |
| PDF seul impossible à imprimer | Tester une page simple puis un PDF neutre avec autre lecteur. | [Impression](impression.md) |
| Lecteur réseau disparu, UNC accessible | Examiner les mappages de la session réelle, GPO et arrivée du VPN. | [Partages](partages.md) |
| Accès refusé malgré groupe ajouté | Contrôler les deux ACL, l’objet exact et le renouvellement du contexte de session. | [Partages](partages.md) |
| Partage lisible mais sauvegarde d’un document impossible | Distinguer écriture, renommage et suppression avec le propriétaire des données. | [Partages](partages.md) |
| NAS visible mais UNC inaccessible | Tester DNS puis TCP 445 ; vérifier identité/ACL sur le NAS sans activer SMB1. | [Partages](partages.md) |
| Poste lent uniquement l’après-midi | Relever processus, mémoire, espace et heure pendant l’incident ; comparer une machine témoin. | [Exploitation](exploitation.md) |
| Sauvegarde OK, restauration inconnue | Restaurer un fichier neutre vers une destination de test et l’ouvrir. | [Exploitation](exploitation.md) |
| Suspicion de hameçonnage | Ne pas ouvrir ni transférer hors procédure ; noter l’heure et alerter le canal interne. | [Exploitation](exploitation.md) |

## Quand le premier test ne suffit pas

- [802.1X : client, certificat ou RADIUS ?](cas-terrain.md#c03--wi-fi-ou-ethernet-8021x-refusé)
- [Lecteur absent seulement dans une salle](cas-terrain.md#c04--lecteur-présent-au-bureau-absent-en-salle)
- [NAS accessible depuis les anciens postes seulement](cas-terrain.md#c07--nas-inaccessible-depuis-les-nouveaux-postes)
- [Lien DFS en panne dans une seule agence](cas-terrain.md#c08--un-seul-site-ne-peut-plus-ouvrir-un-lien-dfs)

[Remonter un cas sans données internes](../CONTRIBUTING.md)
