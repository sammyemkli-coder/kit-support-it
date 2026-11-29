# Idées de scripts à tester avant de les ajouter

Un script doit faire gagner un test ou éviter une erreur. Une commande native claire reste préférable à un fichier qui ne fait que la renommer. Les idées ci-dessous ne sont **pas** encore des fonctions livrées.

| Priorité | Idée | Ce qui ferait gagner du temps | Critère avant ajout |
|---|---|---|---|
| Haute | Comparer deux observations réseau | Montrer le delta IP/préfixe, passerelle, serveur DHCP et DNS après déplacement ou changement de VPN. | Deux fichiers locaux, champs limités, distinguer champ absent de valeur changée, exemples fictifs et test du format. |
| Haute | Résumer les références DFS d’un seul lien | Associer un UNC précis à sa cible active et à son expiration, sans purger le cache. | Vérifier la présence de `dfsutil` et la robustesse sur deux langues de Windows ; aucun inventaire de tous les liens par défaut. |
| Moyenne | Comparer deux inventaires de files d’impression | À partir d’exports limités : détecter changement de pilote, de port ou de protocole après migration. | Distinguer file de serveur, pool et connexion cliente, et ignorer les données SNMP sensibles. |
| Moyenne | Comparer les règles DNS d’un VPN à une zone | Indiquer quelle règle NRPT s’applique au suffixe fourni, si le client expose cette information. | Prouver le comportement sur un VPN géré et afficher `non applicable` pour les clients qui n’utilisent pas NRPT. |
| Moyenne | Prévol Scribe côté poste | Aider à distinguer jonction, préparation locale et accès effectif, sans installer aucun agent. | Demander le module/version et faire valider deux environnements EOLE par un administrateur du parc. Aucun téléchargement implicite. |

Pour proposer un autre outil : indiquer le ticket visé, les entrées qui changent selon le site, le résultat interprétable et un test reproductible. Voir [les règles de contribution](../CONTRIBUTING.md).
