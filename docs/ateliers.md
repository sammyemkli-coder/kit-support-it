# Trois ateliers pour prendre le kit en main

Les scénarios d’école, d’entreprise et de lab sont fictifs. Ne pas utiliser un réseau de production ni démarrer un serveur DHCP sur un réseau en pont pour reproduire un atelier.

## École — une prise reçoit le mauvais réseau

**Données de départ.** VLAN pédagogique 120 : `192.0.2.0/24`. Le poste indique `198.51.100.27/24` sur Ethernet. La prise voisine fonctionne pour le même poste.

1. Depuis le dossier du script, exécuter `.\Test-SubnetIPv4.ps1 -Adresse 198.51.100.27 -SousReseau 192.0.2.0/24`. Attendu : hors plage. Noter ce que le résultat n’établit pas : le port effectif et la cause de l’écart.
2. Copier le [plan fictif](../modeles/brassage-exemple.csv) dans le répertoire de travail. Exécuter `.\Test-PlanBrassage.ps1 -FichierCsv .\brassage-exemple.csv`. Modifier **une copie** pour réutiliser le même port de switch sur deux prises. Attendu : doublon signalé. Même un CSV valide ne garantit pas le brassage réel.
3. Rédiger un [ticket](../modeles/ticket.md) avec prise, test, résultat et escalade. Critère de fin sur le terrain : bail correct et service métier accessible après l’intervention validée.

## Entreprise — le lecteur réseau a disparu après le VPN

**Données de départ.** Le nom se résout, TCP 445 est accessible, l’UNC fonctionne dans la session de la personne, mais la lettre attendue manque.

1. Expliquer pourquoi l’UNC et le TCP ne prouvent pas le mappage. Ouvrir le [catalogue](../scripts/README.md#partages) et choisir le script qui interroge la session, pas celui qui lit une ACL.
2. Comparer le contexte avant/après connexion au VPN et la visibilité du lecteur dans la session utilisateur. Vérifier ciblage et conflit de lettre. Un contrôle en console élevée n’est pas un témoin équivalent.
3. Critère de fin : le raccourci habituel fonctionne dans la session réelle, et le test est refait après un nouveau scénario de connexion. Aucun assouplissement SMB ou NTFS n’est requis pour tester une lettre absente.

## Lab privé — préparer une jonction et une sortie AD Linux

1. Télécharger les [deux scripts Linux](../scripts/README.md#linux-et-samba). Lancer avec `ad.example.test` et sans `--appliquer` : les commandes sont affichées sans modifier le système.
2. Expliquer la différence entre retirer l’inscription locale et demander la suppression/désactivation distante avec `--compte-distant`. Vérifier la procédure de secours avant toute opération réelle.
3. Sur des VM jetables isolées et avec un domaine de test configuré, préparer un compte local, une console et un retour arrière. Suivre [le guide](domaines-samba-scribe.md), puis noter le résultat de `realm list`, de la résolution utilisateur, d’une connexion réelle et du retour arrière. Ce scénario facultatif n’est pas exécuté par la CI.
