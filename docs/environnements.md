# Adapter sans réécrire

| Terrain | Point sensible | Adapter le test |
|---|---|---|
| École / campus | Ports et SSID élèves, enseignants et invités distincts ; salles et postes mutualisés. | Comparer dans la même salle et avec le même rôle. Tester avec un compte de test non privilégié. Éviter les changements pendant examens ou cours ; ne pas exporter de données élèves. |
| PME | Un seul hôte ou NAS peut concentrer DHCP, DNS, fichiers et file d’impression. | Vérifier systématiquement le périmètre avant redémarrage. Documenter les dépendances et la reprise ; tester la restauration hors du chemin de production. |
| Entreprise multi-sites | NAC, DHCP central/relayé, VPN, DFS, site AD, files centralisées. | Indiquer site, parcours, session et plage horaire. Comparer deux postes du même segment avant de comparer des sites. Faire valider les modifications en baie. |
| Lab privé | Réseaux virtuels, plusieurs DHCP, pont/NAT/hôte-seul et restaurations d’instantanés. | Isoler les services du LAN réel. Vérifier le mode réseau et l’interface virtuelle. Faire un instantané pour rejouer un exercice, pas comme unique sauvegarde. |
| Atelier ou réseau contraint | VLAN équipement, dépendances métier et plages d’intervention limitées. | Ne pas utiliser un port de production comme prise témoin sans accord, ne pas scanner l’infrastructure. Relever sans débrancher puis escalader. |
| Entra/MDM, ou parc mixte | Le même symptôme ne signifie pas GPO ni même AD DS. | Identifier la source de configuration et la session. Pour Linux : `ip address`, `ip route get <IP>`, résolution avec les outils locaux, et `lpstat -t` si CUPS. Les `.ps1` ciblent Windows ; les [scripts Bash](../scripts/README.md#linux-et-samba) traitent AD et Samba. |

## Variables à demander au site

- Identité : type de jonction, domaine DNS, DNS internes, procédure LAPS et canal d’escalade.
- Réseau : prise et baie, interface réelle, VLAN d’usage, plage/CIDR, passerelle, méthode d’authentification.
- Impression : nom exact de la file, serveur ou connexion directe, protocole et port, procédure pour le serveur partagé.
- Fichiers : nom DNS officiel ou espace DFS, chemin exact, groupe d’accès validé par le propriétaire.

Passer ces valeurs en paramètres au moment du test ; conserver les exemples GitHub fictifs. Modèle : [fiche de site](../modeles/fiche-site.md).
