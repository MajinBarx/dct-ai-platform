"""Windows build for AI Platform Control."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

BUILD = "950cd3bcb7fbdc2b386cb50520d1d5ceff7217d7c99193322eac738c45de8140"


# The hosted runner has no Steam install. Pin the exact patch manifest
# verified locally against BUILD. The DLL checks the host hash at runtime.
SITES = "6ff50b1287f71806727f31a6b7551030fc41b1ccdf9533847944e7fde4294283"


def verify_sites(native):
    data = (native / "production.json").read_bytes()
    if hashlib.sha256(data).hexdigest() != SITES:
        raise ValueError("Production manifest differs from the verified build")
    if os.environ.get("GITHUB_ACTIONS") == "true" and not os.environ.get("DCT_ROOT"):
        return data
    folder = Path(os.environ.get("DCT_ROOT", "E:/Steam/steamapps/common/DataCenter Tycoon"))
    exe, = (folder / "AITycoon/Binaries/Win64").glob("*.exe")
    game = exe.read_bytes()
    if hashlib.sha256(game).hexdigest() != BUILD:
        raise ValueError("Only game build 27358307 is supported")
    items = json.loads(data)["patches"]
    for item, size in zip(items, (25, 62, 12, 12, 1, 1, 1, 1, 13, 53, 15, 1, 28, 1, 2, 39), strict=True):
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
