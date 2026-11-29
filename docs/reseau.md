# Réseau · VLAN · brassage

**Une IP différente du plan n’identifie pas la cause.** Le poste peut lire le Wi-Fi au lieu de l’Ethernet, porter une IP statique, conserver un bail, recevoir une politique NAC ou être raccordé au mauvais port. Déterminer d’abord quelle interface porte l’IP et le trafic testé.

```mermaid
flowchart LR
  P[Poste] --> J[Prise murale]
  J --> B[Panneau de brassage]
  B --> S[Port du switch]
  S --> V[VLAN effectif]
  V --> D[Passerelle et DHCP]
```

Le panneau ne décide pas du VLAN. Le cordon en baie relie la prise à un port dont la configuration ou la politique d’accès fixe le réseau effectif. Un port d’accès sert généralement un VLAN de données non tagué ; un trunk transporte plusieurs VLAN. Des exceptions existent : voix, ports hybrides, attribution dynamique 802.1X/MAB.

## Fiche terrain : pas le bon réseau sur la prise

1. Relever l’identifiant de prise, le local, l’heure, l’interface active, l’IP, le préfixe, la passerelle et si le DHCP est actif. Utiliser [Get-EtatInterfaces](../scripts/reseau/Get-EtatInterfaces.ps1) et vérifier le chemin avec [Get-RouteVersIP](../scripts/reseau/Get-RouteVersIP.ps1). Ne pas couper le seul accès de télémaintenance.
2. Comparer avec une prise **connue du même usage** (et, en cas de NAC, un appareil de test autorisé de même profil). Isoler une variable : même poste et même cordon, ou autre cordon réputé bon sur la prise initiale. Une IP dans la plage attendue ne prouve pas le VLAN.
3. Vérifier `prise → panneau/port → cordon → switch/port`. Lire les étiquettes aux deux extrémités. Si autorisé, corréler avec la MAC du poste, la table MAC du switch et la session NAC. Une MAC peut être apprise derrière un téléphone ou un uplink ; ne pas débrancher sur cette seule indication.
4. Contrôler le mode du port et le VLAN de données **effectif**, puis l’autorisation 802.1X/MAB. Si le port est correct, vérifier étendue/relai DHCP, disponibilité des baux et cohérence des DNS/passerelle distribués. En multi-site, vérifier avec l’équipe réseau si le VLAN d’accès existe bien sur le chemin utile, sans toucher aux trunks pour un essai.
5. Si le cordon est mal brassé, faire valider le bon port, consigner les deux extrémités avant/après, déplacer une seule liaison et vérifier bail, DNS interne et service métier. Restaurer le port initial si un autre équipement perd l’accès ou si le résultat diffère de l’attendu. Mettre à jour le plan après validation.

## Raccourcis de diagnostic

| Observation | Suivant |
|---|---|
| Pas de lien | Cordon connu, dock, port désactivé, prise non brassée ; testeur seulement avec la méthode et la connectique adaptées. |
| `169.254.x.x` en IPv4 alors que DHCP attendu | Windows s’est auto-attribué une IPv4 ; examiner lien, autorisation, VLAN et réponse DHCP. Ce n’est pas une preuve de mauvais brassage. |
| Mauvais réseau sur plusieurs prises | Comparer le premier changement commun : switch, politique NAC, étendue, relais, déplacement. Éviter les remédiations poste par poste. |
| IP et route correctes, FQDN en échec | Comparer résolution A/AAAA depuis le client et son résolveur autorisé. Tester FQDN puis nom court pour isoler le suffixe. Ne pas remplacer le DNS AD par un DNS public. |
| Ping en échec mais service opérationnel | ICMP et port applicatif sont des preuves différentes. Tester le port exact, puis le service lui-même. |
| Wi-Fi connecté, mais réseau d’invités | Vérifier SSID et profil, portail captif, adresse/route. Si Wi-Fi d’entreprise : comparer le rôle NAC et le certificat attendu selon l’équipe réseau. |
| VPN connecté, application interne inaccessible | Vérifier la route vers l’IP du service et le DNS interne ; une plage locale identique à une plage distante peut détourner le trafic. Comparer nom et trajet depuis un témoin. |

## Cas fictif résolu

Une prise de salle pédagogique doit fournir le VLAN 120 (`192.0.2.0/24`). Depuis l’Ethernet, le poste reçoit `198.51.100.27/24`, réseau attendu au VLAN 140. Sur une prise témoin de la même salle il reçoit `192.0.2.27/24`. Le relevé de baie montre que le panneau 17 a été raccordé à un port d’accès 140. Le déplacement validé vers le port 120 est suivi d’un bail du bon réseau et d’une ouverture de la ressource prévue. Le diagnostic s’appuie sur le chemin constaté et le retest, pas seulement sur l’IP.

[Plan CSV fictif](../modeles/brassage-exemple.csv) · [Vérifier le plan hors ligne](../scripts/reseau/Test-PlanBrassage.ps1) · [Références réseau](sources.md#références-de-dépannage)
