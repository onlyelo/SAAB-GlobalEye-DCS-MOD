-- Rend la brique réseau de DCS (lua-socket), ou nil et la raison.
local dossier = package.cpath:match("([^;]*bin%-mt)\\lua%-%?%.dll") or package.cpath:match("([^;]*bin)\\lua%-%?%.dll")
local ok, f = pcall(package.loadlib, tostring(dossier).."\\lua-socket.dll", "luaopen_socket_core")
if not ok or type(f) ~= "function" then return nil, "brique réseau introuvable" end
local bon, s = pcall(f)
if not bon or type(s) ~= "table" then return nil, "brique réseau refusée" end
return s
