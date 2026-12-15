# Maintain and package AI Platform Control

**English** · [Deutsch](de/releases.md) · [Français](fr/releases.md) · [Español](es/releases.md) · [简体中文](zh-CN/releases.md) · [日本語](ja/releases.md) · [한국어](ko/releases.md) · [Svenska](sv/releases.md) · [Suomi](fi/releases.md) · [Deutsch (Schweiz)](de-CH/releases.md) · [Afrikaans](af/releases.md)

Use a Windows build environment with Visual Studio 2022 C++ Build Tools. From the repo root, run `py -B tools/pack.py --gameplay --test-release-mode` for a gameplay ZIP. Set `DCT_ROOT` to the game folder for a nondefault Steam library. The packer checks the pinned game executable and runs the native accounting tests. The DLL refuses unsupported executables. Without `--gameplay`, the local packer builds the older diagnostics variant.

## Tests

`py -B tests/run.py` runs the Lua tests without the game. It needs the Python package `lupa`, or a 64-bit Lua 5.3 or 5.4 DLL named in `LUA_DLL`. `py -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit Scripts folder>` loads the finished ZIP with the real ModKit outside the game and needs `LUA_DLL`.

## Publish

Releases are manual. Set `version` in `gameplay/PlatformProbe/mod.json`, update RELEASE_NOTES.md, push to main, then push the tag `PlatformProbe-v<version>` on that commit. The workflow refuses a tag that does not match the manifest. It publishes the ZIP and a `.sha256` file with the checksums of the ZIP and the DLL. A push to main only runs the tests. Do not publish a stable build until the [roadmap checks](roadmap.md) and moderator review are complete.

## Check that a release matches the source

The build is reproducible with the same MSVC toolset, whose version the build prints. Check out the tag and run `py -B tools/pack.py --verify <downloaded ZIP>`. It rebuilds the mod and names every file that differs. A different toolset version can produce a different DLL from the same source.
