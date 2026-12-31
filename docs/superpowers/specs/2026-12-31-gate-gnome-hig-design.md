# Profil `gnome-hig` dans gate-vision

Demandé par Romain le 31/12/2026 : « Il faut rajouter le gate pour les app Linux (Gnome) "/gnome-hig" (et monter la version en 0.6.0) ». Troisième profil natif, après `apple-hig` (`2026-12-27-gate-apple-hig-design.md`) et `windows-hig` (`2026-12-31-gate-windows-hig-design.md`), exécuté dans la session. Statut : implémenté, publié en 0.6.0 le 31/12/2026.

## Pourquoi

Une app GNOME bien faite était refusée. Témoin du 31/12/2026 : une maquette libadwaita conforme a FAIL 6/10 en `application` (C5, C6, C7 et C10 : mode clair, listes encadrées, textes en français, pas de feux tricolores) et PASS 10/10 en `gnome-hig`.

## Ce qui change

1. `references/grille-gnome-hig.md` : C4 à C7 et notes de profil, tirés des fiches de la skill `gnome-hig`, codes de règle cités.
2. `scripts/detect-ds.sh` : `gnome-hig` pour un projet qui le déclare, pour une app Rust en GTK 4 ou libadwaita, et pour un projet GTK 4, libadwaita ou Flatpak GNOME (Meson, Python, JavaScript, Blueprint).
3. `SKILL.md`, les deux README et le manifeste (0.6.0) : le nouveau profil. Pour une app livrée sur plusieurs systèmes, la skill retient la plateforme de la capture quand elle la connaît.
4. À faire après la publication : une ligne dans le routeur `erom-design` (hors dépôt), jamais avant, sinon la version installée prend `ds=gnome-hig` pour une image.

## Approches

- **Retenu : un sixième profil**, grille autonome livrée dans le plugin.
- Battu : une grille commune à toutes les apps natives. Les règles se contredisent : la pilule et le Title Case anglais sont la norme sous GNOME et des défauts sous Windows, GNOME n'a pas de barre de menus.
- Battu : envoyer les fiches `gnome-hig` brutes au juge. La plupart des règles sont invisibles sur une image, et la skill n'est pas livrée avec le plugin.

## Choix à connaître

- Rust : la règle GTK 4 passe avant « Cargo = application », sinon une app gtk-rs ne serait jamais reconnue. Une app Tauri reste en `application`.
- « Human Interface Guidelines » écrit seul désigne toujours Apple ; « GNOME Human Interface Guidelines » désigne GNOME.
- La police n'est pas dans les fiches GNOME. La grille accepte Adwaita Sans (police de GNOME depuis la version 48), Cantarell, et la sans-serif choisie par la distribution.

## Hors périmètre

KDE et Qt, GTK 3, les autres apps Linux sans GTK 4 (sauf `ds=gnome-hig`). Ce qu'une image ne montre pas : clavier, lecteur d'écran, contraste élevé, grand texte, fenêtre étroite.

## Critères d'acceptation et résultats, 31/12/2026

Runs `claude -p` avec le plugin du dépôt, juge Gemini 4 Hydrogen (High).

| Critère | Résultat | Preuve |
|---|---|---|
| AC-1 Quand on juge une app GNOME native, alors PASS | tenu en clair et en sombre ; focus sur maquette seulement | vraies apps du Dell : Calculatrice claire et sombre, Polices, Sauvegardes (Déjà Dup), File Roller, PASS 10/10 chacune. Maquette libadwaita claire avec focus clavier, puis sombre : PASS 10/10 |
| AC-2 Quand un écran viole les règles de GNOME, alors FAIL avec C4 à C7 cités | tenu | maquette fautive : FAIL 0/10, C4, C5, C6 et C7 cités avec preuve |
| AC-3 Quand un projet est en GTK 4 ou libadwaita, alors `gnome-hig` ; les projets existants ne bougent pas | tenu | squelettes Rust, Meson, Python, JavaScript, Blueprint et Flatpak : `gnome-hig` ; Tauri et Rust simple : `application` ; Python GTK 3 : `perso` ; 124 dossiers de `~/dev` comparés avant et après : 0 changement. Gate lancé sans `ds=` dans le squelette Meson : profil `gnome-hig` |
| AC-4 Quand on juge avec un ancien profil, alors rien ne change | tenu | les cinq grilles assemblées sont identiques octet par octet avant et après ; `screen-01.png` en `application` : PASS 10/10 |

Défaut discret (état donné par une pastille de couleur seule) : PASS 9/10, C4 cité, comme pour `apple-hig` et `windows-hig`.

Limites : les apps du Dell datent de GNOME 46 et tournent sous Xfce avec la police Roboto. Aucune app de GNOME 48 ou plus, avec Adwaita Sans, n'a été jugée ; la maquette utilise Inter, dont Adwaita Sans dérive.

## Refaire les captures

- Le Dell (`ssh dell`) a déjà GTK 4.14, libadwaita 1.5 et PyGObject : rien à installer. Une session graphique ouverte suffit, avec `DISPLAY=:0` et `XAUTHORITY=$HOME/.Xauthority`.
- Maquettes : un script Python dessine une vraie fenêtre libadwaita, puis l'enregistre en PNG à l'échelle 2 avec `Gtk.WidgetPaintable` et `Gsk.CairoRenderer`. L'écran n'est jamais copié.
- Vraies apps : `import -window <id>` prend la fenêtre seule, à recadrer (61 px à gauche, 55 px en haut) pour ôter l'ombre noire. Version sombre : `ADW_DEBUG_COLOR_SCHEME=prefer-dark`. Regarder chaque capture avant de l'envoyer.
