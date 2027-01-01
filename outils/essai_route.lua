-- Suivi de route hors jeu : Systems/navigation.lua fait voler un avion simple sur une route de trois branches (même loi que efm/src/pilote.h).
-- "G:/DCS World/bin/luae.exe" outils/essai_route.lua
local S, P, fautes, essais = "mod/Cockpit/Scripts/", nil, 0, 0
LockOn_Options = {script_path = S}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
_ = function(s) return s end
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) CONTROLE(n, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
function get_terrain_related_data() end
function lo_to_geo_coords(x, z) return {lat = 42 + x / 111120, lon = 42 + z / 82000} end
function geo_to_lo_coords(lat, lon) return {x = (lat - 42) * 111120, z = (lon - 42) * 82000} end
function get_absolute_model_time() return 36000 end
device_commands, devices, COMMANDES = {}, {}, {}
local A, V = {}, 200
function get_base_data() return {getSelfCoordinates = function() return A.x, 6000, A.z end, getHeading = function() return 2 * math.pi - math.rad(A.r) end, getMagneticHeading = function() return math.rad(A.r) end,
	getTrueAirSpeed = function() return V end, getBarometricAltitude = function() return 6000 end} end
local ROUTE
function get_mission_route() return ROUTE end
local vrai = dofile
dofile = function(f) if f:find("Systems/commun.lua") or f:find("^Scripts/") then return end return vrai(f) end
local function voir(titre, ok, dit) essais = essais + 1 if not ok then fautes = fautes + 1 end print((ok and "ok    " or "FAUTE ")..titre..(dit and " : "..dit or "")) end
local function ecart(a) return (a + 180) % 360 - 180 end
local function borne(v, m) return math.max(-m, math.min(m, v)) end
local gite
local function depart(route, x, z, r, v) P, ROUTE, A, V, gite = {}, route, {x = x, z = z, r = r}, v, 0 vrai(S.."Systems/navigation.lua") sur_temps(0.05) end
local function vole(duree, chaque)
	for _ = 1, duree / 0.05 do
		local axe, xtk = P.NAV_AXE.v, P.NAV_XTK.v
		local but = borne(ecart(axe - borne(xtk * 0.014 * 130 / V, 30) - A.r) * 1.1 * V / 130, 22)
		gite = gite + borne(but - gite, 3 * 0.05)
		A.r = (A.r + math.deg(9.81 * math.tan(math.rad(gite)) / V) * 0.05) % 360
		A.x, A.z = A.x + V * math.cos(math.rad(A.r)) * 0.05, A.z + V * math.sin(math.rad(A.r)) * 0.05
		sur_temps(0.05)
		if chaque and chaque() then return true end
	end
end
local function points(...) local t = {} for i, p in ipairs({...}) do t[i] = {x = p[1] * 1852, y = p[2] * 1852, alt = p[3] or 6000, name = "P"..i} end return t end
for _, v in ipairs({110, 200, 240}) do -- la ligne tourne de 90 puis 40 degrés
	depart(points({0, 0}, {40, 0}, {40, 40}, {70, 65.17}), 0, 0, 0, v) get_param_handle("S_FMA_LAT"):set("FMS")
	local pire, g, point, vus, pris = 0, 0, P.NAV_NOM.v, 0, nil
	vole(2200, function()
		if P.NAV_NOM.v ~= point then if point == "P2" then pris = 40 - A.x / 1852 end point = P.NAV_NOM.v vus = vus + 1 end
		if vus == 1 then pire = math.max(pire, A.x - 40 * 1852) end g = math.max(g, math.abs(gite)) return point == "P4" and P.NAV_DIST.v < 5
	end)
	voir(string.format("%d m/s : virage de 90 degrés pris %.1f NM avant, déborde de %.0f m, gîte %.0f", v, pris or -1, pire, g), pris and vus == 2 and pire < 400 and g <= 22.1 and math.abs(P.NAV_XTK.v) < 60, "écart final "..math.floor(P.NAV_XTK.v).." m")
end
depart(points({0, 0}, {60, 0}, {60, 60}), 15 * 1852, 6 * 1852, 0, 200) voir("cap choisi, loin de la route : la ligne est montrée", math.abs(P.NAV_XTK.v - 6 * 1852) < 60 and P.NAV_NOM.v == "P2")
get_param_handle("S_FMA_LAT"):set("FMS") sur_temps(0.05) sur_temps(0.05) voir("NAV engagé à 6 NM de la ligne : droit vers le point", P.NAV_XTK.v == 0 and math.abs(P.NAV_AXE.v - (360 - math.deg(math.atan2(6, 45)))) < 0.5)
vole(1200, function() return P.NAV_NOM.v == "P3" end) voir("puis la route reprend au point suivant", P.NAV_NOM.v == "P3" and P.NAV_XTK.v ~= 0) vole(300) voir("et la suit", math.abs(P.NAV_XTK.v) < 60, math.floor(P.NAV_XTK.v).." m")
depart(points({0, 0}, {60, 0}, {60, 60}), 15 * 1852, 0.4 * 1852, 0, 200) get_param_handle("S_FMA_LAT"):set("FMS") sur_temps(0.05) sur_temps(0.05) voir("NAV engagé près de la ligne : il la suit", math.abs(P.NAV_XTK.v - 0.4 * 1852) < 30)
print(essais.." essais, "..fautes.." faute(s)")
