# Reprendre le projet

- Dépôt : `kit-support-it`, branche `main`.
- Contrat : un fichier texte autonome par tâche, paramètres en console, aucun lanceur ni module maison. Pas de configuration d’infrastructure dans le code.
- Priorité : VLAN et brassage, AD et identité, impression, SMB, poste de travail. Documentation par symptôme et cas école / entreprise / lab privé.
- Les tests ne doivent joindre que la boucle locale. Aucune donnée ou topologie réelle dans le dépôt.
- Vérification : `powershell.exe -NoProfile -File tests/Test-Scripts.ps1`, puis contrôle des liens et de la CI. L’absence d’un AD ou d’un serveur d’impression dans la CI limite les tests d’intégration : ne pas confondre vérification locale et validation de production.
- Au redémarrage : `git status --short --branch`, `git log -5 --oneline`, puis `gh run list`. Commiter par lot. Ne pas remettre l’ancien prototype graphique dans le dépôt.
