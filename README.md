# VerBump

**Version file manager for Windows developers**

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Microsoft Store](https://img.shields.io/badge/Microsoft%20Store-9NW857TDJJZG-0078D4?logo=microsoft)](https://apps.microsoft.com/detail/9NW857TDJJZG)
[![GitHub release](https://img.shields.io/github/v/release/mbaas2/VerBump)](https://github.com/mbaas2/VerBump/releases/latest)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4-pink?logo=github-sponsors)](https://github.com/sponsors/mbaas2)

Ever pushed code only to realize you forgot to bump the VERSION file — again?
VerBump keeps all your projects' version state in one view, highlights stale
ones in orange, and lets you bump with a single keystroke — before every push.

→ **[Website & full documentation](https://mbaas2.github.io/VerBump/)**

![VerBump main window](docs/screenshots/main-en.png)

![VerBump row context menu for Git tags & hooks](docs/screenshots/context-en.png)

![VerBump Git pre-commit hook](docs/screenshots/hook-en.png)

## Features

- **Staleness detection** — highlights projects where source files are newer than the current VERSION or were updated after last commit
- **Keyboard-driven** — jump to any project with Alt+A–Z / Alt+0–9, bump with Ctrl+1–4, undo with Ctrl+Z
- **Multiple schemes** — SemVer, CalVer, named lists with range expansion, and custom format strings
- **Flexible version sources & multi-file sync** — manage classic `VERSION` files or embed/update versions inside any text file via a pattern (`Source…`), and automatically mirror the version into additional files (`Also update…`) with drift detection
- **Git hooks & annotated tags** — install, update, or remove hooks in one click from the status bar badge, context menu, or Settings; create annotated Git tags (`git tag -a`) right from the hook dialog (`Alt+T`) or the row context menu (including pushing a single tag or all tags)
- **Explorer integration** — toggle folder/VERSION/settings context menus and double-click support for `VERSION` files directly in Settings or during installation (per user, no admin required)
- **Local settings discovery** — automatically finds `verbump-settings.json` / `.json5` walking up to the Git root; supports relative paths, favorites, and history
- **Flexible ignore rules** — global + per-project, with `!`-prefix exclusion
- **Multilingual** — English and German; add more by dropping a `lang.xx.json` next to the exe
- **Zero dependencies** — single self-contained `.exe`, no .NET runtime installation needed
- **CLI arguments** — `--check`, `--bump=1..4`, `--settings=<path>`, `--lang=<xx>`, or pass a project path directly

## Download & Installation

- **Microsoft Store (recommended):** [Get VerBump from the Microsoft Store](https://apps.microsoft.com/detail/9NW857TDJJZG) — signed MSIX package with automatic updates, native Windows 11 Explorer context menu, and `verbump.exe` CLI alias in `PATH`.
- **WinGet:**
  ```powershell
  winget install 9NW857TDJJZG -s msstore
  ```
- **GitHub Releases (Installer / Portable):** → **[Latest release](https://github.com/mbaas2/VerBump/releases/latest)**

Windows 10/11 · x64 · Self-contained

## Building from source

Requires [.NET 10 SDK](https://dotnet.microsoft.com/download).

```bash
# Debug build
dotnet build src/VerBump.csproj

# Release — single self-contained exe
dotnet publish src/VerBump.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true
```

Output: `src/bin/Release/net10.0-windows/win-x64/publish/VerBump.exe`

## Support

Found a bug or have a feature request? [Open an issue](https://github.com/mbaas2/VerBump/issues) or contact me directly at [verbump@mbaas.de](mailto:verbump@mbaas.de) — I'm available for questions, feedback, and the occasional VerBump war story.

VerBump is free and open source (MIT). If it saves you time, consider buying me a coffee or a coffee machine:

[![Sponsor on GitHub](https://img.shields.io/badge/Sponsor%20on%20GitHub-%E2%9D%A4-pink?logo=github-sponsors&style=for-the-badge)](https://github.com/sponsors/mbaas2)
[![Buy me a coffee](https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-FFDD00?style=for-the-badge)](https://buymeacoffee.com/mbaas)

## License

[MIT](LICENSE) © 2025–2026 Michael Baas
