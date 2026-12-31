# Profil `windows-hig` dans gate-vision

Demandé par Romain le 31/12/2026 : « Il faut rajouter le gate pour les app windows "/windows-hig" ». Jumeau du profil `apple-hig` (`2026-12-27-gate-apple-hig-design.md`), exécuté dans la session. Statut : implémenté, publié en 0.5.0 le 31/12/2026.

## Pourquoi

Une app Windows bien faite était refusée. Témoin du 31/12/2026 : une maquette conforme aux règles de Microsoft a FAIL 6/10 en `application` (C4 à C7 : bleu de Windows, mode clair, cards, textes en français) et PASS 10/10 en `windows-hig`.

## Ce qui change

1. `references/grille-windows-hig.md` : C4 à C7 et notes de profil, tirés des fiches de la skill `windows-hig`, codes de règle cités.
2. `scripts/detect-ds.sh` : un projet qui déclare `windows-hig`, ou un projet WinUI, WPF ou Windows Forms sans style eRom déclaré, donne `windows-hig`.
3. `SKILL.md`, les deux README et le manifeste : le nouveau profil. Pour une app livrée sur Mac et sur Windows, la skill retient la plateforme de la capture quand elle la connaît.
4. À faire à la publication : une ligne dans le routeur `erom-design` (hors dépôt), jamais avant, sinon la version installée prend `ds=windows-hig` pour une image.

## Approches

- **Retenu : un cinquième profil**, grille autonome livrée dans le plugin.
- Battu : une grille commune « app native » pour Apple et Microsoft. Les règles se contredisent : boutons de fenêtre à gauche ou à droite, police, cards, casse des titres.
- Battu : envoyer les fiches `windows-hig` brutes au juge. La plupart des règles sont invisibles sur une image, et la skill n'est pas livrée avec le plugin.

## Hors périmètre

Xbox, HoloLens, widgets et notifications. Une app Tauri ou Electron reste en `application`, sauf `ds=windows-hig`. Ce qu'une image ne montre pas : clavier, Narrateur, thèmes à contraste élevé, redimensionnement, agrandissement du texte.

## Critères d'acceptation et résultats, 31/12/2026

Runs `claude -p` avec le plugin du dépôt, juge Gemini 4 Hydrogen (High).

| Critère | Résultat | Preuve |
|---|---|---|
| AC-1 Quand on juge une app Windows 11 native, alors PASS | tenu en clair ; sombre et focus sur maquette seulement | Paramètres et Calculatrice, vraies captures de la VM `win-test` : PASS 10/10 chacune. Maquette claire, sombre et focus clavier : PASS 10/10 |
| AC-2 Quand un écran viole les règles Microsoft, alors FAIL avec C4 à C7 cités | tenu | maquette fautive : FAIL 1/10, C4, C5, C6 et C7 cités avec preuve |
| AC-3 Quand un projet est en WinUI, WPF ou Windows Forms, alors `windows-hig` ; les projets existants ne bougent pas | tenu | squelettes WinUI, WPF et Windows Forms : `windows-hig` ; projet console : `perso` ; Cargo : `application` ; 125 dossiers de `~/dev` comparés avant et après : 0 changement. Gate lancé sans `ds=` dans le squelette WinUI : profil `windows-hig` |
| AC-4 Quand on juge en `application` ou en `apple-hig`, alors le verdict des références reste PASS | tenu | `screen-01.png` : PASS 10/10 ; vue d'ensemble de l'app Mac : PASS 10/10 |

Défaut discret (état donné par une pastille de couleur seule) : PASS 9/10, C4 cité, comme pour `apple-hig`.

## Refaire les captures

- Maquettes : fichiers XAML rendus en PNG par WPF (`RenderTargetBitmap`) à travers `ssh win-vm`, sans session ouverte. Les polices sont celles de Windows, les contrôles sont dessinés à la main.
- Vraies apps : il faut une session ouverte dans la VM. SSH ne voit pas le bureau, une tâche planifiée `/it` oui. Regarder chaque capture avant de l'envoyer : une autre fenêtre peut passer devant.
