-- Carte du relief hors du jeu, sur un relief inventé : écrit les images dans un fichier d'état pour outils/notice_ecrans.mjs, et mesure le temps de calcul.
-- "/g/DCS World/bin/luae.exe" outils/relief/apercu.lua <sortie.txt> [altitude m] [portée NM] [fond 3 ou 4] [cap]
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P = {}
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
local floor = math.floor
local function alea(i, j) local s = math.sin(i * 127.1 + j * 311.7) * 43758.5453 return s - floor(s) end
local function bruit(x, y)
	local i, j = floor(x), floor(y) local u, v = x - i, y - j u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
	return (alea(i, j) * (1 - u) + alea(i + 1, j) * u) * (1 - v) + (alea(i, j + 1) * (1 - u) + alea(i + 1, j + 1) * u) * v
end
local function haut(x, z)
	local a, t = 0, 1
	for k = 0, 6 do local f = 2 ^ k / 26000 a = a + (1 - math.abs(2 * bruit(x * f + 7 * k + 90, z * f + 3 * k + 40) - 1)) ^ 2 * t t = t * 0.48 end
	local chaine = math.exp(-((z - x * 0.25 - 14000) / 26000) ^ 2)
	return a * (300 + 2100 * chaine) - 420 + (z + 30000) * 0.006
end
local lus = 0
package.loaded.terrain = {GetHeight = function(x, z) lus = lus + 1 return math.max(0, haut(x, z)) end, GetSurfaceType = function(x, z) return haut(x, z) <= 0 and "sea" or "land" end}
local alt, portee, fond, cap = tonumber(arg[2]) or 1800, tonumber(arg[3]) or 40, tonumber(arg[4]) or 3, math.rad(tonumber(arg[5]) or 20)
local X = 0
function get_base_data() return {getSelfCoordinates = function() return X, alt, 0 end, getHeading = function() return -cap end} end
dofile("mod/Cockpit/Scripts/Ecrans/reglages_navigation.lua")
local pas = dofile("mod/Cockpit/Scripts/Systems/relief_carte.lua")
get_param_handle("NAV_PORTEE"):set(portee) get_param_handle("NAV_FOND"):set(fond)
local pire, total, n = 0, 0, 0
local function tours(nb, a, b) pire, total, n = 0, 0, 0 for _ = 1, nb do X = X + 5 local d = os.clock() pas(0.025, a, b) d = os.clock() - d pire, total, n = math.max(pire, d), total + d, n + 1 end return total / n * 1000, pire * 1000 end
tours(200, true, false) print(string.format("à plat, entretien : %.2f ms par pas, pire %.1f", tours(200, true, false)))
tours(200, false, true) print(string.format("perspective : %.2f ms par pas, pire %.1f", tours(400, false, true)))
tours(300, true, true) print(string.format("les deux : %.2f ms par pas, pire %.1f", tours(200, true, true))) print(lus.." hauteurs lues")
local f = io.open(arg[1], "w")
for k, p in pairs(P) do if k:find("^RC") or k == "NAV_FOND" then f:write(k, "\t", tostring(p.v), "\n") end end
f:write("NAV_PORTEE\t", portee, "\nNAV_PORTEE_DEMI\t", portee / 2, "\n") f:close()
