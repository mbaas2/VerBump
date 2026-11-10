using System;
using System.Collections.Generic;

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

Console.WriteLine("VerBump checks passed.");

static void ExpectVersion(string scenario, string expected, string actual) {
    if (actual != expected)
        throw new Exception($"{scenario}: expected '{expected}', got '{actual}'.");
}
