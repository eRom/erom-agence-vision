---
name: gate-vision
description: "Juge vision automatique d'un rendu UI contre la grille du profil actif : DS eRom (application dark natif macOS, perso dark-first, institut papier/encre), guidelines Apple (apple-hig, app native Mac, iPhone ou iPad en Swift), Microsoft (windows-hig, app native Windows en WinUI ou WPF), GNOME (gnome-hig, app Linux en GTK 4 ou libadwaita) ou Google (android-hig, app native Android en Jetpack Compose ou Views) ; détection auto par projet, forçable par ds=application|perso|institut|apple-hig|windows-hig|gnome-hig|android-hig. 10 critères binaires, verdict PASS/FAIL ancré sur ce qui est vu. Accepte plusieurs captures étiquetées par état — repos, survol, focus, après clic — et le verdict dit quels états il couvre. À invoquer AVANT de montrer tout rendu UI à Romain. Le juge ne modifie rien. Triggers : /erom-vision:gate-vision [ds=application|perso|institut|apple-hig|windows-hig|gnome-hig|android-hig] <image|url> [<image2> …], 'taste gate', 'juge ce screenshot', 'gate design', 'passe le rendu au juge'."
user-invocable: true
allowed-tools: Read, Bash, Agent, Glob
---

# /erom-vision:gate-vision — juge design avant l'œil de Romain

**Usage (5 lignes) :** avant de montrer toute UI à Romain, capturer le rendu →
`/erom-vision:gate-vision [ds=application|perso|institut|apple-hig|windows-hig|gnome-hig|android-hig] <image-ou-url> [<image2> …]`.
Un juge vision externe (agy / Gemini, transport `erom-vision:gemini-vision`) évalue les captures
contre la grille du profil actif (10 critères binaires, C1/C2/C9 éliminatoires) et rend PASS ou
FAIL avec preuves observées et suggestions courtes. FAIL = corriger puis re-juger ;
PASS = montrer à Romain.

Entrée brute :
$ARGUMENTS

## Règle de sortie (non négociable)

Quel que soit le chemin — verdict rendu, grille incomplète, transport en échec, gate
indisponible — ta réponse finale est l'un des quatre blocs de ce fichier, recopié caractère pour caractère (les `═`, le
`→`, l'ordre des lignes), les seuls `<…>` substitués :

0. `build-grid.sh` a imprimé `GRID_INCOMPLETE` à l'Étape 1 → le bloc
   `══════ TASTE GATE ÉCHOUÉ (grille) ══════`, et l'agent n'est jamais lancé ;
1. le spawn de l'agent a lui-même échoué, l'agent n'a jamais tourné → le message ⚠️ de
   l'Étape 2 ;
2. l'agent a rendu `status: "error"` → le bloc `══════ TASTE GATE ÉCHOUÉ (transport) ══════` ;
3. l'agent a rendu `status: "ok"` → le bloc `══════ TASTE GATE ══════`, suivi du tableau des
   échecs s'il y en a, de `remarque_libre`, puis du next step.

**L'aiguillage est mécanique, il ne s'interprète pas.** Le bloc 1 a une seule cause : l'agent
n'existe pas pour le harness. Dès qu'un `status` te revient, il est exclu — c'est le bloc 2 ou
le bloc 3, quelle qu'en soit la raison, `agy` introuvable compris. Confondre les deux envoie
Romain réparer une installation qui n'a rien.

Rien avant le bloc, aucun préambule. Aucune action proposée qui n'y figure pas : tu n'offres
jamais d'installer, de configurer ni de réparer quoi que ce soit. Un gate qui répond dans ses
propres mots est un gate dont Romain ne peut plus voir d'un coup d'œil s'il a réellement
tourné — c'est exactement comme ça que 24 composants sont passés sans verdict le 07/08/2026.

L'Étape 4 (`trash "$TMP_DIR"`) tourne dans les quatre cas, blocs d'échec compris.

> Mesures du 05/09/2026, sur le chemin d'échec transport. Sans cette règle, deux runs sur
> deux ont écrit leur propre message d'erreur au lieu du bloc, l'un proposant d'installer
> `agy` — ce que ce fichier ne demande nulle part. Avec la règle mais sans l'aiguillage
> explicite, un run sur deux prenait encore le bloc 1 sur un `agy` introuvable : la cause
> réelle était un préflight `ls` qui ratait sa substitution de chemin, désormais supprimé. Le
> chemin nominal, lui, a toujours rendu le bon bloc.

## Capture des états d'interaction (avant d'invoquer)

