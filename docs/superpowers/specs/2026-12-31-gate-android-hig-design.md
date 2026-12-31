# Profil `android-hig` dans gate-vision

Demandé par Romain le 31/12/2026 : « Il faut rajouter le gate pour les app Android "/android-hig" (et monter la version en 0.7.0) ». Quatrième profil natif, après `apple-hig`, `windows-hig` et `gnome-hig` (`2026-12-31-gate-gnome-hig-design.md`), sur le même modèle. Statut : implémenté, publié en 0.7.0 le 31/12/2026 avec l'accord de Romain, recette sur vraie app à jouer.

## Pourquoi

Une app Android bien faite était refusée. Témoin du 31/12/2026 : une maquette Material 3 conforme a FAIL 6/10 en `application` (C4 à C7 : teinte source verte, mode clair, blocs arrondis, textes en français) et PASS 10/10 en `android-hig`.

## Ce qui change

1. `references/grille-android-hig.md` : C4 à C7 et notes de profil, tirés des fiches de la skill `android-hig`, codes de règle cités.
2. `scripts/detect-ds.sh` : `android-hig` pour un projet qui le déclare, et pour un projet Gradle qui applique `com.android.application` (Kotlin, Groovy ou catalogue de versions).
3. `SKILL.md`, les deux README et le manifeste (0.7.0) : le nouveau profil.
4. À faire après la publication : une ligne dans le routeur `erom-design` (hors dépôt), jamais avant, sinon la version installée prend `ds=android-hig` pour une image.

## Approches

- **Retenu : un septième profil**, grille autonome livrée dans le plugin, comme les trois autres natifs.
- Battu : une grille commune à toutes les apps natives. Les règles se contredisent : le chevron en bout de rangée est la norme sur iPhone et un défaut sur Android, les points de suspension sur un bouton sont conseillés chez Apple et GNOME et déconseillés chez Google.
- Battu : envoyer les fiches brutes au juge. La plupart des règles sont invisibles sur une image, et la skill n'est pas livrée avec le plugin.

## Choix à connaître

- React Native, Expo, Capacitor et Flutter gardent leur profil d'avant, bien qu'ils contiennent un dossier `android/` : leur design est souvent celui de l'app, pas celui de Google. `ds=android-hig` les force.
- Un projet qui a aussi une app Swift (Kotlin Multiplatform) sort en `apple-hig`. Pour des captures Android, la skill retient `android-hig` quand elle sait d'où elles viennent ; sinon, passer `ds=`.
- Google vise un seul bouton plein par écran (BTN-1, « aim for »). La grille ne fait échouer qu'à partir de trois.
- Le violet uni est la palette de base de Material : noté en remarque, pas compté comme un marqueur d'IA. Un dégradé violet reste un NON.
- Le tiroir de navigation n'est plus recommandé par Google, mais il reste permis : noté, pas refusé.

## Hors périmètre

Montre (Wear OS), télévision et voiture : leurs règles sont différentes. Widgets et notifications. Ce qu'une image ne montre pas : geste de retour, TalkBack, texte agrandi, taille des cibles tactiles, autres tailles de fenêtre.

## Critères d'acceptation et résultats, 31/12/2026

Runs `claude -p` avec le plugin du dépôt, juge Gemini 4 Hydrogen (High).

| Critère | Résultat | Preuve |
|---|---|---|
| AC-1 Quand on juge une app Android native, alors PASS | **provisoire : maquettes seulement, aucune vraie app jugée** | maquette claire avec focus clavier, puis sombre : PASS 10/10 chacune |
| AC-2 Quand un écran viole les règles de Google, alors FAIL avec C4 à C7 cités | tenu, sur maquette | maquette fautive : FAIL 1/10, C4, C5, C6 et C7 cités avec preuve |
| AC-3 Quand un projet est une app Gradle Android, alors `android-hig` ; les projets existants ne bougent pas | tenu | squelettes Kotlin, Groovy, catalogue et déclaré : `android-hig` ; React Native, Capacitor, Flutter et JVM : `perso` ; Tauri : `application` ; 124 dossiers de `~/dev` comparés avant et après : 0 changement. Gate lancé sans `ds=` dans le squelette Kotlin : profil `android-hig` |
| AC-4 Quand on juge avec un ancien profil, alors rien ne change | tenu | les six grilles assemblées sont identiques octet par octet avant et après |

Défaut discret (état donné par une pastille de couleur seule) : PASS 9/10, C4 cité, comme pour les trois autres profils natifs.

Limites : les maquettes sont dessinées en HTML avec Roboto, pas avec Jetpack Compose. Les tablettes et pliants (rail, deux panneaux) n'ont été joués ni en vrai ni en maquette. Ce Mac n'a ni SDK Android, ni émulateur, ni `adb`.

## Jouer AC-1 en vrai

Un émulateur Android ou un téléphone branché, avec `adb exec-out screencap -p > ecran.png`. Prendre Réglages, Horloge et Calculatrice, en clair et en sombre (`adb shell cmd uimode night yes`), sans donnée personnelle, et regarder chaque capture avant de l'envoyer au juge.
