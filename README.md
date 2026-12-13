# AI Platform for DataCenter Tycoon

Gameplay mod in development. The only installable build is PlatformProbe, a read-only diagnostic. Ctrl+F2 toggles the credit trace and Ctrl+F3 records a rack/platform snapshot. The prototype and unwired dev-test tools in lab/ are excluded from the probe ZIP.

## Releases

Lab tests: `(cd lab && lua serving_test.lua && lua split_test.lua)`.

Build the launcher ZIP with `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch to release mode in the ZIP, if present. It never edits local files. Commit the manifest version, changelog and release notes together, then push a matching numeric tag such as `PlatformProbe-v0.1.1`. Run **Release mod** from GitHub Actions on main and enter that tag. It defaults to a pre-release. Use stable only after in-game verification. Do not replace published versions.
