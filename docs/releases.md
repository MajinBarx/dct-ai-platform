# Maintain and package AI Platform Control

**English** · [Deutsch](de/releases.md) · [Français](fr/releases.md) · [Español](es/releases.md)

Use a Windows build environment with Visual Studio 2022 C++ Build Tools. From the repo root, run `py -B tools/pack.py --gameplay --test-release-mode` for a gameplay ZIP. Set `DCT_ROOT` to the game folder for a nondefault Steam library. The packer checks the pinned game executable and runs the native accounting tests. The DLL refuses unsupported executables. Without `--gameplay`, the local packer builds the older diagnostics variant.

Non-skipped main pushes and manual runs can publish the Windows gameplay ZIP as an experimental prerelease. Keep the tag and ZIP on the `PlatformProbe-v<version>` convention and the packaged manifest on the same version. Use `[skip ci]` for a docs-only commit that should not produce a new release. Do not publish a stable build until the [roadmap checks](roadmap.md) and moderator review are complete.
