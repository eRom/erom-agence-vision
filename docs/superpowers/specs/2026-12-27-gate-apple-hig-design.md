# Profil `apple-hig` dans gate-vision

Approuvé par Romain le 27/12/2026 à 11:24 (« oui »). Petit chantier, exécuté dans la session, plan compris ici.

## Pourquoi

Romain, 27/12/2026 : « on doit absolument rajouter apple-hig pour la gate-vision. Quand on dev une app native Apple, le juge note pas bien les maquettes alors qu'elles respectent les guidelines Apple. »

Incident du même jour, 11:10, `erom-agence-mcp-drive` : FAIL 6/10 avec `ds=application` sur la vue d'ensemble d'une app Mac en SwiftUI, validée par Romain à 11:13. Les quatre refus (C4 à C7) venaient du style eRom : mode clair, blocs arrondis, icônes à la couleur d'accent, textes en français. Les six critères communs passaient.

## Ce qui change

1. `references/grille-apple-hig.md` : C4 à C7 et notes de profil, tirés des fiches de la skill `apple-hig` (identifiants de règle cités), pour Mac, iPhone et iPad.
2. `scripts/detect-ds.sh` : un projet qui déclare `apple-hig`, ou un projet Swift sans style eRom déclaré, donne `apple-hig`. La forme `ds=<profil>` écrite dans `CLAUDE.md` ou `_memory_/` compte comme une déclaration.
3. `scripts/build-grid.sh` : assemble la grille et refuse d'en rendre une qui n'a pas ses dix critères.
4. `SKILL.md` : profil, détection, assemblage par script, bloc d'échec « grille ».
5. Routeur `erom-design` (hors dépôt, `~/.claude`) : une ligne, posée au moment de la publication. Avant, la version installée du gate prendrait `ds=apple-hig` pour un chemin d'image.

La déclaration `ds=<profil>` remplace la ligne prévue dans Vigie : son `_memory_/patterns.md` porte déjà `ds=application`.

## Hors périmètre

watchOS, tvOS, visionOS. Ce qu'une image ne montre pas : barre de menus, raccourcis, redimensionnement, Dynamic Type, VoiceOver. Un PASS dit que l'écran a l'air juste, pas que l'app suit toutes les guidelines.

## Approches

- **Retenu : un quatrième profil**, avec une grille autonome livrée dans le plugin.
- Battu : assouplir la grille application. Les apps en style eRom, comme Vigie, perdraient leur juge.
- Battu : envoyer les fiches `apple-hig` brutes au juge. La plupart des règles sont invisibles sur une image, et la skill n'est pas livrée avec le plugin.

## Garde-fou sur la grille

Le 09/12/2026, un écran de Vigie a eu PASS 9/10 alors que le juge notait « les critères C4 à C7 sont absents de grille.md ». Cause reproduite le 27/12 : `sed '/marqueur/r fichier'` ignore en silence un fichier introuvable. Un chemin arrivé entre guillemets simples suffit : 6 critères sur 10, code de sortie 0.

```bash
cd plugin/skills/gate-vision/references
sed -e "/<!-- CRITERES-DS -->/r '$PWD/grille-application.md'" grille-commune.md | grep -c '^## C'   # 6
```

## Critères d'acceptation

- **AC-1** Quand on juge en `apple-hig` les quatre captures refusées le 27/12 à 11:10, alors le verdict est PASS et aucun échec ne vise le mode clair, les blocs arrondis, les icônes à la couleur d'accent ou le français. Vérifié par : run `claude -p` du gate, plugin de la branche.
- **AC-2** Quand on juge l'app Réglages d'iOS, alors le verdict est PASS. Vérifié par : capture du simulateur iPhone, même run.
- **AC-3** Quand on juge un écran Mac qui viole les règles Apple, alors le verdict est FAIL et des critères C4 à C7 sont cités. Vérifié par : variante fautive de la maquette, même run.
- **AC-4** Quand un projet Swift ne déclare rien, alors la détection rend `apple-hig` ; `erom-tool-time-tracking` et `agence-vigie` rendent `application`. Vérifié par : `detect-ds.sh` lancé dans chaque dossier.
- **AC-5** Quand la grille est incomplète, alors la skill affiche un bloc d'échec et aucun verdict. Vérifié par : run du gate avec une grille amputée.
- **AC-6** Quand on juge en `application` la capture de référence `screen-01.png`, alors le verdict reste PASS. Vérifié par : même run, non-régression.

## Résultats, 27/12/2026

Runs `claude -p` avec le plugin de la branche, juge Gemini 4 Hydrogen (High).

| Critère | Résultat | Preuve |
|---|---|---|
| AC-1 | tenu | les quatre captures de 11:10 : PASS 10/10 en `apple-hig` (FAIL 6/10 en `application` le matin) |
| AC-2 | tenu | Réglages, iPhone 17 sous iOS 26.5, clair et sombre : PASS 10/10. iPad non joué |
| AC-3 | tenu | fenêtre hors règles : FAIL 1/10, C4, C5, C6 et C7 cités avec preuve |
| AC-4 | tenu | `erom-tool-time-tracking` et `agence-vigie` : `application` ; `erom-tool-perfusion`, `dock-your-own`, `erom-tool-mac-windows-manager` : `apple-hig` |
| AC-5 | tenu | C5 retiré de la grille : bloc « ÉCHOUÉ (grille) », aucun agent lancé |
| AC-6 | tenu | `screen-01.png` en `application` : PASS 10/10 |

Deux essais en plus :

- **Défaut discret.** La maquette validée, avec l'état des machines donné par une pastille de couleur seule : PASS 9/10, C4 cité. Un seul défaut ne fait donc pas échouer : c'est le barème commun (8 sur 10), inchangé.
- **Projet mixte.** Depuis `erom-agence-mcp-drive`, sans `ds=`, en disant « maquette SwiftUI » : le profil `apple-hig` est retenu.

Ajout né du défaut discret : le tableau des échecs s'affiche aussi sur un PASS. Avant, un 9/10 ne disait pas quel point était perdu.
