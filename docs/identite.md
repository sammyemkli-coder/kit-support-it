# Identité : AD DS, Entra ID et comptes locaux

| Repère | Où vérifier |
|---|---|
| Domaine AD DS local | Jonction du poste, DNS de domaine, contrôleur accessible, identité de session, GPO utilisateur et ordinateur. |
| Entra ID / hybride | `dsregcmd /status` dans la session touchée : `AzureAdJoined`, `DomainJoined`, état d’authentification et PRT selon le contexte. Les stratégies MDM ne sont pas des GPO AD. |
| Poste autonome | Compte local ou compte Microsoft, administrateur de secours et procédure de récupération prévus. `JointAD = False` ne suffit pas pour conclure que le poste est autonome. |

## Jonction, confiance, GPO

- Un échec de jonction : relever l’erreur et l’heure, vérifier les DNS configurés, puis [les SRV du domaine](../scripts/identite/Find-ControleursAD.ps1), l’heure et `C:\Windows\debug\NetSetup.log`. Des SRV valides ne prouvent ni la disponibilité d’un DC ni le droit de joindre. Un nom de machine déjà présent peut faire intervenir les règles de réutilisation du compte ordinateur ; transmettre le code, ne pas supprimer l’objet pour essayer.
- Relation d’approbation en échec : relever l’état réel avec l’équipe AD. Corréler restauration d’image, doublon, DNS, accès DC et erreur du canal sécurisé. Ne pas sortir du domaine à l’aveugle, surtout si le poste n’a plus d’accès administrateur local validé.
- Une seule GPO manque : [cibler la bonne portée](../scripts/identite/Get-ResumeGPO.ps1). Vérifier OU utilisateur/ordinateur, liens, périmètre et filtrage, refus et éventuel loopback. Examiner le journal opérationnel GroupPolicy autour du test ; une GPO visible ne suffit pas à prouver l’accès réel dans l’application.
- Compte verrouillé à répétition : noter les horaires et les appareils associés. Les tâches, services, téléphones et anciennes sessions peuvent conserver une authentification obsolète. Demander à l’équipe identité de corréler avant de répéter le déverrouillage.

## Récupération autorisée

1. Confirmer le propriétaire du poste et le type de compte. Pour AD/Entra, employer la procédure de réinitialisation prévue et les vérifications d’identité de l’organisation.
2. Si un administrateur local est nécessaire, demander le compte de secours existant ou récupérer le secret **Windows LAPS** via le canal approuvé, avec la délégation adéquate. Ne pas l’écrire dans un ticket ou un script. Suivre la politique de rotation après usage.
3. Si un administrateur autorisé peut déjà se connecter, créer un compte local standard via *Paramètres → Comptes → Autres utilisateurs* ou l’outil de gestion prévu. Demander une validation séparée avant toute élévation. Sur un poste géré, vérifier d’abord que la stratégie autorise les comptes locaux.
4. Si BitLocker bloque le démarrage, transmettre l’identifiant de clé via le canal approuvé et utiliser la procédure officielle de récupération. La clé ne réinitialise pas le mot de passe Windows. Sans accès légitime, restaurer ou réinstaller selon la politique après validation de la préservation des données.

Éviter les manipulations de l’écran de connexion et les remplacements de binaires système : ils contournent les contrôles d’accès et compromettent l’intégrité de la machine.

[Jonction et sortie : Windows, Linux, Samba et Scribe](domaines-samba-scribe.md) · [Références Microsoft](sources.md#références-de-dépannage)
