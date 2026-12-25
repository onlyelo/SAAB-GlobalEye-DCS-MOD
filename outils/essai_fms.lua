-- Essai hors jeu du clavier FMS (Systems/fms.lua par Systems/navigation.lua), avec les vraies balises du Caucase.
-- "G:/DCS World/bin/luae.exe" outils/essai_fms.lua
local S, P, fautes = "mod/Cockpit/Scripts/", {}, 0
LockOn_Options = {script_path = S}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
_ = function(s) return s end
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
function get_terrain_related_data(k) return k == "beacons" and "G:/DCS World/Mods/terrains/Caucasus/Beacons.lua" or nil end
function lo_to_geo_coords() return {lat = 42, lon = 42} end
function geo_to_lo_coords(lat, lon) return {x = (lat - 42) * 111120, z = (lon - 42) * 82000} end
function get_absolute_model_time() return 36000 end
local A = {x = -290000, z = 640000, cap = math.rad(70)}
function get_base_data() return {getSelfCoordinates = function() return A.x, 3000, A.z end, getHeading = function() return 2 * math.pi - A.cap end, getMagneticHeading = function() return A.cap - math.rad(5) end,
	getTrueAirSpeed = function() return 120 end, getBarometricAltitude = function() return 3000 end} end
local ROUTE = {{x = -290000, y = 640000, alt = 3000}, {x = -250000, y = 640000, alt = 3000, name = "Zugdidi"}, {x = -200000, y = 700000, alt = 6000, name = "Nord"}}
function get_mission_route() return ROUTE end
device_commands, devices, COMMANDES = {}, {}, {}
local vrai = dofile
dofile = function(f) if f:find("Systems/commun.lua") or f:find("^Scripts/") then return end return vrai(f) end
vrai(S.."Systems/navigation.lua")
local T = {MENU = 1, FPL = 2, LEGS = 3, DEP = 4, PERF = 5, VNAV = 6, NAVDATA = 7, MSG = 8, CLR = 9, EXEC = 10}
for i, l in ipairs({{11, "ABCDEFG"}, {18, "123"}, {21, "HIJKLMN"}, {28, "456"}, {31, "OPQRSTU"}, {38, "789"}, {41, "VWXYZ/ -0."}}) do for k = 1, #l[2] do T[l[2]:sub(k, k)] = l[1] + k - 1 end end
local n = 0
local function touche(t) n = n + 1 P["FMS_T"..(n % 16)] = nil get_param_handle("FMS_T"..(n % 16)):set(assert(T[t], t)) P.FMS_N:set(n) sur_temps(0.05) end
local function taper(s, t) for i = 1, #s do touche(s:sub(i, i)) end if t then touche(t) end end
local function voir(titre, attendu, valeur)
	local ok = type(attendu) == "number" and type(valeur) == "number" and math.abs(attendu - valeur) < 0.6 or attendu == valeur
	if not ok then fautes = fautes + 1 end
	print((ok and "ok    " or "FAUTE ")..titre.." : "..tostring(valeur)..(ok and "" or " (attendu "..tostring(attendu)..")"))
