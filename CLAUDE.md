# Contrat du dépôt

Dépôt de développement du plugin Claude Code `erom-vision` : Juge vision automatique d'un rendu UI contre la grille eRom : verdict PASS/FAIL ancré sur ce qui est vu, avant de montrer le rendu.
Ce fichier dit comment travailler ici. Il décrit un contrat, pas un état atteint :
la section « État actuel » dit ce qui n'y est pas encore conforme.

## Structure

```
plugin/                          seul dossier distribué (source marketplace git-subdir)
  .claude-plugin/plugin.json     manifeste
  skills/<nom>/SKILL.md          une skill par dossier
  skills/<nom>/references/       matière longue, lue seulement quand la skill tourne
  agents/<nom>.md                subagents, découverts automatiquement
docs/                            specs, plans, recherches, revues
_memory_/                        connaissance de session persistée, indexée par le vault RAG
.claude/                         notes et settings locaux, jamais distribués
```

Pas d'étape de build : les skills sont du Markdown pur, écrit à la main
directement dans `plugin/`.

## Invariants

1. **Seul `plugin/` est distribué.** Tout ce qui est hors de ce dossier reste
   local ou sert le développement : notes, matière de travail, mémoire.
2. **Français.** Le plugin sert des projets français. Skills, exemples et
   sorties en français, y compris les descriptions de `SKILL.md`.
3. **Aucune capacité dupliquée.** Avant d'ajouter une skill, vérifier qu'aucun
   autre plugin eRom ne la porte déjà (`~/dev/erom-marketplace/.claude-plugin/marketplace.json`
   liste les plugins publiés et ce qu'ils couvrent). Deux plugins qui font la
   même chose, c'est un plugin de trop.
4. **La règle vient de ce qui a déjà tourné.** Chaque consigne d'une skill doit
   pouvoir se rattacher à un artefact réel : une sortie observée, un test qui
   passe, un incident daté. Le générique ne décrit aucun usage et ne sert de
   source à rien.
5. **Le manifeste ne déclare pas ses agents.** La clé `agents` absente vaut
   découverte automatique de `plugin/agents/`. Une liste explicite fige les
   chemins et fait mentir `claude plugin details`, qui affiche alors « Agents (0) ».

## Vérifier

```bash
claude --plugin-dir plugin plugin details erom-vision
```

Affiche l'inventaire réel des composants chargés et le coût token projeté.
C'est la seule preuve que le manifeste charge ce qu'on croit : un dossier
`skills/` ou `agents/` peuplé mais invisible ici n'est pas chargé.

## Publication

Publié sur `erom-marketplace`, activé en global. La publication ne se fait pas à la
main : la skill `release` du plugin `erom-dev-plugin` la porte de bout en bout, depuis
ce dépôt.

```
/erom-dev-plugin:release
```

Elle lit le nom et la version dans le manifeste, choisit le bump SemVer, commite
et pousse ce dépôt, puis met à jour `~/dev/erom-marketplace` (entrée du plugin,
metadata, README), et vérifie la CI. Toujours dans cet ordre : le plugin d'abord, 
la marketplace ensuite, parce que l'entrée pointe `ref: main` sur ce dépôt.

L'entrée existe désormais, les publications suivantes sont de simples bumps et
la skill ne demande plus rien. Source `git-subdir` sur ce dépôt, `path: "plugin"`,
`ref: "main"`, `strict: true`, comme les neuf autres plugins.

## État actuel - 2026-12-31

v0.7.0 publiée, activée en global. Deux skills : le gate design et la lecture vidéo. Le juge du gate tourne sur Gemini 4 Hydrogen (`agy --model gemini-4-hydrogen --effort high`) depuis le 13/11/2026.

| Élément | État |
|---|---|
| `plugin/skills/gate-vision/` | `SKILL.md` + `references/` (mission, schéma, grille commune, une grille par profil) + `scripts/detect-ds.sh` et `scripts/build-grid.sh` |
| Profils du gate | application, perso, institut, apple-hig, windows-hig, gnome-hig, android-hig ; détection alignée sur le routeur erom-design, forçable par `ds=` |
| Profil application | recetté le 23/10/2026 : `ds=application` sur `screen-01.png` du DS rend PASS 10/10 deux fois sur deux, fixture Next sans `ds=` routée en application |
| Profil apple-hig | recetté le 27/12/2026 : maquette Mac SwiftUI et Réglages iOS en PASS 10/10, fenêtre hors règles en FAIL 1/10, critères et preuves dans `docs/superpowers/specs/2026-12-27-gate-apple-hig-design.md` |
| Profil windows-hig | recetté le 31/12/2026 : Paramètres et Calculatrice de Windows 11 en PASS 10/10, fenêtre hors règles en FAIL 1/10 ; sombre et focus joués sur maquette seulement, preuves dans `docs/superpowers/specs/2026-12-31-gate-windows-hig-design.md` |
| Profil gnome-hig | recetté le 31/12/2026 : cinq captures de vraies apps GNOME 46 (Calculatrice claire et sombre, Polices, Sauvegardes, File Roller) en PASS 10/10, fenêtre hors règles en FAIL 0/10 ; focus joué sur maquette seulement, preuves dans `docs/superpowers/specs/2026-12-31-gate-gnome-hig-design.md` |
| Profil android-hig | recette provisoire du 31/12/2026, sur maquettes seulement : claire avec focus et sombre en PASS 10/10, écran hors règles en FAIL 1/10 ; aucune vraie app Android jugée, tablettes et pliants non joués, preuves dans `docs/superpowers/specs/2026-12-31-gate-android-hig-design.md` |
| `plugin/agents/gemini-vision.md` | transport agy, Gemini 4 Hydrogen effort high, recetté le 13/11/2026 (PASS 10/10 sur `screen-01.png`) |
| `plugin/skills/glimpse-vision/` | `SKILL.md` + `scripts/glimpse.ts` (Bun, sans dépendance), recetté le 17/10/2026 sur mp4, webm, png et un run `claude -p` |
| Critères d'acceptation AC-1 à AC-7 (gate) | tous verts, 05/09/2026 |
| Publication marketplace | v0.7.0, CI verte sur `8828af1` |
| Activation | `"erom-vision@erom-marketplace": true` dans `~/.claude/settings.json` |
| `~/.claude/skills/erom-taste-gate/` | corbeillée, le plugin la remplace partout |

Le gate n'a plus de dépendance locale : il tourne depuis n'importe quel répertoire,
y compris ceux qui n'activent pas `erom-devil`. Vérifié par un run réel depuis
`~/dev/macronisme-le-bilan`.

Prérequis du gate : Antigravity CLI (`agy`), installé et authentifié. Sans lui, le gate
rend un bloc d'échec explicite, jamais un PASS silencieux.

Prérequis de glimpse : `bun` et `OPENROUTER_API_KEY` ; `ffmpeg` seulement au-delà de
20 Mo, le script réencode lui-même. Le modèle `elorian/glimpse` est sorti sur OpenRouter le
16/10/2026 : son contrat (`video_url` en data URL base64) n'a été vérifié que par nos runs.

Les gotchas de ce dépôt sont dans `_memory_/gotchas.md`, chacun avec sa commande de
re-vérification.
