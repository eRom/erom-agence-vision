#!/bin/bash
# Détecte le profil jugé pour le projet courant (cwd), dans l'ordre du routeur erom-design :
# 1 institut, 2 perso déjà adopté, 3 application déclaré, 4 apple-hig, windows-hig, gnome-hig puis
# android-hig déclarés, 5 gnome-hig pour une app Rust en GTK 4, 6 application pour une app Rust, web ou
# Electron, 7 apple-hig pour un projet Swift, 8 windows-hig pour un projet WinUI, WPF ou Windows
# Forms, 9 gnome-hig pour un autre projet GTK 4 ou libadwaita, 10 android-hig pour un projet
# Gradle Android, 11 perso par défaut.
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

# « Human Interface Guidelines » seul désigne Apple, sauf si le projet parle de celles de GNOME.
if hit 'apple-hig' CLAUDE.md AGENTS.md _memory_/ ||
  { hit 'human interface guidelines' CLAUDE.md AGENTS.md _memory_/ && ! hit 'gnome-hig|gnome human interface guidelines' CLAUDE.md AGENTS.md _memory_/; }; then
  echo "DS=apple-hig SIGNAL=apple-hig déclaré"; exit 0
fi
if hit 'windows-hig' CLAUDE.md AGENTS.md _memory_/; then
  echo "DS=windows-hig SIGNAL=windows-hig déclaré"; exit 0
fi
if hit 'gnome-hig|gnome human interface guidelines' CLAUDE.md AGENTS.md _memory_/; then
  echo "DS=gnome-hig SIGNAL=gnome-hig déclaré"; exit 0
fi
if hit 'android-hig' CLAUDE.md AGENTS.md _memory_/; then
  echo "DS=android-hig SIGNAL=android-hig déclaré"; exit 0
fi

if [ ! -d src-tauri ] && hit '^[^#]*(libadwaita|gtk4|relm4)' Cargo.toml; then
  echo "DS=gnome-hig SIGNAL=app GNOME en Rust (Cargo.toml)"; exit 0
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

gnome_signs="dependency\(['\"](libadwaita-1|gtk4)['\"]|require_version\(['\"](Adw['\"]|Gtk['\"], *['\"]4)|gi://Adw|^using Adw 1;|org\.gnome\.Platform"
gnome_project="$(command find . -maxdepth 3 \( -name node_modules -o -name '.?*' \) -prune -o -type f \( -name meson.build -o -name '*.blp' -o -name '*.py' -o -name '*.js' -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' \) -exec grep -lE "$gnome_signs" {} + 2>/dev/null | head -1)"
if [ -n "$gnome_project" ]; then
  echo "DS=gnome-hig SIGNAL=app native GNOME ($gnome_project)"; exit 0
fi

# React Native, Expo, Capacitor et Flutter génèrent un dossier android/ : ce n'est pas une app native.
if ! hit '"(react-native|expo|@capacitor/core)"[[:space:]]*:' package.json && [ ! -f pubspec.yaml ]; then
  android_project="$(command find . -maxdepth 3 \( -name node_modules -o -name build -o -name '.?*' \) -prune -o -type f \( -name build.gradle -o -name build.gradle.kts -o -name libs.versions.toml \) -exec grep -lE 'com\.android\.application|libs\.plugins\.android\.?[aA]pplication' {} + 2>/dev/null | head -1)"
  if [ -n "$android_project" ]; then
    echo "DS=android-hig SIGNAL=app native Android ($android_project)"; exit 0
  fi
fi

echo "DS=perso SIGNAL=défaut (aucun signal institut, perso, application, apple-hig, windows-hig, gnome-hig ni android-hig)"
