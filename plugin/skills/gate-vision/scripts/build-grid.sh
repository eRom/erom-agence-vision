#!/bin/bash
# Assemble la grille du juge : critères communs + annexe du profil, insérée au marqueur.
# Usage : build-grid.sh <application|perso|institut|apple-hig|windows-hig|gnome-hig|android-hig> <fichier de sortie>
# Sortie : « GRID_OK … », ou « GRID_INCOMPLETE … » et code 1 sans laisser de grille.
# `sed r` ignore en silence un fichier introuvable : le 09/12/2026, un PASS 9/10 a été rendu
# sur une grille sans C4 à C7. D'où les deux contrôles, avant et après l'assemblage.

profile="$1"
out="$2"
refs="$(cd "$(dirname "${BASH_SOURCE[0]}")/../references" 2>/dev/null && pwd)"
common="$refs/grille-commune.md"
annex="$refs/grille-$profile.md"

fail() { echo "GRID_INCOMPLETE $1"; exit 1; }

[ -n "$out" ] || fail "missing output path"
[ -f "$common" ] || fail "common grid not found: $common"
[ "$profile" != "commune" ] && [ -f "$annex" ] || fail "unknown profile: ${profile:-empty}"

grid="$(sed -e "/<!-- CRITERES-DS -->/r $annex" "$common")"
for n in 1 2 3 4 5 6 7 8 9 10; do
  [ "$(printf '%s\n' "$grid" | command grep -c "^## C$n ")" = 1 ] || fail "criterion C$n missing or duplicated (profile $profile)"
done

printf '%s\n' "$grid" > "$out" || fail "cannot write: $out"
echo "GRID_OK profile=$profile criteria=10 file=$out"
