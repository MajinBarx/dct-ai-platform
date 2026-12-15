"""Windows build for AI Platform Control."""
import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile

BUILD = "e03439e47add15c23a7c669fc22015b0c386bb529ee0ed950af2705296719101"


# The hosted runner has no Steam install. Pin the exact patch manifest
# verified locally against BUILD. The DLL checks the host hash at runtime.
SITES = "7f401ae8db7e3efb0bb8eedcbc021c73dd7e3c771f521f7bad92beef5e66da95"


def verify_lua_sites(root, items):
    """bridge.lua checks the loaded patch group against its own table. It must match."""
    text = (root / "gameplay/PlatformProbe/bridge.lua").read_text(encoding="utf-8")
    table = re.search(r"^local SITES=\{(.*)\}$", text, re.M)
    sites = [(int(s), int(o)) for s, o in re.findall(r"\{(\d+),(\d+)\}", table.group(1))] if table else []
    wanted = [(len(bytes.fromhex(i["expect"])), i["offset"]) for i in items]
    if sites != wanted:
        raise ValueError(f"SITES in bridge.lua {sites} differ from production.json {wanted}")


def verify_sites(native):
    data = (native / "production.json").read_bytes()
    verify_lua_sites(native.parent, json.loads(data)["patches"])
    if hashlib.sha256(data).hexdigest() != SITES:
        raise ValueError("Production manifest differs from the verified build")
    if os.environ.get("GITHUB_ACTIONS") == "true" and not os.environ.get("DCT_ROOT"):
        return data
    folder = Path(os.environ.get("DCT_ROOT", "E:/Steam/steamapps/common/DataCenter Tycoon"))
    exe, = (folder / "AITycoon/Binaries/Win64").glob("*.exe")
    game = exe.read_bytes()
    if hashlib.sha256(game).hexdigest() != BUILD:
        raise ValueError("Only game build 27393617 is supported")
    items = json.loads(data)["patches"]
    for item, size in zip(items, (25, 62, 12, 12, 1, 1, 1, 1, 13, 53, 15, 1, 28, 1, 2, 39, 1, 13), strict=True):
        found, expected = bytes.fromhex(item["find"]), bytes.fromhex(item["expect"])
        if (len(expected) != size or game.count(found) != 1 or item["replace"] != item["expect"] or
                found[item["offset"]:item["offset"] + size] != expected):
            raise ValueError("Production sites do not match the supported game")
    return data


def build(root):
    native = root / "native"
    data = verify_sites(native)
    locator = Path(os.environ["ProgramFiles(x86)"]) / "Microsoft Visual Studio/Installer/vswhere.exe"
    vs = Path(subprocess.check_output([str(locator), "-latest", "-products", "*", "-requires",
        "Microsoft.VisualStudio.Component.VC.Tools.x86.x64", "-property", "installationPath"], text=True).strip())
    vc = vs / "VC/Auxiliary/Build"
    version = (vc / "Microsoft.VCToolsVersion.default.txt").read_text().strip()
    tools = vs / "VC/Tools/MSVC" / version / "bin/Hostx86/x64"
    with tempfile.TemporaryDirectory(dir=root / "dist") as tmp:
        work = Path(tmp)
        # Some Build Tools layouts keep the 32-bit PDB support libraries
        # under Common7. Keep the compiler private to this build directory.
        for file in [*tools.glob("*.dll"), tools / "cl.exe", tools / "link.exe", tools / "ml64.exe"]:
            shutil.copyfile(file, work / file.name)
        for file in (vs / "Common7/IDE").glob("mspdb*.dll"):
            if not (work / file.name).exists():
                shutil.copyfile(file, work / file.name)
        shutil.copytree(tools / "1033", work / "1033")
        for name in ("production.cpp", "production.asm"):
            shutil.copyfile(native / name, work / name)
        commands = [f'call "{vc / "vcvarsx86_amd64.bat"}" >nul']
        for test in (True, False):
            flag = "/DACCOUNTING_TEST" if test else ""
            commands.extend([
                rf".\ml64.exe /nologo {flag} /c /Fosites.obj production.asm",
                rf".\cl.exe /nologo /c /O2 /EHsc /MT {flag} production.cpp",
                r".\link.exe /nologo /NODEFAULTLIB:oldnames.lib production.obj sites.obj " +
                ("/OUT:accounting.exe" if test else "/DLL /Brepro /OUT:platform.dll"),
            ])
            if test:
                commands.append(r".\accounting.exe")
        (work / "compile.cmd").write_text("@echo off\n" + "\n".join(c+" || exit /b 1" for c in commands))
        # An explicit path also works with NoDefaultCurrentDirectoryInExePath set.
        subprocess.run(["cmd.exe", "/d", "/c", r".\compile.cmd"], cwd=work, check=True)
        print(f"MSVC toolset {version}")
        return (work / "platform.dll").read_bytes(), data
