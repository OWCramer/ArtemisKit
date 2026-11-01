# CLua

Lua 5.1.5 from https://www.lua.org/ftp/lua-5.1.5.tar.gz (SHA-256 2640fc56a795f29d28ef15e13c34a47e223960b0240e8cb0a82d9b0738695333), MIT licence (COPYRIGHT). Artemis games of the older generation are written against Lua 5.1 (e.g. `string.gfind`).

Local changes (each marked `Artemis (Shiori)` or with the lua.org bug reference in the source):
- `lua.c`, `luac.c` and `print.c` dropped; public headers moved to `include/`.
- `loslib.c`: `os.execute` returns -1 instead of calling `system()` (unavailable on iOS).
- `ldo.c`: CVE-2014-5461 fixed (`luaD_checkstack(L, p->maxstacksize + p->numparams)` in `luaD_precall`; lua.org bugs, 5.2.2 #6, which also affects 5.1).
- `ldo.c`: precompiled chunks (`\27Lua`) are refused in `f_parser`, so every load path (the C API, `load`, `loadstring`, `e:include`) takes source only. Lua 5.1 has no bytecode verifier.
- `lzio.c`, `lzio.h`: the reader isn't called again after it reported the end of input (lua.org bugs, 5.1.5 #2). Bug #1 (Makefile comments) doesn't apply: the Makefile isn't vendored.

`artemis_lua.c` is Shiori's bridge for the engine's `e` object. It opens a sandbox rather than `luaL_openlibs`: base without `dofile`/`loadfile`, table, string, math, `os` with only `clock`, `date`, `difftime`, `time` and the stubbed `execute`, a read-only `io` (`open`, `lines`, `close`) and `require` over the game's files. No `package` or `debug` (the error handler keeps `debug.traceback` in the registry).
