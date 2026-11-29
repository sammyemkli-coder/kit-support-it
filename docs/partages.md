# Partages SMB et droits

**Commencer par le chemin UNC exact dans la session touchée**, puis seulement par la lettre réseau. Tester la cible autorisée ; une demande SMB peut authentifier la session vers le serveur.

| Test | Ce qu’il distingue |
|---|---|
| Résolution du nom depuis le client | Nom/suffixe vers IP, pas l’accès à la ressource. Pour DFS, noter l’espace de noms et demander la cible réelle si un seul site est touché. |
| Test TCP 445 vers le serveur identifié | Chemin TCP dans le cas courant, pas droits ni ouverture de partage. Ne pas ouvrir 445 sur Internet pour contourner un VPN. |
| Lecture des métadonnées du chemin UNC | Nom, accès réseau et capacité à voir cet objet à cet instant ; ni lecture de tous les fichiers ni écriture. |
| Comparaison avec l’utilisateur autorisé et la même ressource | Session/contexte, groupes et ACL, plutôt qu’un test en administrateur qui masque le problème. |

### Droits

Sur un serveur Windows, examiner **les droits du partage et les droits NTFS** de l’objet visé, y compris l’héritage et les refus applicables ; les ACL d’un parent ou d’un autre chemin ne prouvent pas celles du dossier exact. Un accès réseau doit satisfaire les deux couches. Gérer les accès via des groupes validés par le propriétaire de données, par exemple `GG_Compta` → `DL_Compta_RW` → permissions sur la ressource (modèle AGDLP en AD). Ne pas ajouter `Tout le monde` pour confirmer une hypothèse. Après changement de groupe, vérifier avec une nouvelle session contrôlée ou la procédure locale de renouvellement du contexte.

Sur Samba ou un NAS, vérifier également la correspondance d’identités, le système de fichiers et les permissions du NAS. `testparm -s` valide la configuration chargeable de Samba, pas l’accès fonctionnel depuis le client.

- **UNC fonctionne, lettre absente** : [voir les mappages de la session](../scripts/partages/Get-LecteursSMB.ps1), puis vérifier GPO, ciblage, démarrage hors réseau/VPN et conflit de lettre. Une console élevée peut avoir une vue différente.
- **Lecture autorisée, écriture refusée** : confirmer l’opération exacte ; création, renommage, remplacement et suppression peuvent demander des droits différents. Ne tester une écriture que dans une zone autorisée avec un fichier neutre et un nettoyage prévu.
- **La fenêtre demande des identifiants** : vérifier nom officiel du serveur, contexte domaine/VPN, session SMB existante et politique d’authentification. Ne pas activer SMB1 ni accès invité pour « voir si ça marche ».
