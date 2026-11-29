# Kit Support IT

**Carnet de terrain francophone et scripts autonomes pour le support informatique.** Une prise reçoit la mauvaise adresse, un lecteur réseau a disparu, une file d’impression est bloquée : partir du symptôme, faire un test qui départage les causes et savoir quand escalader.

[Commencer par la FAQ](docs/faq.md) · [Choisir un script](scripts/README.md) · [Adapter à son environnement](docs/environnements.md) · [S’exercer sur des cas fictifs](docs/ateliers.md) · [Voir les modèles](modeles/README.md)

| Situation | Ouvrir |
|---|---|
| Pas le bon réseau sur une prise, pas de bail DHCP, Wi-Fi ou VPN | [Réseau, VLAN et brassage](docs/reseau.md) |
| Jonction AD, GPO manquante, session ou compte bloqué | [Identité et récupération d’accès](docs/identite.md) · [Jonction Windows/Linux et Scribe](docs/domaines-samba-scribe.md) |
| Imprimante hors ligne, travaux bloqués, pilote refusé | [Impression](docs/impression.md) |
| Lecteur absent, partage inaccessible, accès en lecture seule | [Partages SMB et droits](docs/partages.md) |
| Poste lent, mise en service, sauvegarde ou incident suspect | [Poste et exploitation](docs/exploitation.md) |
| Collecte, escalade, retour arrière | [Méthode d’intervention](docs/methode.md) · [Fiche ticket](modeles/ticket.md) |

## Lancer un seul script

Dans GitHub, ouvrir le fichier `.ps1` voulu et le télécharger via **Raw**, ou télécharger le ZIP du dépôt. Lire le code et utiliser une console Windows PowerShell 5.1 dans le dossier du fichier. Ne pas changer la politique d’exécution : si le script est bloqué sur un poste administré, suivre le processus de validation local.

Exemple hors ligne prêt à lancer, avec des IP fictives :

```powershell
.\Test-SubnetIPv4.ps1 -Adresse 198.51.100.27 -SousReseau 192.0.2.0/24
```

Résultat attendu : `DansPlage = False`. Ce calcul écarte une hypothèse d’adressage ; il ne lit pas le VLAN réel du port.

## Périmètre

- Un fichier texte par tâche : pas d’interface, d’installation, de lanceur ni de module propre au dépôt.
- Aucun domaine, serveur ou chemin de production n’est inscrit dans les outils. Les valeurs propres au site se passent en paramètres.
- Diagnostics Windows et outils Linux ciblés : un poste ou une ressource autorisée, sans traitement de masse. Les fiches distinguent AD DS, Entra ID, groupe de travail, Samba/NAS et CUPS quand cela change le diagnostic.
- Pas de réparation automatique. Les scripts de jonction et sortie AD sont des exceptions en écriture, documentées et à lancer uniquement avec validation. Des lectures réseau peuvent laisser des traces ou déclencher l’authentification intégrée ; vérifier la cible avant un test SMB.
- Les tests automatisés ne nécessitent ni domaine ni imprimante. Voir leurs limites dans [contribuer](CONTRIBUTING.md).

[Sources et inspirations](docs/sources.md) · [Contribuer](CONTRIBUTING.md) · [Licence MIT](LICENSE)
