# Architecture : erom-vision

Dernière mise à jour : 2026-12-31.

Plugin Claude Code en Markdown et scripts, sans build. Structure et invariants : `CLAUDE.md`. Ici, seulement les flux.

## gate-vision

1. **Profil** : `ds=<profil>`, sinon `scripts/detect-ds.sh` depuis le cwd. Cinq profils : application, perso, institut, apple-hig, windows-hig. Si le signal est `défaut` ou désigne l'autre plateforme native, l'origine connue de la capture (Mac ou Windows) tranche.
2. **Grille** : `scripts/build-grid.sh <profil> <sortie>` insère `grille-<profil>.md` (C4 à C7 et notes) dans `grille-commune.md` (C1 à C3, C8 à C10, barème), et refuse de rendre une grille sans ses dix critères.
3. **Transport** : l'agent `gemini-vision` appelle `agy` (Gemini 4 Hydrogen) avec `mission.md`, `schema.json`, la grille et les captures copiées dans un dossier non caché. Retour : une ligne JSON.
4. **Sortie** : un bloc fixe parmi quatre (verdict, échec grille, échec transport, agent absent).

PASS = 8 sur 10 au moins, sans échec sur C1, C2 ni C9. Un seul défaut hors de ces trois ne fait donc pas échouer.

## glimpse-vision

`scripts/glimpse.ts` (Bun) envoie une vidéo ou une image à `elorian/glimpse` via OpenRouter, rend un rapport Markdown. Indépendant du gate.
