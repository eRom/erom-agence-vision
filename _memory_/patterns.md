# Conventions

Dernière mise à jour : 2026-12-27.

## Ajouter un profil au gate

1. Écrire `references/grille-<profil>.md` : titre « ## Profil DS jugé », C4 à C7, notes pour C1, C8, C9 et C10. `build-grid.sh` la trouve par son nom.
2. Ajouter le signal dans `detect-ds.sh` et `ds=<profil>` dans `SKILL.md` et les deux README.
3. Publier, mettre à jour le plugin installé, et seulement ensuite toucher au routeur `erom-design` : une version installée qui ignore `ds=<profil>` ne le reconnaît pas comme sélecteur.

## Recetter le gate

- Jouer la version du dépôt, pas l'installée, depuis un dossier neutre :
  `claude --plugin-dir <dépôt>/plugin --model sonnet --effort medium --allowedTools Read Bash Agent Glob Skill --output-format json -p "/erom-vision:gate-vision ds=<profil> <image>" < /dev/null`
- Quatre preuves : une référence validée par Romain (PASS), un écran fautif (FAIL avec C4 à C7 cités), un défaut discret (bon critère cité), la capture d'un autre profil (non-régression).
- Écran Mac fautif : copier la source SwiftUI d'une maquette et casser les règles voulues. Écran iPhone : `xcrun simctl` sur l'app Réglages, sans donnée personnelle.
- Trois à quatre jugements en parallèle passent, environ deux minutes le lot.
- Le juge est chez Google : jamais de capture avec de vraies données.

## Commits

Conventionnels, en français : `feat(gate-vision): …`, `chore(release): erom-vision X.Y.Z, …`, puis `docs: le contrat dit l'état publié en X.Y.Z` une fois la CI verte.
