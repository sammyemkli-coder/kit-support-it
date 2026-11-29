# Impression : suivre le document jusqu’au périphérique

```text
Application → file du client → serveur / file partagée (si présent) → port → imprimante
```

1. Faire envoyer une page de test autorisée et non sensible. Un document précis échoue ? Essayer une page simple depuis une autre application avant de toucher au pilote.
2. Contrôler l’écran de l’imprimante : état, bourrage, bac, papier, mise en attente par badge/PIN. Une page interne qui sort valide surtout la mécanique ; elle ne teste pas la file Windows.
3. Relever [file, pilote et port](../scripts/impression/Get-FileImpression.ps1), puis [l’état des travaux](../scripts/impression/Get-TravauxImpression.ps1). Vérifier que le port désigne le bon matériel, notamment après remplacement. Dans une architecture avec serveur, tester depuis le client **et** depuis le serveur d’impression si habilité.
4. Si le port réseau est connu, tester uniquement le protocole configuré : TCP 9100 pour RAW/JetDirect, 631 pour IPP selon la configuration, ou autre port documenté. Un port ouvert n’atteste ni la bonne file ni le bon pilote. Pour CUPS, `lpstat -t` synthétise l’état ; relire la sortie avant partage.
5. Si l’accès au serveur et l’impression directe sont deux chemins différents, ne pas les confondre : le second peut court-circuiter la comptabilisation et la rétention des travaux. Ne pas détourner la politique d’impression pour rétablir un utilisateur.

| Symptôme | Piste / piège |
|---|---|
| Tous les travaux bloqués | Déterminer si toutes les files du serveur sont en panne ou seulement la file ciblée. Relancer le spouleur ne doit pas être le premier geste sur un serveur partagé. |
| Hors ligne alors que l’imprimante répond | Vérifier port, état remonté par SNMP le cas échéant, réglage de la file et disponibilité réelle ; ne pas désactiver SNMP à l’aveugle. |
| Pilote refusé après ajout d’une file | Vérifier package signé, source, stratégie et droits. Ne pas desserrer globalement les protections Point and Print. |
| Sortie sur la mauvaise imprimante | Contrôler la destination effective dans l’application et l’association file/port sur le serveur ; prélever une seule page de test identifiée. |
| Test Windows OK, PDF métier KO | Tester un PDF neutre et un autre lecteur ; vérifier options de rendu, format, bac, pilote et taille du document. |

Avant de supprimer un travail, confirmer propriétaire, impact et accord. Ne pas vider la file entière pour débloquer un ticket individuel.
