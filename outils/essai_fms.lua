-- Essai hors jeu du clavier FMS (Systems/fms.lua par Systems/navigation.lua), avec les vraies balises du Caucase.
-- "G:/DCS World/bin/luae.exe" outils/essai_fms.lua            (« images » en plus : écrit les états des pages pour outils/ecrans/fms.mjs)
local S, P, fautes = "mod/Cockpit/Scripts/", {}, 0
LockOn_Options = {script_path = S}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
_ = function(s) return s end
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) CONTROLE(n, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
function get_terrain_related_data(k) return k == "beacons" and "G:/DCS World/Mods/terrains/Caucasus/Beacons.lua" or nil end
function lo_to_geo_coords(x, z) return {lat = 42 + (x + 290000) / 111120, lon = 42 + (z - 640000) / 82000} end
function geo_to_lo_coords(lat, lon) return {x = (lat - 42) * 111120 - 290000, z = (lon - 42) * 82000 + 640000} end
function get_absolute_model_time() return 36000 end
local A = {x = -290000, z = 640000, cap = math.rad(70)}
function get_base_data() return {getSelfCoordinates = function() return A.x, 3000, A.z end, getHeading = function() return 2 * math.pi - A.cap end, getMagneticHeading = function() return A.cap - math.rad(5) end,
	getTrueAirSpeed = function() return 120 end, getBarometricAltitude = function() return 3000 end} end
local ROUTE = {{x = -290000, y = 640000, alt = 3000}, {x = -250000, y = 640000, alt = 3000, name = "Zugdidi"}, {x = -200000, y = 700000, alt = 6000, name = "Nord"}}
local IMAGES = arg and arg[1] == "images"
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
taper("N4299E04224", "EXEC") voir("minutes fausses", "MINUTES MUST BE BELOW 60", P.FMS_MSG.v) for i = 1, 20 do touche("CLR") end voir("effacement", "> ", P.FMS_SAISIE.v)
taper("XYZT", "EXEC") voir("inconnu", "UNKNOWN: EXEC AGAIN TO CREATE", P.FMS_MSG.v) for i = 1, 6 do touche("CLR") end
taper("KUTAISI", "DEP") voir("approche au bout du plan de vol", "KUTAISI RW07 AFTER ROUTE", P.FMS_MSG.v) voir("point suivi gardé", "NORD", P.NAV_NOM.v)
A.x, A.z = -290000, 650000 taper("SENAKI", "LEGS") voir("ajout en fin", "SENAKI-KOL ADDED", P.FMS_MSG.v)
touche("NAVDATA") print("       terrain le plus proche : "..P.FMS_SAISIE.v.."  "..P.FMS_MSG.v) touche("NAVDATA") print("       suivant : "..P.FMS_SAISIE.v.."  "..P.FMS_MSG.v)
for i = 1, 30 do touche("CLR") end for i = 1, 12 do taper("DEL", "EXEC") end voir("route vidée", "NO WAYPOINT IN THE ROUTE", P.FMS_MSG.v) voir("plus de point", 0, P.NAV_POINT.v)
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

-- ------------------------------------------------ coordonnées : points connus, puis aller et retour
print("-- coordonnées")
local C = vrai(S.."Systems/fms_coord.lua")
local function mgrs(lat, lon) return (C.ecrire_mgrs(lat, lon)) end
-- valeurs publiées (Wikipédia, articles UTM et United States National Grid)
do
	local z, e, n = C.vers_utm(43 + 38 / 60 + 33.24 / 3600, -(79 + 23 / 60 + 13.7 / 3600)) voir("tour CN, Toronto", "17 630084 4833438", string.format("%d %d %d", z, math.floor(e), math.floor(n)))
	z, e, n = C.vers_utm(38.88980, -77.03654) print(string.format("       Jefferson Pier : %s (publié 18S UJ 23371 06519)", mgrs(38.88980, -77.03654))) voir("Jefferson Pier à 1,5 m", true, math.abs(e - 323371) < 1.5 and math.abs(n - 4306519) < 1.5)
end
voir("équateur, longitude 0", "31N AA 66021 00000", mgrs(0, 0))
do local _, _, n = C.vers_utm(89.9999999, 3, 31) voir("quart de méridien WGS84 (10001965,7 m x 0,9996)", 9997964.9, n) end
for _, q in ipairs({{60.39, 5.32, 32, "Bergen"}, {60, 2.9, 31, "mer du Nord"}, {64.1, 5, 31, "au nord de la bande V"}, {78.22, 15.6, 33, "Longyearbyen"}, {78.9, 8.9, 31, "Svalbard ouest"}, {79, 21, 35, "Svalbard est"}, {74, 34, 37, "bande X, 34 E"}, {68.4, 17.4, 33, "Narvik"}, {-51.7, -57.8, 21, "Malouines"}}) do voir("zone "..q[4], q[3], C.zone(q[1], q[2])) end
-- autre formule, indépendante (développement de Redfearn), pour comparer
local function redfearn(lat, lon, zone)
	local a, f, k = 6378137, 1 / 298.257223563, 0.9996
	local e2 = f * (2 - f) local ep = e2 / (1 - e2) local p, l = math.rad(lat), math.rad(lon - (zone * 6 - 183))
	local n, t, c, A = a / math.sqrt(1 - e2 * math.sin(p) ^ 2), math.tan(p) ^ 2, ep * math.cos(p) ^ 2, l * math.cos(p)
	local m = a * ((1 - e2 / 4 - 3 * e2 ^ 2 / 64 - 5 * e2 ^ 3 / 256) * p - (3 * e2 / 8 + 3 * e2 ^ 2 / 32 + 45 * e2 ^ 3 / 1024) * math.sin(2 * p) + (15 * e2 ^ 2 / 256 + 45 * e2 ^ 3 / 1024) * math.sin(4 * p) - 35 * e2 ^ 3 / 3072 * math.sin(6 * p))
	return 500000 + k * n * (A + (1 - t + c) * A ^ 3 / 6 + (5 - 18 * t + t * t + 72 * c - 58 * ep) * A ^ 5 / 120), k * (m + n * math.tan(p) * (A * A / 2 + (5 - t + 9 * c + 4 * c * c) * A ^ 4 / 24 + (61 - 58 * t + t * t + 600 * c - 330 * ep) * A ^ 6 / 720))
end
do
	local pire, retour, faux, dm, n = 0, 0, 0, 0, 0
	for lat = -79.7, 83.9, 0.73 do for lon = -179.9, 179.9, 1.37 do
		local z, e, nord = C.vers_utm(lat, lon)
		if math.abs(lon - (z * 6 - 183)) <= 3 then local e2, n2 = redfearn(lat, lon, z) pire = math.max(pire, math.abs(e - e2), math.abs(nord - n2)) end
		local m = mgrs(lat, lon)
		for _, s in ipairs({m, (m:gsub(" ", ""))}) do
			local p, err = C.lire_mgrs(s)
			if not p then faux = faux + 1 if faux < 5 then print("       refusé", s, lat, lon, err) end else retour = math.max(retour, math.abs(p.lat - lat) * 111120, math.abs(p.lon - lon) * 111120 * math.cos(math.rad(lat))) end
		end
		local a, b = C.lire_lat(C.ecrire_lat(lat)), C.lire_lon(C.ecrire_lon(lon))
		dm = math.max(dm, math.abs(a - lat) * 60, math.abs(b - lon) * 60) n = n + 1
	end end
	print(string.format("       %d positions : écart entre les deux formules %.3f m, aller-retour MGRS %.2f m, degrés-minutes %.4f minute", n, pire, retour, dm))
	voir("toutes les positions relues", 0, faux) voir("formules d'accord à 5 cm", true, pire < 0.05) voir("aller-retour MGRS à 0,8 m", true, retour < 0.8) voir("aller-retour degrés-minutes", true, dm < 0.0051)
end
local function ecart(s, lat, lon) local p, e = C.lire_tout(s) return p and math.abs(p.lat - lat) < 1e-4 and math.abs(p.lon - lon) < 1e-4 and "bon" or e or "faux" end
for _, s in ipairs({"N4210.50E04224.30", "N4210.5E4224.3", "N42 10.50 E042 24.30", "N 42 10.5 E 42 24.3", "N42-10.5E042-24.3"}) do voir("lu : "..s, "bon", ecart(s, 42.175, 42.405)) end
voir("sud et ouest", "bon", ecart("S51 41.50 W057 46.00", -51.69166667, -57.76666667))
local g = C.lire_mgrs("38T KM 62345 67890") local tete = C.ecrire_mgrs(g.lat, g.lon) voir("exemple affiché", "38T KM 62345 67890", tete)
for d, a in pairs({["6 6"] = "60000 60000", ["62 67"] = "62000 67000", ["623 678"] = "62300 67800", ["6234 6789"] = "62340 67890"}) do local p = C.lire_mgrs("38TKM"..d) voir("MGRS à "..(#d - 1).." chiffres", "38T KM "..a, mgrs(p.lat, p.lon)) end
for s, m in pairs({["KM 123 456"] = "ZONE NUMBER FIRST: 38T", ["99T KM 12 34"] = "ZONE IS 1 TO 60, E.G. 38T", ["38"] = "ADD ZONE LETTER: 38T", ["38I KM 12 34"] = "ZONE LETTER I NOT VALID (C TO X)", ["32X KM 12 34"] = "ZONE 32X DOES NOT EXIST", ["38T"] = "ADD 2 SQUARE LETTERS: 38T KM", ["38T AM 12 34"] = "SQUARE AM NOT IN ZONE 38T", ["38T KA 12 34"] = "SQUARE KA NOT IN ZONE 38T",
	["38T KM"] = "ADD DIGITS: KM 62345 67890", ["38T KM 123"] = "SAME NUMBER OF DIGITS E AND N", ["38T KM 1234 567890"] = "SAME NUMBER OF DIGITS E AND N", ["38T KM 123456 789012"] = "10 DIGITS MAXIMUM", ["38T KM 12A4"] = "ONLY DIGITS AFTER KM"}) do local p, e = C.lire_mgrs(s) voir("refusé : "..s, m, p and "accepté" or e) end
for s, m in pairs({["42 10.50"] = "START WITH N OR S: N 42 10.50", ["N 42"] = "ADD MINUTES: N 42 10.50", ["N 42 10 30"] = "NO SECONDS, USE DECIMALS: N 42 10.50", ["N 42 75.0"] = "MINUTES MUST BE BELOW 60", ["N 95 10.0"] = "DEGREES: 90 MAXIMUM", ["N421050"] = "ADD THE DECIMAL POINT: N 42 10.50"}) do local v, e = C.lire_lat(s) voir("refusé : "..s, m, v and "accepté" or e) end

-- ------------------------------------------------ page FLIGHT PLAN : ligne choisie, actions, formulaire
print("-- formulaire")
local function etat(nom, ...) -- garde l'état des pages pour en faire des images (outils/ecrans/fms.mjs)
	if not IMAGES then return end
	local f = assert(io.open("efm/build/etats/fms_"..nom..".txt", "w"))
	for k, h in pairs(P) do if k:find("^FMS_") or k:find("^FPL_") or k:find("^NAV_") or k:find("^ILS_") or k == "E_ILS" or k == "PAGE_BAS" then f:write(k, "\t", tostring(h.v), "\n") end end
	f:close()
end
local function cran(k) P.NAV_ACTIF_VOULU:set(k) sur_temps(0.05) end
local function noms() local l = {} for i = 1, 14 do if P["FPL_"..i].v > 0 then l[#l + 1] = P["FPL_NOM"..i].v end end return table.concat(l, " ") end
local function texte_sain() for k, h in pairs(P) do if (k:find("^FMS_V_") or k == "FMS_TITRE" or k == "FMS_ERREUR" or k == "FMS_SAISIE" or k == "FMS_MSG" or k == "FPL_POS" or k == "FPL_RANG" or k:find("^FPL_NOM") or k == "NAV_LAT" or k == "NAV_LON" or k == "NAV_NOM") and (type(h.v) ~= "string" or h.v == "" or #h.v > 39) then voir("texte sain "..k, "texte de 1 à 39 lettres", h.v) end end end
A.x, A.z = -290000, 640000
P.PAGE_BAS:set(17) for i = 1, 25 do touche("CLR") end for i = 1, 12 do taper("DEL", "EXEC") end touche("MSG")
voir("route vide", 0, P.NAV_ACTIF.v) etat("vide")
touche("EXEC") voir("EXEC sur une route vide : formulaire", 2, P.FMS_VUE.v) etat("formulaire")
touche("EXEC") voir("nom vide", "TYPE A NAME, E.G. ALPHA", P.FMS_ERREUR.v)
taper("8TH", "EXEC") voir("nom qui commence par un chiffre", "NAME MUST START WITH A LETTER", P.FMS_ERREUR.v) voir("la saisie reste", "> 8TH", P.FMS_V_NOM.v) texte_sain()
for i = 1, 3 do touche("CLR") end taper("ALPHA", "EXEC") voir("case suivante : LAT", 2, P.FMS_CASE.v)
taper("42", "EXEC") voir("lettre oubliée", "START WITH N OR S: N 42 10.50", P.FMS_ERREUR.v) voir("chiffres seuls : reste un texte", "> 42", P.FMS_V_LAT.v)
touche("CLR") touche("CLR") taper("N 42 75.0", "EXEC") etat("erreur") voir("minutes fausses", "MINUTES MUST BE BELOW 60", P.FMS_ERREUR.v) voir("rien de perdu", "> N 42 75.0", P.FMS_V_LAT.v)
for i = 1, 4 do touche("CLR") end taper("10.5", "EXEC") voir("corrigé : LON", 3, P.FMS_CASE.v) voir("latitude remise au propre", "N42 10.50", P.FMS_V_LAT.v)
touche("CLR") voir("CLR sur une case vide : revient", 2, P.FMS_CASE.v) voir("sans rien perdre", "> N42 10.50", P.FMS_V_LAT.v) touche("EXEC")
taper("E 42 24.30", "EXEC") voir("zéro de tête facultatif", "E042 24.30", P.FMS_V_LON.v) voir("case ALT", 5, P.FMS_CASE.v)
taper("99999", "EXEC") voir("altitude trop haute", "51000 FT MAXIMUM", P.FMS_ERREUR.v) for i = 1, 5 do touche("CLR") end
touche("EXEC") voir("enregistré sans altitude", "ALPHA", P.NAV_NOM.v) voir("retour à la liste", 0, P.FMS_VUE.v) voir("altitude absente", -99999, P.FPL_ALT1.v) voir("VNAV : rien à suivre", 0, P.NAV_VNAV_OK.v) voir("message", "ALPHA ADDED", P.FMS_MSG.v)
voir("position", "ALPHA   N42 10.50  E042 24.30", P.FPL_POS.v)
-- MGRS, en fin de route, puis insertion avant et après
touche("LEGS") taper("BRAVO", "EXEC") touche("NAVDATA") voir("NAV DATA : case MGRS", 4, P.FMS_CASE.v)
taper("38T KM 123", "EXEC") voir("erreur MGRS", "SAME NUMBER OF DIGITS E AND N", P.FMS_ERREUR.v) etat("mgrs_erreur")
for i = 1, 3 do touche("CLR") end taper("62345 67890") etat("mgrs") touche("EXEC") voir("relu", "38T KM 62345 67890", P.FMS_V_MGRS.v)
touche("NAVDATA") voir("converti en latitude", "N", P.FMS_V_LAT.v:sub(1, 1)) voir("reste sur ALT", 5, P.FMS_CASE.v) touche("NAVDATA") voir("et retour sans perte", "38T KM 62345 67890", P.FMS_V_MGRS.v)
taper("FL180", "EXEC") voir("deux points", "ALPHA BRAVO", noms()) voir("FL180", 18000, P.FPL_ALT2.v) voir("position en MGRS", "BRAVO   38T KM 62345 67890", P.FPL_POS.v) voir("avion en MGRS", "38T", P.NAV_LAT.v:sub(1, 3)) texte_sain()
voir("VNAV : le point sans altitude est sauté", 18000, P.NAV_VNAV_ALT.v)
voir("VNAV : distance le long de la route", true, P.NAV_VNAV_OK.v == 1 and P.NAV_VNAV_DIST.v > 0)
touche("NAVDATA") for i = 1, 25 do touche("CLR") end
-- ligne choisie : ALPHA reste suivi
voir("le nouveau point est choisi", 2, P.FPL_SEL.v) cran(-1) voir("ligne choisie", 1, P.FPL_SEL.v) voir("le point suivi n'a pas changé", 1, P.NAV_ACTIF.v)
touche("EXEC") voir("menu des actions", 1, P.FMS_VUE.v) etat("actions") touche("2") voir("titre", "NEW WAYPOINT BEFORE ALPHA", P.FMS_TITRE.v)
taper("KUTAISI", "EXEC") voir("nom connu : position proposée", 1, P.FMS_NEUF.v) touche("EXEC") voir("gardée", 5, P.FMS_CASE.v) taper("5000", "EXEC")
voir("inséré avant", "KUTAISI ALPHA BRAVO", noms()) voir("suit toujours ALPHA", "ALPHA", P.NAV_NOM.v) voir("message", "KUTAISI ADDED, STILL TO ALPHA", P.FMS_MSG.v) voir("va tout droit", 0, P.NAV_XTK.v)
touche("EXEC") touche("4") etat("effacer") touche("CLR") voir("CLR : pas effacé", "KUTAISI ALPHA BRAVO", noms())
touche("EXEC") cran(1) cran(1) cran(1) voir("PAGE NEXT dans le menu", 4, P.FMS_CHOIX.v) touche("EXEC") touche("EXEC") voir("effacé avant le point suivi", "ALPHA BRAVO", noms()) voir("suit toujours ALPHA", "ALPHA", P.NAV_NOM.v) voir("numéro décalé", 1, P.NAV_ACTIF.v)
touche("EXEC") touche("1") taper("CHARLIE", "EXEC") taper("38TKM8060", "EXEC") touche("EXEC") voir("inséré après", "ALPHA CHARLIE BRAVO", noms()) voir("MGRS à 4 chiffres", "CHARLIE   38T KM 80000 60000", P.FPL_POS.v)
-- modification
touche("EXEC") touche("3") voir("titre", "EDIT CHARLIE", P.FMS_TITRE.v) voir("valeur proposée", 1, P.FMS_NEUF.v) etat("modifier")
touche("EXEC") touche("EXEC") taper("9000", "EXEC") voir("altitude modifiée seule", 9000, P.FPL_ALT2.v) voir("position intacte", "CHARLIE   38T KM 80000 60000", P.FPL_POS.v)
touche("EXEC") touche("3") taper("CARLO", "EXEC") touche("EXEC") touche("CLR") touche("EXEC") voir("renommé, altitude enlevée", "ALPHA CARLO BRAVO", noms()) voir("plus d'altitude", -99999, P.FPL_ALT2.v)
touche("EXEC") touche("3") taper("ALPHA", "EXEC") voir("nom déjà pris", "NAME ALREADY USED ON LINE 1", P.FMS_ERREUR.v) touche("FPL") voir("FPL abandonne", "ALPHA CARLO BRAVO", noms()) voir("message", "CANCELLED", P.FMS_MSG.v)
taper("7000", "VNAV") voir("VNAV sur la ligne choisie", 7000, P.FPL_ALT2.v) taper("0", "VNAV") voir("0 : plus d'altitude", "CARLO NO ALTITUDE", P.FMS_MSG.v)
touche("EXEC") touche("5") voir("DIRECT TO", "CARLO", P.NAV_NOM.v)
touche("EXEC") touche("9") voir("format changé", 0, P.FMS_FORMAT.v) voir("position en degrés", "N", P.NAV_LAT.v:sub(1, 1))
-- monter et descendre une ligne, suivre la route
taper("CARLO", "EXEC") voir("route de départ", "ALPHA CARLO BRAVO", noms()) voir("point suivi", "CARLO", P.NAV_NOM.v) cran(1) voir("ligne BRAVO", 3, P.FPL_SEL.v)
touche("EXEC") touche("7") voir("MOVE UP", "ALPHA BRAVO CARLO", noms()) voir("message", "BRAVO MOVED UP", P.FMS_MSG.v) voir("suit toujours CARLO", "CARLO", P.NAV_NOM.v) voir("menu resté ouvert", 1, P.FMS_VUE.v) voir("la ligne suit", 2, P.FPL_SEL.v) voir("sans crochet", 0, P.NAV_XTK.v) etat("deplacer")
touche("EXEC") voir("EXEC : encore un rang", "BRAVO ALPHA CARLO", noms()) touche("EXEC") voir("butée en haut", "BRAVO IS ALREADY FIRST", P.FMS_MSG.v)
touche("8") touche("8") voir("MOVE DOWN deux fois", "ALPHA CARLO BRAVO", noms()) touche("8") voir("butée en bas", "BRAVO IS ALREADY LAST", P.FMS_MSG.v) voir("CARLO", "CARLO", P.NAV_NOM.v) voir("son numéro", 2, P.NAV_ACTIF.v) touche("CLR") voir("CLR ferme", 0, P.FMS_VUE.v)
do -- avion 20 km à droite du début de la branche ALPHA - CARLO
	local ax, az = A.x, A.z
	local function ici(nom) for i = 1, 40 do if get_param_handle("EOP_RTE"..i.."_NOM"):get() == nom then return {x = P["EOP_RTE"..i.."_X"].v, z = P["EOP_RTE"..i.."_Z"].v} end end end
	local q, w = ici("ALPHA"), ici("CARLO")
	local l = math.sqrt((w.x - q.x) ^ 2 + (w.z - q.z) ^ 2) local ux, uz = (w.x - q.x) / l, (w.z - q.z) / l
	A.x, A.z = q.x + ux * l * 0.3 - uz * 20000, q.z + uz * l * 0.3 + ux * 20000 sur_temps(0.05)
	touche("EXEC") touche("6") voir("FOLLOW ROUTE", "BRAVO", P.NAV_NOM.v) voir("NAV à engager soi-même", "PRESS NAV", P.FMS_MSG.v:sub(-9))
	cran(-1) touche("EXEC") cran(1) cran(1) cran(1) cran(1) cran(1) voir("choix 6", 6, P.FMS_CHOIX.v) touche("EXEC") voir("vers CARLO par la branche", "ROUTE TO CARLO: PRESS NAV", P.FMS_MSG.v) voir("axe de la branche", math.deg(math.atan2(uz, ux)) % 360, P.NAV_AXE.v) voir("écart à droite, km", 20, P.NAV_XTK.v / 1000)
	get_param_handle("S_FMA_LAT"):set("FMS") cran(0) touche("EXEC") touche("6") voir("NAV déjà engagé", "ROUTE TO CARLO", P.FMS_MSG.v) P.S_FMA_LAT:set("HDG")
	A.x, A.z = w.x + ux * 9000, w.z + uz * 9000 touche("EXEC") sur_temps(0.05) voir("dépassé par le travers : point suivant", "BRAVO", P.NAV_NOM.v) touche("CLR")
	cran(-1) touche("EXEC") touche("6") voir("branche derrière : tout droit", "DIRECT CARLO, THEN ROUTE: PRESS NAV", P.FMS_MSG.v) voir("va à CARLO", "CARLO", P.NAV_NOM.v) voir("écart nul", 0, P.NAV_XTK.v)
	A.x, A.z = ax, az sur_temps(0.05)
end
-- nom inconnu : second appui
taper("DELTA", "EXEC") voir("nom inconnu", "UNKNOWN: EXEC AGAIN TO CREATE", P.FMS_MSG.v) etat("inconnu") touche("EXEC") voir("formulaire ouvert, nom déjà rempli", "DELTA", P.FMS_V_NOM.v) voir("case LAT", 2, P.FMS_CASE.v)
taper("N42 30.00 E042 10.00", "EXEC") voir("position entière dans une case", 5, P.FMS_CASE.v) taper("12000", "EXEC") voir("on y va", "DELTA", P.NAV_NOM.v)
P.PAGE_BAS:set(0) sur_temps(0.05) taper("ECHO", "LEGS") touche("LEGS") voir("depuis la carte : la page s'ouvre", 17, P.PAGE_BAS.v) voir("fin de route", "NEW WAYPOINT AT END OF ROUTE", P.FMS_TITRE.v)
touche("MENU") voir("MENU : la carte, sans perdre le formulaire", 2, P.FMS_VUE.v) taper("N42 40.00 E042 00.00", "EXEC") touche("EXEC") voir("ajouté à la fin", "ALPHA DELTA CARLO BRAVO ECHO", noms())
-- longue route
for i = 1, 18 do taper(string.format("N43%02d.00E042%02d.00", i, i * 3), "LEGS") end
voir("23 points : la liste montre le début", "LINES 1-14 OF 23", P.FPL_RANG.v) for i = 1, 14 do cran(1) end voir("elle défile avec la ligne", "LINES 10-23 OF 23", P.FPL_RANG.v) voir("ligne choisie visible", true, P.FPL_SEL.v >= 1 and P.FPL_SEL.v <= 14) voir("point suivi inchangé", "DELTA", P.NAV_NOM.v) etat("longue") texte_sain()
P.PAGE_BAS:set(0) sur_temps(0.05) cran(1) voir("hors de la page : point suivant, comme avant", "CARLO", P.NAV_NOM.v)
P.PAGE_BAS:set(17) sur_temps(0.05) voir("ligne choisie revenue au point suivi", 3, P.FPL_SEL.v) etat("plan")
-- un point passé tout seul pendant le vol ne dérange pas la suite
cran(-1) touche("EXEC") touche("4") touche("EXEC") voir("effacer avant le point suivi", "CARLO", P.NAV_NOM.v)
taper("KTX/090/25", "EXEC") voir("point de départ inconnu", "KTX UNKNOWN: CHECK THE NAME", P.FMS_MSG.v) for i = 1, 12 do touche("CLR") end taper("KTS/90", "EXEC") voir("barre mal placée", "USE NAME/HEADING/NM: KTS/090/25", P.FMS_MSG.v) for i = 1, 12 do touche("CLR") end
taper("38TKM6234567890", "EXEC") voir("MGRS en saisie rapide", "LL", P.NAV_NOM.v:sub(1, 2))
taper("KUTAISI", "DEP") voir("piste : 50 ft au seuil, pas le sol", true, P.NAV_VNAV_OK.v == 1) etat("approche") texte_sain()

-- ------------------------------------------------ ILS et TACAN choisis dans les listes, sur les quatre cartes installées
print("-- ILS et TACAN")
local CARTE_JEU = "Caucasus"
function get_terrain_related_data(k) return k == "beacons" and "G:/DCS World/Mods/terrains/"..CARTE_JEU.."/beacons.lua" or nil end
local vrai_temps
local function radio_obeit() -- ce que fait Systems/radio.lua
	local f = get_param_handle("NAV1_DEMANDE").v
	if f ~= 0 then get_param_handle("NAV1_MANUEL"):set(f > 0 and 1 or 0) if f > 0 then get_param_handle("NAV1_ACTIVE"):set(f) end P.NAV1_DEMANDE:set(0) end
end
local function carte(nom, terrain, x, z, cap)
	CARTE_JEU = nom
	for k in pairs(P) do P[k] = nil end
	package.loaded.terrain, package.preload.terrain = nil, terrain and function() return terrain end or nil
	A.x, A.z, A.cap, n = x, z, math.rad(cap), 0
	vrai(S.."Systems/navigation.lua")
	vrai_temps = sur_temps
	function sur_temps(dt) vrai_temps(dt) radio_obeit() end
	for _, k in ipairs({"S_FMA_LAT", "S_FMA_VER", "S_FMA_LAT_ARME"}) do get_param_handle(k):set(" ") end
	sur_temps(0.05)
end
local function lignes() local t = {} for i = 1, 10 do if P["FMS_L_VU"..i].v > 0 then t[#t + 1] = P["FMS_L_A"..i].v.." | "..P["FMS_L_B"..i].v.." | "..P["FMS_L_C"..i].v..string.format(" | %.0f | %.0f", P["FMS_L_D"..i].v, P["FMS_L_E"..i].v) end end return t end
local function sain() texte_sain() for k, h in pairs(P) do if (k:find("^FMS_L_[ABC]%d") or k:find("^FMS_E_[TRS]") and k ~= "FMS_E_SENS" or k == "FMS_L_TITRE" or k == "FMS_L_AIDE" or k == "FMS_L_RANG") and (type(h.v) ~= "string" or h.v == "" or #h.v > 39) then voir("texte sain "..k, "texte de 1 à 39 lettres", h.v) end end end
local function voir_lignes(titre) print("       "..titre) for _, t in ipairs(lignes()) do print("         "..t) end sain() end
-- Caucase sans les données du terrain : pistes tirées des ILS
carte("Caucasus", nil, -250000, 640000, 90)
touche("DEP") voir("DEP/ARR : la liste s'ouvre", 4, P.FMS_VUE.v) voir("page du bas", 17, P.PAGE_BAS.v) voir_lignes("terrains du Caucase") etat("terrains")
taper("KUTAISI", "DEP") voir("nom tapé : ILS réglé", 6, P.FMS_VUE.v) sur_temps(0.05) voir("fréquence demandée à NAV 1", 109.75, P.NAV1_ACTIVE.v) voir("NAV 1 réglé", 1, P.NAV1_MANUEL.v)
touche("DEP") touche("NAVDATA") voir("NAV DATA : stations", 7, P.FMS_VUE.v) voir_lignes("TACAN du Caucase") etat("stations")
voir("six stations", 6, #lignes()) touche("EXEC") voir("station réglée", 8, P.FMS_VUE.v)
-- Syrie, avec des pistes de terrain d'essai posées sur les vraies balises d'Incirlik et une piste sans ILS
local vus, DAN = {}, nil
do
	local f = loadfile("G:/DCS World/Mods/terrains/Syria/beacons.lua") local m = setmetatable({_ = function(s) return s end}, {__index = function(_, k) return tostring(k):find("^BEACON_TYPE") and k or _G[k] end}) setfenv(f, m) f()
	for _, b in pairs(m.beacons) do if b.type == "BEACON_TYPE_ILS_LOCALIZER" then vus[#vus + 1] = b elseif b.callsign == "DAN" and b.type == "BEACON_TYPE_TACAN" then DAN = b.position end end
end
local loc, pres for _, b in ipairs(vus) do local d = (b.position[1] - DAN[1]) ^ 2 + (b.position[3] - DAN[3]) ^ 2 if not pres or d < pres then pres, loc = d, b end end
print(string.format("       ILS le plus près du TACAN d'Incirlik : %s, %.2f MHz, à %.1f km", loc.callsign, loc.frequency / 1e6, math.sqrt(pres) / 1000))
local c = math.rad(loc.direction + 180) local lx, lz = loc.position[1], loc.position[3]
local seuil = {x = lx - 3300 * math.cos(c), z = lz - 3300 * math.sin(c)}
local T_ESSAI = {GetHeight = function() return 70 end, GetTerrainConfig = function() return {{roadnet = "a", display_name = "Incirlik", reference_point = {x = seuil.x, y = seuil.z}}, {roadnet = "b", names = {en = "Petit terrain"}, reference_point = {x = seuil.x + 30000, y = seuil.z}}, {roadnet = "c", names = {en = "Ferme"}, abandoned = true, reference_point = {x = seuil.x, y = seuil.z}}} end,
	getRunwayList = function(r) if r == "a" then return {{edge1name = "99", edge2name = nil, edge1x = seuil.x, edge1y = seuil.z, edge2x = lx - 300 * math.cos(c), edge2y = lz - 300 * math.sin(c)}} end return {{edge1x = seuil.x + 30000, edge1y = seuil.z - 1000, edge2x = seuil.x + 30000, edge2y = seuil.z + 1000}} end}
local cap_piste = math.deg(c) % 360
ROUTE = {{x = 0, y = 0, alt = 3000}, {x = 50000, y = 0, alt = 3000}, {x = seuil.x + 30500, y = seuil.z, alt = 0, type = "Land"}}
carte("Syria", T_ESSAI, seuil.x + 5000, seuil.z + 60000, 270)
get_param_handle("S_VENT"):set(20) get_param_handle("S_VENT_DE"):set((cap_piste - 5) % 360)
touche("DEP") voir_lignes("terrains de Syrie") voir("destination en tête", "PETIT TERRAIN", P.FMS_L_A1.v) voir("marquée", "DESTINATION", P.FMS_L_C1.v) voir("puis le plus proche", "NEAREST", P.FMS_L_C2.v)
cran(1) touche("EXEC") voir("pistes", 5, P.FMS_VUE.v) voir_lignes("pistes d'Incirlik, vent dans l'axe de l'ILS") etat("pistes")
voir("face au vent avec ILS d'abord", true, P.FMS_L_B1.v:find("^ILS") ~= nil) voir("vent de face", 20, P.FMS_L_D1.v)
get_param_handle("S_VENT_DE"):set((cap_piste + 175) % 360) touche("CLR") cran(1) touche("EXEC") voir("vent contraire : l'autre piste d'abord", true, P.FMS_L_D1.v > 0)
get_param_handle("S_VENT"):set(0) touche("CLR") cran(1) touche("EXEC") voir("vent nul : la finale la plus proche", true, P.FMS_L_B1.v:find("IDNA") ~= nil) get_param_handle("S_VENT"):set(10) get_param_handle("S_VENT_DE"):set((cap_piste - 5) % 360) touche("CLR") cran(1) touche("EXEC") touche("EXEC") sur_temps(0.05) voir("ILS réglé en trois touches", 6, P.FMS_VUE.v)
voir("NAV 1 sur la bonne fréquence", string.format("%.2f MHz", loc.frequency / 1e6), string.format("%.2f MHz", P.NAV1_ACTIVE.v)) voir("course donnée au pilote auto", 1, P.FMS_CRS_N.v) voir("course", (cap_piste - 5) % 360, P.FMS_CRS.v) voir("point d'approche visé", true, P.NAV_NOM.v:find("^IF ") ~= nil)
attendre() voir("trop loin", true, P.FMS_E_SIGNAL.v:find("^NO SIGNAL YET: %d+ NM, NEEDS 25") ~= nil) voir("ambre", 1, P.FMS_E_COULEUR.v) voir("quoi faire", true, P.FMS_E_SUITE.v:find("^PRESS NAV TO FLY TO IF") ~= nil) voir("pas d'ILS montré", 0, P.ILS_VU.v) sain() etat("ils_loin")
P.S_FMA_LAT:set("FMS") attendre() voir("NAV en service", "PRESS APPR", P.FMS_E_SUITE.v)
A.x, A.z, A.cap = seuil.x + 9000 * math.cos(c), seuil.z + 9000 * math.sin(c), c attendre() voir("derrière la piste", "NO SIGNAL YET: NOT IN FRONT OF RUNWAY", P.FMS_E_SIGNAL.v)
A.x, A.z = seuil.x - 18000 * math.cos(c), seuil.z - 18000 * math.sin(c) attendre() voir("reçu", "SIGNAL RECEIVED", P.FMS_E_SIGNAL.v) voir("vert", 2, P.FMS_E_COULEUR.v) voir("l'ILS choisi est montré", 1, P.ILS_VU.v) voir("PFD sur l'ILS", 1, P.ILS_FMS.v) voir("dans l'axe", 0, P.ILS_LOC.v) get_param_handle("E_ILS"):set(1) etat("ils_recu")
P.S_FMA_LAT_ARME:set("LOC") get_param_handle("S_AP"):set(1) attendre() voir("armé", "NOTHING: APPR ARMED, WILL CAPTURE", P.FMS_E_SUITE.v)
P.S_FMA_LAT:set("LOC") P.S_FMA_VER:set("GS") attendre() voir("capté", "LOCALIZER AND GLIDE CAPTURED", P.FMS_E_SIGNAL.v) voir("plus rien à faire", "NOTHING: MONITOR AND LAND", P.FMS_E_SUITE.v) P.S_AP:set(0) attendre() voir("sans pilote auto", "FOLLOW THE BARS, OR PRESS AP", P.FMS_E_SUITE.v)
P.NAV1_ACTIVE:set(108.05) attendre() voir("NAV 1 changé à la main : on le dit", "NAV 1 WAS CHANGED BY HAND", P.FMS_E_SIGNAL.v) voir("le réglage à la main gagne", 0, P.ILS_FMS.v) voir("NAV 2, en automatique, prend la suite", 2, P.ILS_POSTE.v)
P.S_FMA_LAT:set(" ") P.S_FMA_VER:set(" ") P.S_FMA_LAT_ARME:set(" ")
touche("DEP") touche("EXEC") voir("piste sans ILS : dit dans la liste", "NO ILS", P.FMS_L_B1.v) touche("EXEC") attendre() voir("et une fois choisie", "NO ILS ON THIS RUNWAY", P.FMS_E_RADIO.v) voir("à vue", "VISUAL APPROACH ONLY", P.FMS_E_SIGNAL.v) sain() etat("sans_ils")
do local k = 0 for i = 1, 14 do if P["FPL_"..i].v > 0 and P["FPL_NOM"..i].v:find("^RW") then k = k + 1 end end voir("l'approche d'avant est retirée de la route", 1, k) end
-- TACAN au canal
taper("21X", "EXEC") voir("canal tapé", 8, P.FMS_VUE.v) attendre() voir("Incirlik", "DAN   INCIRLIC", P.FMS_E_TITRE.v) voir("canal", "TACAN   CH 21X", P.FMS_E_RADIO.v) voir("reçu", "SIGNAL RECEIVED", P.FMS_E_SIGNAL.v)
local b = P.FMS_E_BRG.v get_param_handle("S_CRS_G"):set((b - 10) % 360) attendre() voir("écart de 10 degrés", 10, P.FMS_E_ECART.v) voir("de quel côté", "FLY RIGHT", P.FMS_E_COTE.v) voir("vers la station", "TO", P.FMS_E_SENS.v) sain() etat("tacan")
P.S_CRS_G:set((b + 170) % 360) attendre() voir("depuis la station", "FROM", P.FMS_E_SENS.v) voir("même écart", 10, P.FMS_E_ECART.v) voir("en s'éloignant, l'axe est de l'autre côté", "FLY LEFT", P.FMS_E_COTE.v)
touche("EXEC") voir("direct vers la station", "DAN", P.NAV_NOM.v) voir("quoi faire", "PRESS NAV TO FLY TO IT", P.FMS_E_SUITE.v) P.S_FMA_LAT:set("FMS") attendre() voir("suite", "NOTHING: NAV IS FLYING TO IT", P.FMS_E_SUITE.v)
taper("53X", "EXEC") voir("canal absent de la carte", "NO STATION ON 53X: DEP, NAV DATA", P.FMS_MSG.v) for i = 1, 5 do touche("CLR") end taper("200X", "EXEC") voir("canal impossible", "TACAN CHANNEL: 1 TO 126, X OR Y", P.FMS_MSG.v) for i = 1, 5 do touche("CLR") end
A.x = A.x - 700000 taper("21X", "EXEC") attendre() voir("trop loin", true, P.FMS_E_SIGNAL.v:find("^NO SIGNAL") ~= nil) voir("ambre", 1, P.FMS_E_COULEUR.v) sain() etat("tacan_loin")
-- les autres cartes : tout se lit
for _, q in ipairs({{"PersianGulf", 50000, 0}, {"Afghanistan", 0, 0}}) do
	carte(q[1], nil, q[2], q[3], 0)
	touche("DEP") local ouvert = P.FMS_VUE.v == 4 if ouvert then voir_lignes("terrains, "..q[1]) else print("       "..q[1].." : "..P.FMS_MSG.v) end
	voir(q[1].." : liste ou message", true, ouvert or P.FMS_MSG.v == "NO AIRPORT DATA ON THIS MAP")
	if ouvert then touche("NAVDATA") else taper("76X", "EXEC") end
	voir(q[1].." : TACAN", true, P.FMS_VUE.v >= 7) sain()
end
-- premier point dans l'axe : 25 ou 15 NM selon d'où l'on vient ; au bout du plan de vol quand il finit sur ce terrain
do
	local function au(nm, cote) return seuil.x - nm * 1852 * math.cos(c) - cote * 1852 * math.sin(c), seuil.z - nm * 1852 * math.sin(c) + cote * 1852 * math.cos(c) end
	local function plan() local t = {} for i = 1, 14 do if P["FPL_"..i].v > 0 then t[#t + 1] = P["FPL_NOM"..i].v:gsub(" .*", "")..(P["FPL_ALT"..i].v > 0 and string.format(":%.0f", P["FPL_ALT"..i].v) or "") end end return table.concat(t, " ") end
	local function arrivee(nm, cote, route) ROUTE = route local x, z = au(nm, cote) carte("Syria", T_ESSAI, x, z, 0) taper(loc.callsign, "DEP") P.PAGE_BAS:set(17) attendre() sain() end
	local function ecart_seuil() local x, z = P.NAV_DIST.v, 0 return x end
	arrivee(60, 0, {}) voir("de loin : IF, FA, piste", "IF:6230 FA:2730 RW05:280", plan()) voir("IF à 25 NM", 35, ecart_seuil())
	arrivee(20, 8, {}) voir("de près : IF plus bas", "IF:3730 FA:2730 RW05:280", plan()) voir("IF à 15 NM", math.sqrt(25 + 64), ecart_seuil())
	arrivee(12, 1, {}) voir("déjà devant : FA seulement", "FA:2730 RW05:280", plan())
	arrivee(6, 0, {}) voir("en finale : la piste", "RW05:280", plan())
	local x1, z1 = au(80, 40) local x2, z2 = au(50, 10) local x3, z3 = au(0, 0)
	local r = {{x = x1, y = z1, alt = 3000}, {x = x2, y = z2, alt = 3048, name = "Alpha"}, {x = x2 + 1000, y = z2, alt = 3048, name = "Bravo"}, {x = x3, y = z3, alt = 0, type = "Land", name = "Fin"}}
	arrivee(90, 40, r) voir("plan de vol gardé, approche avant le terrain", "START:9840 ALPHA:10000 BRAVO:10000 IF:6230 FA:2730 RW05:280 FIN", plan()) voir("point suivi inchangé", "ALPHA", P.NAV_NOM.v)
	voir("c'est dit", "INCIRLIK RW05 AFTER ROUTE", P.FMS_MSG.v) voir("NAV suit la route", "PRESS NAV TO FLY TO ALPHA", P.FMS_E_SUITE.v)
	r[4] = nil r[3].x, r[3].y = au(-12, 3) arrivee(90, 40, r) voir("plan de vol qui finit avant le terrain", "START:9840 ALPHA:10000 BRAVO:10000 IF:3730 FA:2730 RW05:280", plan())
	taper(loc.callsign, "DEP") voir("choisie deux fois : une seule approche", "START:9840 ALPHA:10000 BRAVO:10000 IF:3730 FA:2730 RW05:280", plan())
end
CARTE_JEU = "Aucune" carte("Aucune", nil, 0, 0, 0) touche("DEP") voir("carte sans données", "NO AIRPORT DATA ON THIS MAP", P.FMS_MSG.v)
print(fautes.." faute(s)")