Un rendu ne se juge pas sur son seul état au repos. Ce skill juge ce qu'on lui donne :
il ne pilote aucun navigateur. C'est donc à l'appelant de produire la planche **avant**
de l'invoquer. Sur la page cible, capturer en plus du repos :

1. **hover** sur le premier élément interactif de chaque famille (bouton, lien, point de
   graphe, ligne de tableau cliquable) ;
2. **focus clavier** sur le premier champ ou bouton (`Tab`) ;
3. l'état **après un clic** sur l'élément principal, s'il change quelque chose de visible.

Déclencher les états via `javascript_tool` (`dispatchEvent` de `mouseover`/`focus`) puis
capturer, et passer toutes les captures en arguments dans cet ordre : repos d'abord, puis
les états. Une seule capture reste acceptée — le verdict dira alors explicitement qu'il ne
couvre que le repos.

> Mesure du 01/08/2026 : un PASS 10/10 sur la seule capture au repos, suivi de deux bugs
> trouvés par Romain à la main — une infobulle sigma à fond blanc sur texte clair (illisible
> au survol) et des points d'apparence cliquable qui n'ouvrent rien (`setPointerCapture`
> détournant le `click`).

## Étape 0 — Chemins du skill

`BASE` = le « Base directory for this skill » injecté ci-dessus. Résous en absolu :
- `MISSION_FILE` = `BASE/references/mission.md`
- `SCHEMA_FILE` = `BASE/references/schema.json`
- `DETECT_DS` = `BASE/scripts/detect-ds.sh`
- `BUILD_GRID` = `BASE/scripts/build-grid.sh`

Vérifie l'existence des quatre (un seul appel Bash `ls`). Manquant → STOP « skill corrompu,
fichiers manquants ». Les grilles, c'est `BUILD_GRID` qui les trouve et les contrôle.

## Étape 0bis — Profil DS jugé

1. Un argument exactement égal à `ds=application`, `ds=perso`, `ds=institut`, `ds=apple-hig`,
   `ds=windows-hig`, `ds=gnome-hig` ou `ds=android-hig` est le sélecteur de profil : le consommer (ce n'est PAS une capture) et
   retenir ce profil.
2. Sinon, détection projet depuis le cwd, en un appel : `bash "<abs DETECT_DS>"`. Le script
   suit l'ordre du routeur erom-design (institut, perso déjà adopté, application, apple-hig,
   windows-hig, gnome-hig ou android-hig déclaré, gnome-hig pour une app Rust en GTK 4, application pour une
   app Cargo/Tauri, Electron, Next.js ou Astro, apple-hig pour un projet Swift, windows-hig pour
   un projet WinUI, WPF ou Windows Forms, gnome-hig pour un autre projet GTK 4 ou libadwaita,
   android-hig pour un projet Gradle Android, perso par défaut) et imprime une ligne `DS=<profil> SIGNAL=<…>`. Retenir
   `<profil>` tel quel ; ne pas réinterpréter le signal.
3. Une seule exception : tu sais que les captures montrent une app native (tu viens de les
   prendre) ET le signal est `défaut` ou désigne une autre plateforme → retenir `apple-hig` pour
   une fenêtre SwiftUI ou AppKit ou un simulateur iPhone, `windows-hig` pour une fenêtre WinUI,
   WPF ou Windows Forms, `gnome-hig` pour une fenêtre GTK 4 ou libadwaita, `android-hig` pour un
   émulateur ou un appareil Android. C'est le cas d'un
   serveur ou d'un site qui a aussi son app, ou d'une app livrée sur plusieurs systèmes. Si tu ne sais pas d'où viennent les captures, garder le
   profil détecté.

Le profil retenu (`PROFIL`) s'affiche dans le verdict (Étape 3).

