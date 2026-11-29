# Contribuer

Proposer un cas élagué : symptômes, impact, environnement, test discriminant, preuve attendue, limites et escalade. Remplacer les noms réels et IP internes par des exemples réservés ou fictifs. Ne pas joindre les exports bruts.

Pour un script : un fichier autonome, paramètres documentés, pas de secret ni de téléchargement implicite. Tester sur une cible explicite, préférer la lecture. Un changement est séparé, simulable et accompagné d’une confirmation, de contrôles de portée et d’un parcours de secours. Éviter un script pour une commande évidente si elle n’apporte ni garde-fou ni interprétation.

```text
powershell.exe -NoProfile -File tests/Test-Scripts.ps1
powershell.exe -NoProfile -File tests/Test-DomainWindows.ps1
powershell.exe -NoProfile -File tests/Test-DiagnosticsTerrain.ps1
bash tests/test-domain-linux.sh
python tests/check-doc-links.py
```

La CI vérifie syntaxe, comportement hors ligne, validation et boucle locale ; pas de jonction réelle, de serveur d’impression ni de domaine Samba/Scribe. Pour annoncer un test terrain, fournir OS/version, rôle, méthode, résultat avant/après et retour arrière, sans données de production.
