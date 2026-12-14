"""Run the offline Lua tests: python -B tests/run.py

Needs Lua 5.3 or 5.4, either the Python package lupa or a Lua DLL named in LUA_DLL.
"""
import ctypes
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
TESTS = [
    ("tests/panel.lua", "PlatformProbe"),
    ("tests/gameplay.lua",),
    ("tests/bridge.lua",),
    ("tests/reserve.lua",),
    ("tests/fourth_mode.lua",),
]


def run_lupa(script, args):
    from lupa.lua54 import LuaRuntime
    lua = LuaRuntime()
    lua.globals().arg = lua.table_from(args)
    lua.execute("local s=...; assert(loadfile(s))(table.unpack(arg))", script)


def run_dll(dll, script, args):
    lua = ctypes.CDLL(dll)
    state, text = ctypes.c_void_p, ctypes.c_char_p
    lua.luaL_newstate.restype = state
    lua.luaL_openlibs.argtypes = [state]
    lua.luaL_loadstring.argtypes = [state, text]
    lua.lua_pcallk.argtypes = [state, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_ssize_t, state]
    lua.lua_tolstring.argtypes, lua.lua_tolstring.restype = [state, ctypes.c_int, state], text
    vm = lua.luaL_newstate()
    lua.luaL_openlibs(vm)
    values = ",".join(f"[=[{a}]=]" for a in args)
    code = f"arg={{{values}}}; assert(loadfile('{script}'))(table.unpack(arg)); io.stdout:flush()"
    if lua.luaL_loadstring(vm, code.encode()) or lua.lua_pcallk(vm, 0, 0, 0, 0, None):
        sys.exit((lua.lua_tolstring(vm, -1, None) or b"unknown error").decode(errors="replace"))


def main():
    if len(sys.argv) > 1:
        script, args = sys.argv[1], sys.argv[2:]
        if dll := os.environ.get("LUA_DLL"):
            run_dll(dll, script, args)
        else:
            run_lupa(script, args)
        return
    failed = [t[0] for t in TESTS if subprocess.run([sys.executable, "-B", __file__, *t], cwd=ROOT).returncode]
    sys.exit(f"Failed: {', '.join(failed)}" if failed else print(f"{len(TESTS)} Lua tests passed"))


if __name__ == "__main__":
    main()
