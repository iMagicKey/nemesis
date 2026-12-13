import ctypes as C,sys
lib=C.CDLL('liblua5.4.so.0'); L=C.c_void_p
lib.luaL_newstate.restype=L
lib.luaL_openlibs.argtypes=[L]
lib.luaL_loadfilex.argtypes=[L,C.c_char_p,C.c_char_p];lib.luaL_loadfilex.restype=C.c_int
lib.lua_pcallk.argtypes=[L,C.c_int,C.c_int,C.c_int,C.c_longlong,C.c_void_p];lib.lua_pcallk.restype=C.c_int
lib.lua_tolstring.argtypes=[L,C.c_int,C.c_void_p];lib.lua_tolstring.restype=C.c_char_p
lib.lua_close.argtypes=[L]
l=lib.luaL_newstate();lib.luaL_openlibs(l)
r=lib.luaL_loadfilex(l,sys.argv[1].encode(),None)
if not r:r=lib.lua_pcallk(l,0,-1,0,0,None)
if r: print(lib.lua_tolstring(l,-1,None).decode());sys.exit(1)
lib.lua_close(l)
