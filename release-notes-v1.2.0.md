# What's new in v1.2.0

- Create or edit project settings next to a `VERSION` file. Open an unfamiliar `VERSION` directly and add it to your project list from the File menu.
- VerBump warns when a format refers to an undefined list. It suggests `{#major}` for a numeric counter and prevents the bump from replacing the version with `?`.
- Settings are now in the File menu (`Ctrl+,`). The help buttons point to examples, and changed versions are easier to read in both themes.
- Settings opens with the active project selected when it is already configured. Press `Ctrl+Space` in the Format field to insert a format token.
- The Windows x64 installer bundles .NET 10. Automated Windows builds and version-format regression checks run through GitHub Actions.

---

# Was ist neu in v1.2.0

- Projekteinstellungen lassen sich direkt neben einer `VERSION`-Datei anlegen und bearbeiten. Eine direkt geöffnete, unbekannte `VERSION` kann über das Dateimenü in die Projektliste übernommen werden.
- VerBump warnt, wenn ein Format eine undefinierte Liste verwendet. Für einen numerischen Zähler schlägt es `{#major}` vor und verhindert, dass beim Erhöhen ein `?` als Version eingetragen wird.
- Die Einstellungen liegen jetzt im Dateimenü (`Strg+,`). Die Hilfe-Buttons führen zu Beispielen, und geänderte Versionswerte sind in beiden Designs besser lesbar.
- Die Einstellungen wählen das aktive Projekt aus, wenn es bereits eingerichtet ist. Mit `Strg+Leertaste` lassen sich Bausteine ins Formatfeld einfügen.
- Der Windows-x64-Installer bringt .NET 10 mit. GitHub Actions führt automatisierte Windows-Builds und Regressionstests für Versionsformate aus.
