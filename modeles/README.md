# Modèles de terrain

- [Ticket et compte rendu](ticket.md) : préserver l’observation avant/après, le périmètre et la prochaine action.
- [Fiche de site](fiche-site.md) : données à demander avant de configurer un script ou intervenir.
- [Plan de brassage fictif](brassage-exemple.csv) : une ligne par liaison terminale 1:1. Séparateur `;`, UTF-8, prise unique sur le périmètre. Employer des identifiants qualifiés si plusieurs sites et une convention unique pour les numéros de ports. Pas de modélisation des trunks, agrégats ou chaînes de panneaux.

Ne pas téléverser une copie remplie avec les informations d’un site. Le [contrôle du plan](../scripts/reseau/Test-PlanBrassage.ps1) détecte des incohérences du CSV, jamais un écart de câblage physique.
