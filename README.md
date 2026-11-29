![Kit Support IT : carnet de terrain réseau, identité, impression et partages](docs/assets/kit-support-it.svg)

# Kit Support IT

[![Tests Windows et Linux](https://github.com/sammyemkli-coder/kit-support-it/actions/workflows/tests.yml/badge.svg)](https://github.com/sammyemkli-coder/kit-support-it/actions/workflows/tests.yml) · [Versions](https://github.com/sammyemkli-coder/kit-support-it/releases) · [Licence MIT](LICENSE)

**Carnet de dépannage en français pour le support de proximité.** Des cas guidés et des scripts PowerShell/Bash autonomes pour l’école, l’entreprise et le lab privé.

[FAQ express](docs/faq.md) · [Cas guidés](docs/cas-terrain.md) · [Catalogue des scripts](scripts/README.md) · [Ateliers](docs/ateliers.md)

## Partir du symptôme

| Ticket | Premier test | Fiche |
|---|---|---|
| Mauvais réseau sur une prise | Relever le bail Ethernet, comparer avec une prise de même usage. | [Brassage et VLAN](docs/reseau.md) |
| Authentification réseau refusée | Noter l’heure et le rôle machine/utilisateur, puis corréler les journaux. | [802.1X](docs/cas-terrain.md#c03--wi-fi-ou-ethernet-8021x-refusé) |
| Lecteur absent ou partage refusé | Essayer l’UNC exact dans la session touchée. | [Partages SMB](docs/partages.md) |
| Imprimante hors ligne après remplacement | Vérifier la destination du port côté gestionnaire de la file. | [Impression](docs/impression.md) |
| Jonction ou confiance AD en échec | Vérifier le type de jonction, DNS, heure et accès au contrôleur. | [Identité](docs/identite.md) · [Windows, Linux et Scribe](docs/domaines-samba-scribe.md) |
| Poste lent ou sauvegarde douteuse | Reproduire dans les conditions de l’incident et conserver une mesure témoin. | [Exploitation](docs/exploitation.md) |

## Un fichier par tâche

Dans le [catalogue](scripts/README.md), ouvrir le fichier du script puis télécharger sa version brute, ou télécharger le ZIP d’une version. Passer les valeurs du site **au lancement**, sans modifier le code. Aucun lanceur ni module propre au dépôt : Windows PowerShell 5.1 pour les `.ps1`, Bash et les outils indiqués pour les `.sh`.

Essai hors ligne avec des adresses fictives :

```powershell
.\Test-SubnetIPv4.ps1 -Adresse 198.51.100.27 -SousReseau 192.0.2.0/24
```

Attendu : `DansPlage = False`. L’adresse est hors de la plage attendue ; ce résultat ne dit pas quel VLAN est configuré sur le port.

> [!IMPORTANT]
> Lire le script avant de le lancer et suivre la politique du poste. Les outils de jonction et de sortie AD sont signalés dans le catalogue et disposent d’un mode simulation ; ils ne sont pas destinés aux contrôleurs ni aux serveurs Scribe. Tester des cibles autorisées et anonymiser les sorties avant de les partager.

## Pour aller plus loin

- [Adapter au site](docs/environnements.md) · [Méthode d’intervention](docs/methode.md) · [Modèles](modeles/README.md).
- [Sources](docs/sources.md) · [Idées de scripts à valider](docs/idees-scripts.md) · [Historique](CHANGELOG.md).
- [Contribuer et relancer les tests](CONTRIBUTING.md). La CI couvre les simulations et tests hors ligne ; la jonction à un domaine réel reste un test de terrain.
