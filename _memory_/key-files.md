# Fichiers clés

Dernière mise à jour : 2026-12-31.

## Dans le dépôt

- `plugin/skills/gate-vision/SKILL.md` : le déroulé du gate et ses quatre blocs de sortie.
- `plugin/skills/gate-vision/references/grille-*.md` : une grille commune, une annexe par profil.
- `plugin/skills/gate-vision/scripts/` : `detect-ds.sh` (profil du projet), `build-grid.sh` (assemblage contrôlé).
- `plugin/agents/gemini-vision.md` : contrat d'appel d'`agy`.
- `docs/superpowers/specs/2026-12-27-gate-apple-hig-design.md` : profil apple-hig, critères d'acceptation et résultats.
- `docs/superpowers/specs/2026-12-31-gate-windows-hig-design.md` : profil windows-hig, même contenu.

## Hors du dépôt, liés au gate

- `~/.claude/skills/erom-design/SKILL.md` : le routeur des profils. `detect-ds.sh` suit son ordre, les deux changent ensemble.
- Skill `apple-hig`, dossier `rules/` : source des règles citées dans `grille-apple-hig.md` (codes SIDE-6, DARK-2…).
- Skill `windows-hig`, dossier `rules/` : source des règles citées dans `grille-windows-hig.md` (codes NAV-11, GEO-1…). Certains codes existent dans les deux skills avec un autre sens (TYPE-1, COLOR-5).
- `~/dev/erom-design-system-application/design-system/assets/reference/screen-01.png` : capture de non-régression du profil application.
- `~/dev/erom-agence-mcp-drive/.claude/notes/maquettes-morceau-2/` : maquettes Mac SwiftUI (données fausses) et leur source, références du profil apple-hig.
