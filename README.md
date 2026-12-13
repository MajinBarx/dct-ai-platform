# AI Platform Control for DataCenter Tycoon

Gameplay mod in development. The only installable build is PlatformProbe, a read-only diagnostic. In a disposable save with an active Mining rack, press Ctrl+F2 and let it run unpaused for 15 seconds without spending tokens. Ctrl+F3 records a rack/platform snapshot. The capture records changes to CompanyTokens even when the reflected hook sees nothing. The UE4SS log labels TRACE start/tick/end and CREDIT calls. A company-wide credit without a rack identity does not prove a safe per-rack hook. The prototype and unwired dev-test tools in lab/ are excluded from the probe ZIP.

## Releases

Lab tests: `(cd lab && lua serving_test.lua && lua split_test.lua)`.

Build the launcher ZIP with `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch to release mode in the ZIP, if present. It never edits local files. Commit the manifest version, changelog and release notes together, then push a matching numeric tag such as `PlatformProbe-v0.1.1`. Run **Release mod** from GitHub Actions on main and enter that tag. It defaults to a pre-release. Use stable only after in-game verification. Do not replace published versions.
