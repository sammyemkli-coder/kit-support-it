# Reprendre le projet

- Dépôt : `kit-support-it`, branche `main`.
- Contrat : un fichier texte autonome par tâche, paramètres en console, aucun lanceur ni module maison. Pas de configuration d’infrastructure dans le code.
- Livré : réseau/brassage, identité, impression, SMB et poste ; jonction et sortie AD Windows/SSSD ; diagnostic Samba et parcours EOLE/Scribe.
- La v0.2.0 ajoute les cas guidés, les diagnostics en lecture seule et des pistes dans [docs/idees-scripts.md](docs/idees-scripts.md).
- Prochain jalon : consigner des comptes rendus de validation terrain avec un poste client Windows, un poste client Linux et un serveur Samba/EOLE de test. Aucune modification d’un serveur existant sans demande dédiée.
- Les tests ne doivent joindre que la boucle locale. Aucune donnée ou topologie réelle dans le dépôt.
- Vérification : suivre toutes les commandes de [CONTRIBUTING.md](CONTRIBUTING.md), puis relire le résultat GitHub Actions du dernier commit. L’absence d’un AD ou d’un serveur d’impression dans la CI limite les tests d’intégration : ne pas confondre vérification locale et validation de production.
- Au redémarrage : `git status --short --branch`, `git log -5 --oneline`, puis `gh run list`. Commiter par lot. Ne pas remettre l’ancien prototype graphique dans le dépôt.