end
sur_temps(0.05)
voir("point au départ", "ZUGDIDI", P.NAV_NOM.v)
get_param_handle("MRQ2"):set(1) get_param_handle("MRQ2_X"):set(-280000) get_param_handle("MRQ2_Z"):set(660000) taper("MARK2", "EXEC") voir("point marqué à l'arrière", "MARK2", P.NAV_NOM.v) taper("DEL", "EXEC") P.MRQ2:set(0)
taper("KUTAISI", "EXEC") voir("direct terrain", "KUTAISI", P.NAV_NOM.v) voir("message", "DIRECT KUTAISI", P.FMS_MSG.v) voir("point inséré en 2", 2, P.NAV_ACTIF.v)
touche("CLR") touche("MSG") voir("MSG rappelle le dernier message", "DIRECT KUTAISI", P.FMS_MSG.v) touche("MSG") voir("MSG une seconde fois l'efface", " ", P.FMS_MSG.v) touche("MSG")
taper("8000") voir("saisie en chiffres reste un texte", "> 8000", P.FMS_SAISIE.v) touche("VNAV") voir("altitude du point", 8000, P.NAV_ALT_POINT.v)
taper("/090/25", "EXEC") voir("point relèvement/distance", 25, P.NAV_DIST.v) voir("relèvement", 90, P.NAV_RELEVEMENT.v) voir("nom", "PBD01", P.NAV_NOM.v)
taper("DEL", "EXEC") voir("suppression", "KUTAISI", P.NAV_NOM.v)
taper("N4210.50E04224.30", "EXEC") voir("coordonnées", "LL01", P.NAV_NOM.v)
taper("DEL", "EXEC") taper("NORD", "EXEC") voir("point déjà dans la route", "NORD", P.NAV_NOM.v) voir("pas ajouté deux fois", 4, P.NAV_ACTIF.v)
taper("N4299E04224", "EXEC") voir("minutes fausses", "FORMAT ERROR", P.FMS_MSG.v) for i = 1, 20 do touche("CLR") end voir("effacement", "> ", P.FMS_SAISIE.v)
taper("XYZT", "EXEC") voir("inconnu", "NOT IN DATABASE", P.FMS_MSG.v) for i = 1, 6 do touche("CLR") end
taper("KUTAISI", "DEP") voir("approche", "KUTAISI RW07", P.FMS_MSG.v) voir("point d'axe", "FA IKS", P.NAV_NOM.v)
A.x, A.z = -290000, 650000 taper("SENAKI", "LEGS") voir("ajout en fin", "SENAKI-KOL ADDED", P.FMS_MSG.v)
touche("NAVDATA") print("       terrain le plus proche : "..P.FMS_SAISIE.v.."  "..P.FMS_MSG.v) touche("NAVDATA") print("       suivant : "..P.FMS_SAISIE.v.."  "..P.FMS_MSG.v)
for i = 1, 30 do touche("CLR") end for i = 1, 12 do taper("DEL", "EXEC") end voir("route vidée", "NO WAYPOINT", P.FMS_MSG.v) voir("plus de point", 0, P.NAV_POINT.v)
touche("CLR") for i = 1, 5 do touche("CLR") end taper("BATUMI", "EXEC") voir("route recréée", "BATUMI", P.NAV_NOM.v)
-- ILS : choix automatique, puis fréquence réglée à la main sur NAV 1 ou NAV 2
local function attendre() for i = 1, 60 do sur_temps(0.05) end end
A.x, A.z, A.cap = -284887 - 12000 * math.cos(math.rad(74)), 683859 - 12000 * math.sin(math.rad(74)), math.rad(74) attendre()
voir("ILS automatique", 1, P.ILS_VU.v) voir("reçu par NAV 1", 1, P.ILS_POSTE.v) print("       "..P.ILS_INDICATIF.v.."  "..P.ILS_FREQ.v.." MHz")
local f = P.ILS_FREQ.v
get_param_handle("NAV1_MANUEL"):set(1) get_param_handle("NAV1_ACTIVE"):set(108.05) get_param_handle("NAV2_MANUEL"):set(1) get_param_handle("NAV2_ACTIVE"):set(108.05) attendre() voir("fréquence sans balise", 0, P.ILS_VU.v)
P.NAV2_ACTIVE:set(f) attendre() voir("réglé à la main sur NAV 2", 1, P.ILS_VU.v) voir("reçu par NAV 2", 2, P.ILS_POSTE.v)
P.NAV1_ACTIVE:set(f) attendre() voir("NAV 1 passe avant", 1, P.ILS_POSTE.v)
P.NAV1_MANUEL:set(0) P.NAV2_MANUEL:set(0) attendre() voir("retour en automatique", 1, P.ILS_VU.v)
print(fautes.." faute(s)")
