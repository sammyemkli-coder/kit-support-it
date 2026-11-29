# Méthode d’intervention

1. **Délimiter.** Qui, où, depuis quand, depuis quel poste et quel accès ? Une personne, une salle, un site ou plusieurs ? Relever erreur exacte, heure et dernier changement connu. Confirmer la priorité avec le service touché, pas avec le nombre de messages reçus.
2. **Comparer.** Identifier un témoin pertinent : même utilisateur sur un poste connu, même poste sur une prise connue ou autre utilisateur habilité vers la même cible. Ne changer qu’une variable. Ne jamais demander le mot de passe d’un utilisateur.
3. **Mesurer dans la session touchée.** Pour un partage : DNS → TCP → authentification → accès. Pour un réseau filaire : lien → interface → adressage → route → service. Un port ouvert n’est pas une preuve que l’application fonctionne.
4. **Changer seulement avec mandat.** Noter état initial, impact, fenêtre, accord et critères d’arrêt. Préférer un test ciblé à une relance de service ou à un changement global. Vérifier si la manipulation peut couper la téléassistance.
5. **Valider avec l’utilisateur.** Rejouer le geste qui échouait, dans le même contexte ; tester un témoin et documenter le résultat. Si la panne ne se reproduit plus mais que la cause est inconnue, le dire.

### Quand passer la main

| Équipe | À transmettre |
|---|---|
| Réseau | Interface, prise, port si confirmé, IP/préfixe, route, VLAN attendu/observé, heure et portée de la panne. |
| Identité | Type de compte et de jonction, code d’erreur, résultat DNS/DC, heure, portée GPO, changement récent. |
| Fichiers / impression | Cible exacte et qui est touché, compte/session de test, test réseau, accès fonctionnel, nom de file et test page si applicable. |
| Sécurité | Heure, actifs concernés, symptôme et actions réalisées ; passer par le canal prévu, ne pas publier le rapport. |

Les journaux, noms de domaine, MAC, noms de files et chemins UNC ne sont pas des exemples publics. Utiliser la [fiche ticket](../modeles/ticket.md) et anonymiser avant de contribuer.
