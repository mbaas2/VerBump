# What's new in vNEXT

## New features

- Clickable Git hook status badge in the status bar (`Hook: ✓`, `Hook: off · install`, `Hook: ⚠ update`) that detects missing or outdated hooks (broken executable path or legacy post-commit hook) and installs, updates, or removes them in one click.
- Context menu now detects already-existing local Git tags, offers pushing an existing tag directly, and adds **Push all tags** (`git push origin --tags`).
- Multi-file version sync (**Also update…** / `syncTargets`): attach additional text files (e.g. `package.json`, `.csproj`, build manifests) to any project so they are updated automatically on Save, silent bump, and Git Hook commit (including `git add`), with automatic drift detection when a file falls out of sync.
- Windows Explorer integration (folder context menu, `VERSION` context menu with Major/Minor/Patch submenu, `verbump-settings.json` context menu, and double-click on `VERSION` with automatic Open-With fallback for other extensionless files) can now be toggled directly in **Settings** as well as during installation (per user, no admin required).

## Improvements

- Git tags created by VerBump (via context menu and post-commit hook) are now annotated tags (`git tag -a`) instead of lightweight tags; existing VerBump post-commit hooks are upgraded automatically.
- In Git hook mode (`--check`), an inline **Create tag …** checkbox (`Alt+T`) appears once the version is bumped, replacing the separate confirmation popup after clicking **Bump & Commit**, and remembers its checked state per repository.
- Removing a Git hook now also removes VerBump's `post-commit` hook block; hook menu visibility is now consistent with `VersionSource` projects.
- Fixed the Explorer `VERSION` cascading submenu (cleaned up legacy HKLM keys on upgrade), fixed the `&` mnemonic rendering in the Git hook banner, and added a **Buy me a coffee** link to About and the Help menu.

---

## Was ist neu in vNEXT

## Neue Features

- Klickbares Git-Hook-Badge in der Statuszeile (`Hook: ✓`, `Hook: aus · installieren`, `Hook: ⚠ aktualisieren`): erkennt fehlende oder veraltete Hooks (ungültiger EXE-Pfad oder alter Post-Commit-Hook) und installiert, aktualisiert oder entfernt sie mit einem Klick.
- Das Kontextmenü erkennt bereits lokal vorhandene Git-Tags, bietet für bestehende Tags direkt **Tag … pushen** an und ergänzt **Alle Tags pushen** (`git push origin --tags`).
- Mehrdateien-Synchronisation (**Mitpflegen…** / `syncTargets`): einem Projekt lassen sich beliebig viele weitere Textdateien (z. B. `package.json`, `.csproj`, Build-Dateien) zuordnen, die beim Speichern, lautlosen Bump und Git-Hook (inkl. `git add`) automatisch mitaktualisiert werden — inklusive Abweichungs-Erkennung (Drift).
- Die Windows-Explorer-Integration (Ordner-Kontextmenü, `VERSION`-Kontextmenü mit Major/Minor/Patch-Untermenü, `verbump-settings.json`-Kontextmenü sowie Doppelklick auf `VERSION` mit automatischem „Öffnen mit“-Fallback für andere Dateien ohne Extension) lässt sich nun sowohl im Installer als auch jederzeit direkt in den **Einstellungen** umschalten (pro Benutzer, kein Admin nötig).

## Verbesserungen

- Von VerBump erzeugte Git-Tags (über das Kontextmenü und den Post-Commit-Hook) werden nun als annotierte Tags (`git tag -a`) statt als Lightweight-Tags angelegt; bestehende VerBump-Post-Commit-Hooks werden automatisch aktualisiert.
- Im Git-Hook-Modus (`--check`) erscheint nach dem Erhöhen der Version direkt eine Checkbox **Tag … erzeugen** (`Alt+T`) statt der separaten Rückfrage nach **Bump & Commit** und merkt sich den Zustand pro Repository.
- **Git-Hook entfernen** räumt nun auch den VerBump-Block aus `post-commit` mit auf; die Sichtbarkeit im Kontextmenü berücksichtigt nun konsistent `VersionSource`-Projekte.
- Fehlerhaftes Explorer-Untermenü für `VERSION`-Dateien behoben (alte HKLM-Einträge werden beim Upgrade bereinigt), `&`-Darstellung im Hook-Banner korrigiert und **Buy me a coffee**-Link im Über-Dialog und Hilfemenü ergänzt.