> Mesure du 27/12/2026 : la maquette SwiftUI d'une app Mac, conforme aux guidelines Apple et
> validée par Romain, a eu FAIL 6/10 en `application`. Les quatre échecs (mode clair, blocs
> arrondis, icônes à la couleur d'accent, textes en français) venaient du DS eRom. Une app
> Swift qui porte vraiment le DS application le déclare dans son `CLAUDE.md` ou `_memory_/`
> (« DS application » ou `ds=application`), et le script la reconnaît. Même mesure côté Windows
> le 31/12/2026 : une maquette conforme aux règles de Microsoft a eu FAIL 6/10 en `application`
> et PASS 10/10 en `windows-hig`. Et côté GNOME, le même jour : une maquette libadwaita a eu FAIL
> 6/10 en `application` et PASS 10/10 en `gnome-hig`. Côté Android, le même jour encore : une
> maquette Material 3 a eu FAIL 6/10 en `application` et PASS 10/10 en `android-hig`.

> Une web app vanilla (JS + CSS sans framework) ne se distingue pas d'un site par ses
> fichiers : elle tombe sur perso, sauf `ds=application` ou un CLAUDE.md qui déclare le
> DS application.

## Étape 1 — Valider et préparer l'entrée (UN appel Bash)

Chaque argument restant (le sélecteur `ds=…` a été consommé à l'Étape 0bis) est un
chemin d'image locale ou une URL, éventuellement préfixé de son état sous la forme
`<label>=<chemin>` (`hover=/tmp/h.png`). Sans argument image → demande une fois et stop.

Attribution des labels : un argument préfixé garde son label ; sinon le premier prend `repos`
et les suivants `etat-2`, `etat-3`… Le nom de fichier retenu est `etat-<n>-<label>.<ext>`, le
label servant tel quel d'étiquette d'INPUT à l'Étape 2.

CONTRAINTE agy : refuse tout chemin contenant un composant caché (`.claude`, `.gemini`, …). Tout ce que le juge doit VOIR passe donc par un dossier de travail non caché :

```bash
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/taste-gate-XXXXXX")
# pour CHAQUE argument, dans l'ordre reçu :
#   cas URL : curl -fsSL "<url>" -o "$TMP_DIR/etat-<n>-<label>.<ext>"
#   cas fichier local : cp "<chemin>" "$TMP_DIR/etat-<n>-<label>.<ext>"
# assemblage de la grille : commune + annexe du profil, contrôlée (dix critères ou rien)
bash "<abs BUILD_GRID>" "<PROFIL>" "$TMP_DIR/grille.md"
file "$TMP_DIR"/etat-*
```

- `GRID_OK …` est attendu. `GRID_INCOMPLETE <raison>` → bloc « grille » de l'Étape 3, Étape 4,
  puis stop : aucun agent lancé, aucune grille recomposée à la main. (Mesure du 09/12/2026 :
  un `sed` tapé à la place du script a ignoré en silence un chemin mal cité, et un écran a eu
  PASS 9/10 sur une grille sans C4 à C7.)
- Extension conservée depuis la source ; formats acceptés : png, jpg/jpeg, webp, gif.
- `file` doit confirmer une image (« PNG image data », « JPEG image data », …) pour **chaque** capture. Une seule en échec → STOP « l'entrée n'est pas une image lisible », `trash "$TMP_DIR"`.
- Fichier local introuvable ou curl en échec → STOP avec le message d'erreur.
- Jamais de secret ni de donnée perso dans l'image envoyée : au moindre doute signalé par le contexte, demander à Romain d'abord.

## Étape 2 — Lancer le juge (transport `erom-vision:gemini-vision`)

**Dépendance déclarée : l'agent de transport du plugin `erom-vision`.** La skill et l'agent
sont livrés ensemble, donc le seul cas où l'agent manque est un cache de plugins non rechargé.

**Aucun préflight en bash.** Le seul juge fiable de l'existence de l'agent est le spawn
lui-même. (Mesure du 05/09/2026 : un préflight `ls` sur le chemin de l'agent rendait un faux
`GATE_INDISPONIBLE` dans un run sur deux, parce qu'il reposait sur une substitution de chemin,
et affichait alors à Romain une « installation incomplète » sur une installation saine.)

Spawn `erom-vision:gemini-vision` directement. Annonce avant le spawn :
« **Jugement en cours…** le juge vision analyse le screenshot (jusqu'à 9 min). »

Si et seulement si le spawn LUI-MÊME échoue — « Agent type not found », l'agent n'a jamais
tourné, aucun `status` ne revient — **ne continue pas en silence**. Dis à Romain, mot pour
mot :

> ⚠️ **Taste gate indisponible.** L'agent `erom-vision:gemini-vision` n'est pas chargé : le
> cache de plugins n'a pas été rechargé depuis son installation. Lance `/reload-plugins`, un
> simple retry ne suffit pas. Sinon je te montre le rendu en te disant explicitement
> qu'aucun jugement automatique ne l'a couvert.

Puis stop. Un rendu montré sans gate se montre en le disant ; il ne se montre jamais comme s'il avait été
jugé. (Mesure du 07/08/2026 : sur le DS Institut, l'agent introuvable a fait abandonner le gate en silence,
24 composants livrés sans un seul verdict, validés par Romain sans qu'il le sache. Mesure du 07/08 sur
macronisme : après ajout d'un agent, un retry ne suffit pas, le `/reload-plugins` manuel oui.)

Une ligne `SCREENSHOT_<LABEL>:` par capture, dans l'ordre des arguments (label en majuscules),
puis `GRILLE:`. Le transport gère nativement N inputs étiquetés.

```
Agent(
  subagent_type: "erom-vision:gemini-vision",
  prompt: "MISSION_FILE=<abs mission.md>\nSCHEMA_FILE=<abs schema.json>\nVALIDATE_JQ=has(\"verdict\") and (.verdict|IN(\"PASS\",\"FAIL\")) and has(\"score\") and (.score|type==\"number\" and .>=0 and .<=10) and has(\"failed\") and (.failed|type==\"array\" and all(has(\"critere\") and has(\"preuve_observee\") and has(\"suggestion_courte\"))) and has(\"etats_couverts\") and (.etats_couverts|type==\"array\" and length>=1) and has(\"remarque_libre\")\nINPUTS:\nSCREENSHOT_REPOS:<abs $TMP_DIR/etat-1-repos.ext>\nSCREENSHOT_HOVER:<abs $TMP_DIR/etat-2-hover.ext>\nGRILLE:<abs $TMP_DIR/grille.md>\n\nExécute la procédure de transport."
)
```

(exemple à 2 captures — mets exactement autant de lignes `SCREENSHOT_*` que d'images préparées
à l'Étape 1, jamais plus : un état déclaré sans image est un état non jugé.)

Le juge ne modifie JAMAIS rien : verdict + critères échoués + suggestions, c'est tout.

## Étape 3 — Parser et afficher

Retour = UNE ligne JSON `{devil, model, status, review|error+detail}`.

**Les blocs ci-dessous s'affichent VERBATIM**, caractères `═` compris. Tu substitues
uniquement ce qui est entre `<…>` ; tu ne résumes pas, tu ne reformules pas, tu ne remplaces
pas par ta propre mise en forme, tu n'ajoutes pas de préambule. Le bloc EST la sortie : c'est
à sa forme fixe que Romain reconnaît d'un coup d'œil qu'un jugement a réellement eu lieu.

### `GRID_INCOMPLETE` (Étape 1, l'agent n'a pas tourné)
```
══════ TASTE GATE ÉCHOUÉ (grille) ══════
Erreur : GRID_INCOMPLETE — <raison>
→ Aucun jugement rendu : la grille du profil n'a pas ses dix critères.
```

### `status: "error"`
```
══════ TASTE GATE ÉCHOUÉ (transport) ══════
Erreur : <error> — <detail>
→ Relance (/erom-vision:gate-vision <image>), ou jugement manuel.
```

### `status: "ok"` — échecs en tête

```
══════ TASTE GATE ══════
Verdict : [PASS ✓ | FAIL ✗]  ·  Score : <score>/10
Juge : gemini (<model>)  ·  Image : <nom du fichier source>
Profil DS : <application | perso | institut | apple-hig | windows-hig | gnome-hig | android-hig>  ·  États jugés : <etats_couverts joints par « · »>
```

Si `etats_couverts` ne correspond pas aux captures envoyées (état manquant, ou déclaré sans avoir
été fourni), affiche « ⚠ le juge n'a pas couvert tous les états envoyés » et traite le verdict
comme ne portant que sur les états réellement listés.

Dès que `failed` n'est pas vide, PASS compris, d'abord le tableau des échecs (ordre de la
grille) : un 9/10 dont on ne voit pas le point perdu ne sert à rien.

```
| Critère | Preuve observée | Suggestion |
```

Puis `remarque_libre` en citation. Si `score` ≠ 10 − nombre d'échecs, affiche l'avertissement « ⚠ incohérence score/échecs remontée par le juge » sans corriger toi-même.

### Next step selon verdict
- **PASS**, plusieurs états couverts → « Prêt pour l'œil de Romain (états jugés : <liste>). »
- **PASS**, `etats_couverts` réduit au seul repos → « Rendu conforme **au repos**. Les états
  d'interaction (survol, focus, clic) ne sont pas couverts par ce gate : les vérifier à la main
  avant de montrer à Romain. »
- **FAIL** → « Corrige les critères échoués puis re-juge (max 2 cycles avant de montrer l'état à Romain tel quel, échecs assumés). »

## Étape 4 — Nettoyage

`trash "$TMP_DIR"` (succès comme échec). Jamais de `rm`.
