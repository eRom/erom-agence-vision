#!/bin/bash
# Détecte le profil jugé pour le projet courant (cwd), dans l'ordre du routeur erom-design :
# 1 institut, 2 perso déjà adopté, 3 application déclaré, 4 apple-hig puis windows-hig déclarés,
# 5 application pour une app Rust, web ou Electron, 6 apple-hig pour un projet Swift,
# 7 windows-hig pour un projet WinUI, WPF ou Windows Forms, 8 perso par défaut.
# Une déclaration passe avant Swift : une app Swift peut porter le DS application (Vigie).
# Sortie : une ligne « DS=<profil> SIGNAL=<ce qui a tranché> ».

hit() { command grep -rqiE "$1" "${@:2}" 2>/dev/null; }

if hit 'erom-institut' package.json src/ CLAUDE.md _memory_/; then
  echo "DS=institut SIGNAL=erom-institut référencé"; exit 0
fi

if hit 'shadcn' package.json components.json; then
  echo "DS=perso SIGNAL=shadcn (projet déjà sur le DS perso)"; exit 0
fi
if hit '(DS|design system|profil) perso|ds=perso' CLAUDE.md _memory_/; then
  echo "DS=perso SIGNAL=DS perso déclaré dans CLAUDE.md ou _memory_"; exit 0
fi

if hit 'erom-design-system-application|(DS|design system|profil) application|ds=application' CLAUDE.md _memory_/ package.json; then
  echo "DS=application SIGNAL=DS application déclaré"; exit 0
fi

if hit 'apple-hig|human interface guidelines' CLAUDE.md AGENTS.md _memory_/; then
  echo "DS=apple-hig SIGNAL=apple-hig déclaré"; exit 0
fi
if hit 'windows-hig' CLAUDE.md AGENTS.md _memory_/; then
  echo "DS=windows-hig SIGNAL=windows-hig déclaré"; exit 0
fi

if [ -f Cargo.toml ] || [ -d src-tauri ]; then
  echo "DS=application SIGNAL=app native (Cargo.toml ou src-tauri)"; exit 0
fi
if hit '"(electron|next|astro|@tauri-apps/api)"[[:space:]]*:' package.json; then
  echo "DS=application SIGNAL=web app ou Electron (dépendance $(command grep -oE '"(electron|next|astro|@tauri-apps/api)"[[:space:]]*:' package.json | head -1 | tr -d '": '))"; exit 0
fi

swift_project="$(command find . -maxdepth 3 \( -name node_modules -o -name '.?*' \) -prune -o \( -name Package.swift -o -name '*.xcodeproj' -o -name '*.xcworkspace' \) -print 2>/dev/null | head -1)"
if [ -n "$swift_project" ]; then
  echo "DS=apple-hig SIGNAL=app native Apple ($swift_project)"; exit 0
fi

windows_project="$(command find . -maxdepth 3 \( -name node_modules -o -name '.?*' \) -prune -o \( -name '*.csproj' -o -name '*.vcxproj' -o -name 'Directory.Build.props' \) -exec grep -liE 'UseWinUI|UseWPF|UseWindowsForms|WindowsAppSDK' {} + 2>/dev/null | head -1)"
if [ -n "$windows_project" ]; then
  echo "DS=windows-hig SIGNAL=app native Windows ($windows_project)"; exit 0
fi

echo "DS=perso SIGNAL=défaut (aucun signal institut, perso, application, apple-hig ni windows-hig)"
