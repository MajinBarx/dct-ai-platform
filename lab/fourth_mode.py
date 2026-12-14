"""Check the fourth-mode lab test against the game EXE and pack it. Changes nothing in the game.

python -B lab/fourth_mode.py <DataCenter Tycoon folder>
"""
import hashlib
import json
from pathlib import Path
import re
import struct
import sys
import zipfile

LAB = Path(__file__).resolve().parent
MOD = "FourthModeTest"
# Addresses of the changed bytes in docs/fourth-mode.md, in the order of limits.json.
EXPECTED = [0x4FB7F2B, 0x4FB806E, 0x4FA66A7, 0x4FC427E]


def sections(exe):
    pe = struct.unpack_from("<I", exe, 0x3C)[0]
    count, size = struct.unpack_from("<H", exe, pe + 6)[0], struct.unpack_from("<H", exe, pe + 20)[0]
    for i in range(count):
        _, rva, raw, offset = struct.unpack_from("<4I", exe, pe + 24 + size + 40 * i + 8)
        if struct.unpack_from("<I", exe, pe + 24 + size + 40 * i + 36)[0] & 0x20000000:
            yield rva, exe[offset:offset + raw]


def main():
    exe = next(Path(sys.argv[1]).glob("AITycoon/Binaries/Win64/*Shipping.exe")).read_bytes()
    code = list(sections(exe))
    patches = json.loads((LAB / MOD / "patches/limits.json").read_text(encoding="utf-8"))["patches"]
    assert len(patches) == len(EXPECTED)
    for patch, address in zip(patches, EXPECTED):
        pattern = b"".join(b"." if b == "??" else re.escape(bytes.fromhex(b)) for b in patch["find"].split())
        hits = [(rva + m.start(), data[m.start() + patch["offset"]])
                for rva, data in code for m in re.finditer(b"(?=" + pattern + b")", data, re.S)]
        assert len(hits) == 1, f"{patch['name']}: {len(hits)} matches"
        found, old = hits[0]
        assert found + patch["offset"] == address, f"{patch['name']}: found at {found:#x}"
        assert old == int(patch["expect"], 16) == 2 and int(patch["replace"], 16) == 3
        print(f"PASS {patch['name']} at {address:#x}")
    info = json.loads((LAB / MOD / "mod.json").read_text(encoding="utf-8"))
    out = LAB.parent / "dist" / f"{MOD}-v{info['version']}.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        for name in ("main.lua", "mod.json", "patches/limits.json"):
            entry = zipfile.ZipInfo(f"{MOD}/{name}", (1980, 1, 1, 0, 0, 0))
            archive.writestr(entry, (LAB / MOD / name).read_bytes(), zipfile.ZIP_DEFLATED)
    print(out.name, hashlib.sha256(out.read_bytes()).hexdigest())


if __name__ == "__main__":
    main()
