using System;
using System.Collections.Generic;
using System.IO;

var counter = new FormatScheme("{#major}");
if (counter.MissingList != null || counter.Bump("671", 0) != "672")
    throw new Exception("Numeric major counter failed.");

var unknown = new FormatScheme("{major}");
if (unknown.MissingList != "major")
    throw new Exception("Undefined list was not detected.");

var defined = new FormatScheme("{major}", new Dictionary<string, string[]> { ["MAJOR"] = ["alpha", "beta"] });
if (defined.MissingList != null || defined.Bump("alpha", 0) != "beta")
    throw new Exception("Defined list was not recognized.");

var semver = SchemeFactory.Create(new ProjectEntry());
ExpectVersion("Major resets minor and patch", "2.0.0", semver.Bump("1.2.3", 0));
ExpectVersion("Minor resets patch", "1.3.0", semver.Bump("1.2.3", 1));
ExpectVersion("Patch preserves major and minor", "1.2.4", semver.Bump("1.2.3", 2));

var staged = new FormatScheme("{#major}{stage}", new Dictionary<string, string[]> { ["stage"] = ["-alpha", "-beta"] });
ExpectVersion("Bumping a counter preserves an independent list", "672-alpha", staged.Bump("671-alpha", 0));
ExpectVersion("Bumping a list preserves the counter", "671-beta", staged.Bump("671-alpha", 1));

string sourcePath = Path.GetTempFileName();
try {
    var source = new TextVersionSource("example.build", @"^ID: Package, Version=(?<version>[0-9]+\.[0-9]+)\r?$");
    string document = "ID: Package, Version=3.8\r\nMessage: v3.8\r\n";
    File.WriteAllText(sourcePath, document);
    ExpectVersion("Read embedded version", "3.8", source.Read(sourcePath));
    source.Write(sourcePath, "3.8", "3.9", backup: false);
    ExpectVersion("Preserve surrounding document", "ID: Package, Version=3.9\r\nMessage: v3.8\r\n", File.ReadAllText(sourcePath));
    File.WriteAllText(sourcePath, document + document);
    try {
        source.Write(sourcePath, "3.8", "3.9", backup: false);
        throw new Exception("Ambiguous version source was accepted.");
    } catch (InvalidDataException) { }
    ExpectVersion("Ambiguous source is unchanged", document + document, File.ReadAllText(sourcePath));
} finally { File.Delete(sourcePath); }

string syncDir = Path.Combine(Path.GetTempPath(), "verbump-sync-test-" + Guid.NewGuid().ToString("N"));
Directory.CreateDirectory(syncDir);
try {
    File.WriteAllText(Path.Combine(syncDir, "package.json"), "{\r\n  \"version\": \"1.2.3\"\r\n}\r\n");
    File.WriteAllText(Path.Combine(syncDir, "app.csproj"), "<Project><Version>1.2.0</Version></Project>\r\n");
    var entry = new ProjectEntry {
        Path = syncDir,
        SyncTargets = [
            new TextVersionSource("package.json", @"^  ""version"": ""(?<version>[^\r\n]+?)""\r?$"),
            new TextVersionSource("app.csproj", @"^<Project><Version>(?<version>[^<]+)</Version></Project>\r?$"),
        ]
    };
    var drift = TextVersionSource.FindSyncDrift(entry, syncDir, "1.2.3");
    if (drift.Count != 1 || !drift[0].Contains("app.csproj"))
        throw new Exception($"Expected 1 drift entry for app.csproj, got: {string.Join("; ", drift)}");
    var written = TextVersionSource.WriteSyncTargets(entry, syncDir, "1.2.4", backup: false);
    if (written.Count != 2)
        throw new Exception($"Expected 2 synced files, got {written.Count}.");
    ExpectVersion("Synced package.json", "1.2.4", entry.SyncTargets[0].Read(Path.Combine(syncDir, "package.json")));
    ExpectVersion("Synced app.csproj", "1.2.4", entry.SyncTargets[1].Read(Path.Combine(syncDir, "app.csproj")));
    if (TextVersionSource.FindSyncDrift(entry, syncDir, "1.2.4").Count != 0)
        throw new Exception("Expected zero drift after WriteSyncTargets.");
} finally { Directory.Delete(syncDir, recursive: true); }

Console.WriteLine("VerBump checks passed.");

static void ExpectVersion(string scenario, string expected, string actual) {
    if (actual != expected)
        throw new Exception($"{scenario}: expected '{expected}', got '{actual}'.");
}
