# Cas de terrain

Scénarios fictifs, inspirés de parcours de dépannage documentés. Les symptômes ne constituent pas un classement statistique. Chaque fiche sépare **l’observation**, **le test qui départage** et **la validation**. Les modifications sont à faire après accord et sur le plus petit périmètre possible.

| Contexte | Ticket | Premier test utile |
|---|---|---|
| École | [C01 — Une salle reçoit un autre réseau](#c01--une-salle-reçoit-un-autre-réseau) | Même appareil, deux prises de même usage. |
| École / entreprise | [C02 — Lien établi, mais adresse 169.254](#c02--lien-établi-mais-adresse-169254) | Lire le bail et corréler l’heure côté DHCP/NAC. |
| École / entreprise | [C03 — Wi-Fi ou Ethernet 802.1X refusé](#c03--wi-fi-ou-ethernet-8021x-refusé) | Comparer le journal du client et le motif côté RADIUS. |
| École | [C04 — Lecteur présent au bureau, absent en salle](#c04--lecteur-présent-au-bureau-absent-en-salle) | Même utilisateur, UNC puis GPO utilisateur sur chaque poste. |
| École | [C05 — Nouveau poste Scribe, session sans ressources](#c05--nouveau-poste-scribe-session-sans-ressources) | Contrôler la préparation du poste et tester le partage exact. |
| PME | [C06 — Imprimante hors ligne après remplacement](#c06--imprimante-hors-ligne-après-remplacement) | Relever la destination du port depuis le gestionnaire de la file. |
| PME | [C07 — NAS inaccessible depuis les nouveaux postes](#c07--nas-inaccessible-depuis-les-nouveaux-postes) | Distinguer chemin réseau, refus d’invité et signature. |
| Entreprise | [C08 — Un seul site ne peut plus ouvrir un lien DFS](#c08--un-seul-site-ne-peut-plus-ouvrir-un-lien-dfs) | Relever la cible référencée, pas seulement le nom de l’espace. |
| Entreprise | [C09 — VPN connecté, intranet inaccessible](#c09--vpn-connecté-intranet-inaccessible) | Tester FQDN, IP et route depuis le poste touché. |
| Lab / entreprise | [C10 — Relation d’approbation perdue](#c10--relation-dapprobation-perdue) | Vérifier DNS, heure et accès DC avant le canal sécurisé. |
| École / entreprise | [C11 — Ajout d’imprimante exige un administrateur](#c11--ajout-dimprimante-exige-un-administrateur) | Comparer package, version et événement sur un poste pilote. |

## C01 — Une salle reçoit un autre réseau

**Signal.** Après un déménagement, un poste obtient une IPv4 valide mais dans le réseau invités. Internet fonctionne, pas les ressources pédagogiques.

1. Confirmer l’interface qui porte l’IP avec [Get-EtatInterfaces](../scripts/reseau/Get-EtatInterfaces.ps1), puis relever le serveur et l’expiration avec [Get-BailDHCPv4](../scripts/reseau/Get-BailDHCPv4.ps1). Vérifier l’usage prévu de la prise avant de comparer.
2. Sur la prise de référence, le même poste obtient le bon bail. Sur la prise suspecte, remonter l’étiquette jusqu’au port actif et demander le VLAN **effectif** : un VLAN de quarantaine peut provenir de la politique du port, même lorsque le cordon est au bon endroit.
3. Dans ce scénario, le port trouvé est bien un port invités. Faire autoriser et documenter le déplacement d’un seul cordon. **Valider** bail, route et ouverture d’une ressource pédagogique ; vérifier qu’aucune autre liaison n’a perdu son service.

[Chemin de vérification prise → baie → switch](reseau.md#fiche-terrain--pas-le-bon-réseau-sur-la-prise).

## C02 — Lien établi, mais adresse 169.254

**Signal.** Le lien est actif sur plusieurs postes d’une salle, mais ils n’obtiennent pas d’IPv4 exploitable alors que d’autres salles fonctionnent.

1. Confirmer que DHCP est prévu et que l’IPv4 locale est bien link-local. Relever le début de panne, lire [le bail déclaré](../scripts/reseau/Get-BailDHCPv4.ps1) puis [la chronologie DHCP](../scripts/poste/Get-ChronologieSupport.ps1). Un ancien bail affiché ne prouve pas que le serveur répond aujourd’hui.
2. Faire comparer le VLAN des ports concernés, l’état de l’autorisation réseau, l’étendue et le relais côté réseau. Si une collecte autorisée est nécessaire, corréler la même tentative côté client et serveur : la demande arrive-t-elle ? Une offre repart-elle ? Le client la reçoit-il ?
3. Dans ce scénario, les requêtes n’atteignent pas le serveur depuis le VLAN de la salle ; le relais attendu manque après un changement. **Valider** après remise en conformité sur deux prises, avec un témoin hors de la zone. Ne pas configurer une IP statique pour masquer la panne.

[Source : Microsoft, dépannage DHCP client](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-problems-dhcp-client).

## C03 — Wi-Fi ou Ethernet 802.1X refusé

**Signal.** La liaison ou le SSID est visible, mais un lot de nouveaux postes ne passe pas l’authentification. Les anciens postes fonctionnent au même endroit.

1. Comparer une machine saine et une machine touchée dans le même rôle. Relever l’heure, le type de connexion et le mode d’authentification prévu. Utiliser [Get-ChronologieSupport](../scripts/poste/Get-ChronologieSupport.ps1) avec `Filaire8021X` ou `Wifi8021X`.
2. Si le site utilise NPS, demander la corrélation des événements `6272` (accepté) / `6273` (rejeté) et du **code de motif** ; pour un autre RADIUS, demander l’équivalent. En EAP-TLS, vérifier dans le bon magasin la présence, la validité et la chaîne du certificat attendu, selon le rôle machine ou utilisateur.
3. Dans ce scénario, la stratégie d’enrôlement n’a pas livré le certificat machine. Test sur un poste pilote après correction de l’enrôlement. **Valider** authentification, VLAN attendu et ressource métier. Ne pas désactiver la validation du certificat ni déplacer le poste vers un rôle plus permissif.

[Source : Microsoft, authentification 802.1X](https://learn.microsoft.com/fr-fr/troubleshoot/windows-client/networking/802-1x-authentication-issues-troubleshooting) · [Contexte scolaire : référentiel Wi-Fi Éduscol](https://www.education.gouv.fr/les-referentiels-450069).

## C04 — Lecteur présent au bureau, absent en salle

**Signal.** Le même compte ouvre le chemin UNC depuis deux postes, mais ne voit la lettre attendue que sur l’un d’eux.

1. Tester dans la **session standard**. Comparer [les lecteurs SMB](../scripts/partages/Get-LecteursSMB.ps1) et la sortie de [Get-ResumeGPO](../scripts/identite/Get-ResumeGPO.ps1) en portée utilisateur, sans confondre console élevée et usage réel.
2. Vérifier l’OU du poste, le ciblage de la préférence et le mode de bouclage GPO : *Fusionner* combine les listes avec priorité aux paramètres liés au poste en cas de conflit ; *Remplacer* écarte la liste habituelle de l’utilisateur. Comparer avec un autre poste **de la même salle** pour distinguer un cas isolé d’un comportement voulu.
3. Dans ce scénario, la salle utilise *Remplacer* et le lecteur métier a été omis de sa stratégie. Faire corriger le périmètre pilote plutôt que d’abaisser les ACL. **Valider** à la prochaine ouverture de session, pour le public autorisé et pour un compte qui ne doit pas recevoir ce lecteur.

[Source : Microsoft, traitement GPO et bouclage](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-processing).

## C05 — Nouveau poste Scribe, session sans ressources

**Signal.** Après renouvellement d’une salle, un utilisateur se connecte, mais n’obtient ni le lecteur attendu ni la file commune. Les anciens postes continuent de fonctionner.

1. Identifier **module EOLE et version**. Comparer le parcours de préparation et l’état d’intégration d’un poste pilote et d’un ancien poste. Demander à l’équipe de vérifier l’état de la clé du poste et du ciblage sur les versions Scribe/AmonEcole qui utilisent le mécanisme décrit par EOLE.
2. Avec le même rôle, tester d’abord le chemin UNC exact. S’il fonctionne, chercher le défaut de mappage ou de configuration client. S’il échoue également sur un poste sain pour ce compte, distinguer droits, serveur et compte avant de réinstaller.
3. Dans ce scénario, la préparation du nouveau poste n’est pas terminée. Faire reprendre la procédure officielle sur un poste pilote. **Valider** une nouvelle connexion, les lecteurs attendus et une page neutre sur la file autorisée. Ne pas appliquer la jonction générique au serveur Scribe.

[Guide du dépôt](domaines-samba-scribe.md) · [Source : EOLE, intégration des clients Windows](https://pcll.ac-dijon.fr/eole/compatibilite-eole-client-windows-10/) · [Cas d’usage Scribe/Seth publiés par EOLE](https://pcll.ac-dijon.fr/eole/cas-dusages-scribe-seth-eole/).

## C06 — Imprimante hors ligne après remplacement

**Signal.** La nouvelle machine imprime sa page interne, mais la file partagée reste hors ligne pour tout le service.

1. Depuis le système qui héberge la file, [associer la file à son port](../scripts/impression/Get-PortFileImpression.ps1). Comparer destination, port et protocole à l’état du périphérique. `PortNonExpose` sur un poste client n’est pas une panne : vérifier côté serveur.
2. Tester la destination **configurée**, avec un [test TCP ciblé](../scripts/reseau/Test-PortTCP.ps1) sur le port prévu. Si la destination répond encore, ce peut être une autre imprimante ; vérifier l’identité du matériel via les moyens approuvés. Si la destination est correcte mais que l’état est faux, vérifier le moniteur du port et la remontée d’état SNMP, sans les désactiver à l’aveugle.
3. Dans ce scénario, la file pointe encore sur l’ancienne adresse. Faire valider le port de remplacement et consigner l’ancien pour le retour arrière. **Valider** une page neutre depuis le serveur, puis depuis la file du poste utilisateur. Ne pas vider toutes les files.

[Sources : Microsoft, démarche impression](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) et [classe des ports TCP/IP](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-tcpipprinterport).

## C07 — NAS inaccessible depuis les nouveaux postes

**Signal.** TCP 445 répond, mais des postes récents refusent le même partage qu’un poste ancien ouvre. Un message indique un accès invité bloqué ou une signature invalide.

1. Relever le message exact et le contexte de connexion. [Get-EtatClientSMB](../scripts/partages/Get-EtatClientSMB.ps1) sépare la configuration locale des connexions déjà établies. Une connexion refusée ne peut pas apparaître comme session négociée ; vérifier [les journaux SMB](../scripts/poste/Get-ChronologieSupport.ps1) et les traces serveur autorisées. Un champ absent signifie **non exposé**, pas désactivé.
2. Comparer sur un poste témoin puis faire vérifier la politique du NAS ou de Samba : compte nommé, négociation/signature et firmware. Un test depuis un client moins strict n’est pas une preuve de compatibilité avec la politique du parc.
3. Dans ce scénario, le partage utilisait un accès invité. Mettre en service un partage authentifié compatible avec les exigences locales, avec groupes et droits validés par le propriétaire. **Valider** l’accès attendu et le refus pour un compte non habilité. Ne pas activer SMB1 ou l’invité et ne pas relâcher globalement la signature côté client.

[Sources : Microsoft, signature SMB](https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-signing) et [manuel Samba, `server signing` / `map to guest`](https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html).

## C08 — Un seul site ne peut plus ouvrir un lien DFS

**Signal.** Le même UNC de domaine fonctionne au siège mais pas depuis une agence. Le groupe de l’utilisateur n’a pas changé.

1. Depuis l’agence, relever le chemin complet, l’heure et la session. Si `dfsutil` est disponible et que la procédure l’autorise, consulter `dfsutil /pktinfo` après l’essai et noter la cible référencée et son état, **avant** de purger quoi que ce soit.
2. Comparer la référence avec un poste témoin du site puis du siège. Demander à l’équipe fichiers de vérifier site/sous-réseau AD, références et disponibilité de la cible. Tester, avec autorisation, DNS et port de cette cible ; l’ouverture directe du serveur est un test, pas un remplacement permanent de l’UNC métier.
3. Dans ce scénario, le sous-réseau de l’agence est rattaché au mauvais site AD. **Valider** après correction avec la cible attendue, puis ouvrir le même UNC via une nouvelle session de test dans l’agence. Éviter de modifier les droits avant d’avoir identifié la cible réellement utilisée.

[Source : Microsoft, accès aux espaces de noms DFS](https://learn.microsoft.com/fr-fr/troubleshoot/windows-server/networking/dfsn-access-failures).

## C09 — VPN connecté, intranet inaccessible

**Signal.** Le tunnel est établi, mais un site interne ne s’ouvre pas depuis un réseau donné.

1. Faire résoudre le FQDN habituel dans la session touchée. Comparer avec le résolveur interne approuvé si joignable et relever la route vers l’IP obtenue via [Get-RouteVersIP](../scripts/reseau/Get-RouteVersIP.ps1).
2. Si le nom échoue mais que la route vers l’IP attendue est correcte, examiner suffixes, règles DNS du VPN et NRPT si applicable. Si le nom est correct mais que la route choisit le réseau local, vérifier le chevauchement de préfixes et la politique de routage. Pour HTTPS, ne pas interpréter l’échec d’une connexion par IP comme un verdict applicatif : le certificat et l’hôte virtuel peuvent dépendre du nom.
3. Dans ce scénario, le poste et le réseau d’entreprise utilisent une plage qui se chevauche. Remonter préfixes et résultat de sélection à l’équipe VPN pour choisir une correction pérenne ; **valider** résolution, route et accès au FQDN, puis la reconnexion. Ne pas ajouter une route improvisée sur le poste.

[Sources : Microsoft, résolution DNS VPN et NRPT](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/vpn/vpn-name-resolution) et [dépannage Always On VPN](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-always-on-vpn).

## C10 — Relation d’approbation perdue

**Signal.** Une VM membre AD a été restaurée ; la session locale fonctionne, mais l’ouverture de session domaine renvoie une erreur d’approbation.

1. Vérifier état de jonction, accès aux contrôleurs et à leurs DNS, heure et journal Système/Netlogon. Un échec du canal peut aussi être d’origine réseau. Ne pas utiliser ce script sur un contrôleur de domaine.
2. Depuis une console élevée si nécessaire, lancer [Test-CanalAD](../scripts/identite/Test-CanalAD.ps1). `NonTeste` n’est pas une preuve de rupture. Si le test échoue alors que les préconditions réseau sont confirmées, l’équipe AD vérifie l’objet et la cohérence du compte machine.
3. Dans ce scénario, la restauration a replacé un état machine plus ancien que l’état conservé par le domaine. Si confirmé, faire réparer le canal selon la procédure AD depuis le compte de secours, plutôt que sortir puis rejoindre à l’aveugle. **Valider** le canal, une connexion domaine réelle et une ressource métier après la réparation autorisée.

[Sources : Microsoft, relation d’approbation](https://learn.microsoft.com/en-us/troubleshoot/windows-server/windows-security/broken-trust-relationship-domain-joined-device-its-domain-secure-channel-issues) et [limites du cmdlet](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/test-computersecurechannel?view=powershell-5.1).

## C11 — Ajout d’imprimante exige un administrateur

**Signal.** Un utilisateur standard ne peut plus ajouter la file, mais les postes qui possèdent déjà le pilote peuvent imprimer.

1. Reproduire avec un poste pilote sans pilote préinstallé. Relever la file, le package/version côté serveur, l’heure et le code dans PrintService/Admin ([chronologie](../scripts/poste/Get-ChronologieSupport.ps1), scénario `Impression`). Réseau fonctionnel et pilote déjà présent ne prouvent pas que son **installation** est permise.
2. Faire vérifier le pilote signé, la cohérence client/serveur et la politique Point and Print. Si l’installation exige des droits, préinstaller le package approuvé par le canal de gestion ou effectuer l’installation administrée selon la politique. Ne pas ajouter de droits permanents à l’utilisateur ni désactiver les garde-fous.
3. **Valider** l’ajout et la page de test depuis une session standard du pilote, puis déployer progressivement.

[Sources : Microsoft, dépannage de l’impression](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printer-guidance) et [KB5005652, installation des pilotes Point and Print](https://support.microsoft.com/fr-fr/servicing/os/windows/2021/08/kb5005652-manage-new-point-and-print-default-driver-installation-behavior-cve-2021-34481).
