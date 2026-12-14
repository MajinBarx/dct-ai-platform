"""Load a packaged gameplay ZIP with the real ModKit, outside the game.

python -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit folder with dctmk and native>
Needs LUA_DLL (a 64-bit Lua 5.3 or 5.4 DLL). Nothing is patched; the DLL must refuse this process.
"""
import ctypes
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
from pack import MOD, approval

RUN = Path(__file__).with_name("run.py")


def check(work, name, files, expected, unexpected=()):
    mods = work / "DCTMods"
    for file in ("code_patches.txt", "dll_mods.txt"):
        (mods / file).write_text(files.get(file, ""), encoding="utf-8")
    subprocess.run([sys.executable, "-B", str(RUN), str(RUN.with_name("modkit.lua")).replace("\\", "/"),
                    (work / "Scripts").as_posix(), mods.as_posix()], check=True)
    text = (work / "result.txt").read_text(encoding="utf-8", errors="replace")
    for part in expected:
        assert part in text, f"{name}: missing {part!r}\n{text}"
    for part in unexpected:
        assert part not in text, f"{name}: unexpected {part!r}\n{text}"
    print("PASS", name)


def exports(dll):
    """The DLL functions themselves, called the way ModKit calls them."""
    lib = ctypes.CDLL(str(dll))

    def call(name, text=b""):
        function = getattr(lib, name)
        function.argtypes, function.restype = [ctypes.c_char_p], ctypes.c_char_p
        return function(text)
    assert call("ai_bind") is None, "a foreign program must be refused"
    assert call("ai_state") == b"0 0.000 0"
    assert call("ai_restore", b"1234.568 99") == b"" and call("ai_state") == b"0 1234.568 99"
    assert call("ai_restore", b"broken") is None and call("ai_restore", b"-1 0") is None
    assert call("ai_state") == b"0 1234.568 99"
    assert call("ai_share", b"0") == b"" and call("ai_share", b"100") == b""
    assert call("ai_share", b"101") is None and call("ai_share", b"") is None
    assert call("ai_reset") == b"" and call("ai_state") == b"0 0.000 0"
    print("PASS DLL functions")


def main():
    package, modkit = Path(sys.argv[1]), Path(sys.argv[2])
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        work = Path(folder)
        shutil.copytree(modkit, work / "Scripts")
        with zipfile.ZipFile(package) as archive:
            archive.extractall(work / "DCTMods")
        dll = work / "DCTMods" / MOD / "dll/platform.dll"
        line = approval(MOD, dll.read_bytes())
        check(work, "nothing approved", {}, [line, f"loaded {MOD}"], ["ERROR"])
        check(work, "only code patches", {"code_patches.txt": MOD}, [line, f"loaded {MOD}"], ["ERROR"])
        check(work, "both approved, not the game", {"code_patches.txt": MOD, "dll_mods.txt": line},
              ["dll/platform.dll loaded", "Unsupported executable", f"loaded {MOD}"], ["ERROR"])
        exports(dll)


if __name__ == "__main__":
    main()
