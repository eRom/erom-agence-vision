# Gotchas — erom-vision

Dernière mise à jour : 2026-12-31.

## Un préflight qui dépend d'une substitution de chemin rate un run sur deux

`SKILL.md` peut poser un chemin en placeholder (`<BASE>/../../agents/x.md`) en comptant sur
le modèle pour le substituer avant d'exécuter le bash. Il le rate régulièrement : mesuré le
05/09/2026, un préflight `ls` sur le chemin de l'agent a rendu un faux `GATE_INDISPONIBLE`
dans 2 runs sur 4, sur une installation parfaitement saine (agent présent, vérifié par `ls`
à la main dans le cache du plugin). Le message affiché envoyait alors réparer une
installation qui n'avait rien.

Corrigé en supprimant le préflight, pas en le durcissant : la skill et l'agent étant livrés
dans le même plugin, le seul juge fiable de l'existence de l'agent est le spawn lui-même. La
règle générale : dans un `SKILL.md`, n'écris du bash qu'avec de vraies variables shell
(`$HOME`, `$PWD`) ou des chemins absolus en dur. Un placeholder que le modèle doit remplir
est un point de panne silencieux.

## La skill reformule son bloc de sortie sur le chemin d'échec

Un gabarit d'affichage posé dans un fence de `SKILL.md` est lu comme une illustration, pas
comme une contrainte. Le chemin nominal (verdict PASS/FAIL) le respecte ; le chemin d'échec
transport, non : la skill écrit son propre message, et peut même proposer une action absente
du fichier (« tu veux que je configure `agy` maintenant ? »). Résultat : Romain perd le
repère visuel qui lui dit d'un coup d'œil qu'un jugement a eu lieu.

Corroboré 2 fois le 05/09/2026 sur `AC-5`. Une consigne « affiche VERBATIM » en tête de
l'Étape 3 n'a pas suffi. Ce qui a marché, c'est une section « Règle de sortie
(non négociable) » **en tête de fichier**, qui énumère les blocs possibles, dit à quelle
condition mécanique chacun se déclenche, et interdit toute action proposée hors fichier.
Même cause pour le `TMP_DIR` non corbeillé sur ce chemin : la skill sortait avant l'Étape 4.

Re-vérifier, depuis la racine du dépôt. Attendu : la sortie commence par
`══════ TASTE GATE ÉCHOUÉ (transport) ══════`, et rien avant.

```bash
AGY_BIN=/nonexistent claude --plugin-dir plugin --permission-mode bypassPermissions \
  -p "/erom-vision:gate-vision <une-capture.png>"
```

Piège du test lui-même : `AGY_BIN` n'atteint pas toujours le sous-processus Bash de l'agent,
et le repli `command -v agy` retrouve alors le vrai binaire. Le run rend un vrai verdict au
lieu du bloc d'échec, ce qui ressemble à un bug et n'en est pas. Trancher sur les logs :
un run daté dans `~/.gemini/antigravity-cli/log/cli-*.log` au moment du test prouve
qu'`agy` a tourné pour de bon.

## `erom-gemini` porte le même manifeste cassé que celui décrit à l'invariant 5

L'invariant 5 du `CLAUDE.md` (clé `agents` explicite = `Agents (0)`) s'est confirmé une
seconde fois hors de ce dépôt : `erom-gemini@0.3.0` déclare
`"agents": ["./agents/gemini-run.md"]` et `claude plugin details erom-gemini` affiche
`Agents (0)`. Son agent `gemini-run` est donc probablement invisible à l'inventaire chez
lui aussi. Non corrigé ici, c'est un autre dépôt.

```bash
cd ~/dev/erom-agence-gemini && claude --plugin-dir plugin plugin details erom-gemini
```

## agy : le modèle se passe en alias, l'effort en flag

Depuis Gemini 4 Hydrogen (13/11/2026), `agy models` liste des ids suffixés par effort
(`gemini-4-hydrogen-high`, `-low`, …) mais accepte l'alias nu `--model gemini-4-hydrogen`
combiné à `--effort low|medium|high|xhigh|max`. Mesuré le 13/11/2026 : `--effort high` résout
`gemini-4-hydrogen-high`, `--effort low` résout `gemini-4-hydrogen-low` (log `model_resolver.go`).
Le label renvoyé à l'enveloppe reste `Gemini 4 Hydrogen (High)`. Re-vérifier :

```bash
grep -n "resolved to" ~/.gemini/antigravity-cli/log/$(ls -t ~/.gemini/antigravity-cli/log/ | head -1)
```

## `sed '/marqueur/r fichier'` ignore en silence un fichier introuvable

Le 09/12/2026, un écran de Vigie a eu PASS 9/10 sur une grille sans C4 à C7 : la skill faisait
taper l'assemblage en `sed … r $ANNEXE`, et le chemin est arrivé entre guillemets simples
(c'est ce que fait `$` en Code Mode quand on place une valeur entre des guillemets déjà
ouverts). `sed` n'a rien dit, code de sortie 0. Le juge l'a noté en remarque, personne ne l'a vu.

Depuis le 27/12/2026, `scripts/build-grid.sh` assemble la grille et refuse d'en rendre une qui
n'a pas C1 à C10 une fois chacun. Re-vérifier la cause (attendu : 6), puis le garde-fou
(attendu : `GRID_INCOMPLETE`, code 1) :

```bash
cd plugin/skills/gate-vision/references
sed -e "/<!-- CRITERES-DS -->/r '$PWD/grille-application.md'" grille-commune.md | grep -c '^## C'
bash ../scripts/build-grid.sh inconnu "$TMPDIR/grille.md"; echo "exit $?"
```

## Écrire `ds=application` dans un `_memory_/` suffit à déclarer le profil

Depuis le 27/12/2026, `detect-ds.sh` lit `ds=perso`, `ds=application`, `apple-hig` et, depuis le 31/12/2026, `windows-hig` dans `CLAUDE.md`
et `_memory_/` comme une déclaration du projet. C'est voulu : Vigie est reconnue grâce à une ligne de
son `patterns.md`. Revers : une simple mention, même négative, compte aussi, et l'ordre tranche
(perso, application, apple-hig, puis windows-hig). Projet à deux interfaces (site et app Mac, ou app Mac
et app Windows) : passer `ds=`.

```bash
cd ~/dev/agence-vigie && bash ~/dev/erom-agence-vision/plugin/skills/gate-vision/scripts/detect-ds.sh   # DS=application
```

## Capturer une fenêtre Windows depuis SSH : trois pièges

Vécus le 31/12/2026 sur la VM `win-test`, en recettant windows-hig.

- SSH n'a pas de bureau. Sans session ouverte (`query user` répond « Aucun utilisateur »), aucune vraie
  app ne se capture. C'est Romain qui tape le mot de passe, jamais l'agent.
- `CopyFromScreen` copie ce qui est affiché, pas la fenêtre visée. Romain se connectait à Claude dans la VM :
  la capture du Bloc-notes montrait sa page de connexion. Vérifier que personne ne s'en sert, puis
  regarder chaque capture avant de l'envoyer au juge.
- Paramètres ouvre d'abord un écran de démarrage, remplacé ensuite : la première fenêtre trouvée a rendu une
  capture de 0x0. Attendre six secondes avant de chercher la fenêtre. Son volet affiche le nom du compte : le masquer.

```bash
ssh -o ConnectTimeout=5 win-vm "query user"   # une ligne « console … Actif » = session ouverte
```
