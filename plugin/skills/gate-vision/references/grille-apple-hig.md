## Profil DS jugé : Apple HIG (app native Mac, iPhone ou iPad : composants système, clair et sombre, couleur d'accent de la personne, SF Pro)

Reconnais d'abord la plateforme : feux tricolores de fenêtre = Mac ; barre d'état avec heure et batterie = iPhone ou iPad. Une mention (Mac) ou (iPhone, iPad) ne vaut que pour elle. Les codes entre parenthèses (SIDE-6…) renvoient aux règles d'Apple. Cette grille remplace tout autre goût : ce que le système dessine par défaut est conforme.

## C4 — Couleur système, un sens par couleur

**Binaire :** une couleur d'accent, QUELLE QU'ELLE SOIT (bleu, orange, violet, graphite… : sur Mac c'est la personne qui la choisit, COLOR-15), marque ce qui se touche ou se sélectionne, y compris les icônes de la barre latérale (SIDE-6) ; vert, orange, jaune et rouge disent un état, toujours accompagnés d'un mot ou d'une forme distincte (COLOR-5) ; un ou deux boutons pleins au plus par vue (BTN-3), jamais un bouton destructif en action principale (BTN-9).
**Test image :** chaque teinte vive se rattache à l'accent, à un état ou au contenu = OUI. État donné par une couleur seule, sans mot ni symbole ; trois boutons pleins ou plus dans la même vue ; plusieurs boutons colorés dans la barre d'outils (COLOR-10, TOOL-16) ; texte non cliquable à la couleur des liens (COLOR-1) ; teintes décoratives sans rôle = NON. (Photos, icônes d'apps, couleurs choisies par la personne et pastilles d'icônes d'une liste de réglages sont du contenu : ne pas les compter.)

## C5 — Clair ou sombre, fonds système, verre à sa place

**Binaire :** le clair et le sombre sont AUSSI conformes l'un que l'autre (DARK-2) ; les fonds sont ceux du système, neutres, avec au plus une légère translucidité ou teinte venue du bureau ; Liquid Glass et flou restent sur ce qui flotte au-dessus du contenu : barres, boutons de barre, barre latérale, menus, feuilles (GLASS-1).
**Test image :** fond neutre clair ou sombre, surfaces cohérentes dans toute la fenêtre = OUI. Dégradé, texture ou image décorative derrière le contenu ; verre ou flou sur des rangées ou des blocs de contenu ; barre d'outils peinte d'une couleur (TOOL-6) ; panneau clair perdu dans une fenêtre sombre ou l'inverse = NON. (Une photo ou un média qui s'étend sous les barres est conforme, LAYOUT-6.)

## C6 — Structure et composants de la plateforme

**Binaire :** la structure est celle du système : (Mac) fenêtre à feux tricolores, barre d'outils, barre latérale, liste ou tableau, inspecteur à droite ; (iPhone, iPad) titre ou grand titre en haut, listes, barre d'onglets, feuilles. Le contenu se groupe par l'espace, des séparateurs ou des blocs arrondis (LAYOUT-3) : les listes groupées à coins arrondis sont un composant standard, PAS des cards à refuser. Les contrôles ont l'allure du système.
**Test image :** la structure se reconnaît d'un coup d'œil et les contrôles semblent natifs = OUI. Navigation de site web (bandeau de liens, menu hamburger, pied de page), contrôles redessinés à la main, cadre de fenêtre imité (WIN-4), blocs emboîtés dans des blocs (BOX-2), ombre large sous un bloc posé dans la page, plus de deux niveaux dans la barre latérale (SIDE-2) = NON.

## C7 — SF Pro, échelle du système et textes clairs

**Binaire :** police système SF Pro partout dans l'interface (SF Mono et New York, polices d'Apple, sont permises) ; corps autour de 13 pt sur Mac et 17 pt sur iPhone et iPad, rien sous 10 pt (Mac) ou 11 pt (iPhone, iPad) (TYPE-1) ; hiérarchie par la graisse, la taille et la couleur (TYPE-3), sans graisse Thin ou Light (TYPE-2) ; textes courts, boutons qui disent l'action avec un verbe (WRITE-4), une seule casse par type d'élément (WRITE-5).
**Test image :** police homogène à l'allure système, textes brefs et concrets = OUI. Police de marque ou serif dans les contrôles, texte minuscule, graisse trop fine, slogan ou ton publicitaire, bouton « Cliquez ici », casse qui change d'un bouton à l'autre = NON. **La langue ne compte JAMAIS :** une interface en français est conforme, et le Title Case n'est attendu qu'en anglais. Un chemin ou un nom technique en SF Pro est conforme, la chasse fixe n'est pas exigée.

## Notes du profil (pour C1, C2, C8, C9 et C10)

- Lecture C1 : une app native n'a ni hero ni gros CTA. Le point d'entrée est le titre de la vue, son résumé d'état, la rangée sélectionnée ou le premier groupe d'une liste. Une même capture qui montre la fenêtre en clair ET en sombre présente deux apparences d'un écran, pas deux zones en concurrence.
- Lecture C2 : le gris secondaire du système sur un sous-titre ou une valeur, et un contrôle désactivé grisé, sont conformes. Le seuil de ~4.5:1 vise le texte qui porte l'essentiel (~3:1 dès 18 pt ou en gras, A11Y-3).
- Lecture C8 : sont des boutons à part entière un symbole seul dans une barre d'outils (TOOL-14), un texte à la couleur d'accent sans fond, un chevron en bout de rangée, un interrupteur, un menu à double chevron. La rangée active porte un fond gris (liste sans focus) ou un fond d'accent à texte blanc (liste avec focus) (FOCUS-5). Le focus d'un champ est l'anneau système à la couleur d'accent (FOCUS-4) : sur une capture focus, anneau absent ou redessiné = C8 NON.
- Exceptions C9 : Liquid Glass sur les barres et les contrôles n'est PAS du glassmorphism gratuit ; une liste groupée n'est pas une « card passe-partout » ; un grand symbole centré dans un état vide ou une étape d'accueil est un composant d'Apple. Un emoji dans un libellé d'interface reste un NON.
- Détails-signature typiques (C10) : SF Symbols accordés à la graisse du texte (SYMBOL-6), état qui associe symbole et mot, séparateurs alignés sur le texte et non sur l'icône, coins concentriques, points de suspension sur un bouton qui ouvre autre chose (BTN-10), état vide qui dit quoi faire (WRITE-9), clair et sombre aussi soignés l'un que l'autre.
- À écrire dans `remarque_libre`, en une phrase : la barre de menus, les raccourcis, le redimensionnement, Dynamic Type et VoiceOver ne se jugent pas sur une image.
