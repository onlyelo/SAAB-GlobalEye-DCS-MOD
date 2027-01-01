-- Essai hors jeu de la vraie caméra (Systems/camera_toile.lua, Systems/boule.lua, page EO TURRET) avec un faux module à la place de Systems/camera_native.lua.
-- "/g/DCS World/bin/luae.exe" outils/essai_camera.lua
local S = "mod/Cockpit/Scripts/"
dofile("outils/ecrans/lfs_faux.lua")
LockOn_Options = {script_path = S, common_script_path = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/", init_conditions = {birth_place = "AIR_HOT"}}
local P = {}
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(nom) P[nom] = P[nom] or {v = 0, set = function(s, v) CONTROLE(nom, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[nom] end
local function v(nom) return P[nom] and P[nom].v end
local function poser(nom, x) get_param_handle(nom):set(x) end
function make_default_activity() end
function get_absolute_model_time() return 36000 end
function print_message_to_user() end
function create_sound_host() return {create_sound = function() return {play_once = function() end} end} end
function set_aircraft_draw_argument_value() end
local place, bascules = 5, 0 -- place 5 : poste 4 ; bascules : ordres donnés aux miroirs du jeu, il ne doit plus y en avoir
function get_player_crew_index() return place end
function dispatch_action(_, c) if c == 1625 then bascules = bascules + 1 end end
local tangage, roulis = 0, 0
function get_base_data() return {getHeading = function() return 0 end, getPitch = function() return math.rad(tangage) end, getRoll = function() return math.rad(roulis) end, getSelfCoordinates = function() return 0, 9000, 0 end} end
dofile(S.."devices.lua") dofile(S.."camera_boule.lua") dofile(S.."camera_avant.lua")
local journal = {} log = {INFO = 1, write = function(_, _, t) journal[#journal + 1] = t end}
local essais, fautes = 0, 0
local function voir(titre, lu, attendu)
	essais = essais + 1
	if not (type(lu) == "number" and type(attendu) == "number" and math.abs(lu - attendu) < 0.01 or lu == attendu) then fautes = fautes + 1 print("FAUTE "..titre.." : "..tostring(lu).." au lieu de "..tostring(attendu)) end
end

-- faux module : tient le contrat, compte les appels, et sait tomber en panne
local FAUX
local function faux_(faux, o)
	local m = {etat_voulu = "active", delai = 0.1, appels = {}, marche = false, depuis = 0} for k, x in pairs(o or {}) do m[k] = x end
	local function noter(f, ...) m.appels[f] = (m.appels[f] or 0) + 1 if m.plante == f then error("panne simulee") end m[f.."_vu"] = {...} end
	m.demarrer = function(...) noter("demarrer", ...) if m.refuse then return false end m.marche, m.depuis = true, 0 return true end
	m.arreter = function() noter("arreter") m.marche = false end
	m.viser = function(...) noter("viser", ...) end m.champ = function(x) noter("champ", x) end
	m.voie = function(x) noter("voie", x) return x == "TV" or m.marche and m.depuis >= m.delai and m.etat_voulu == "active" and not m.sans_ir and x == "IR_CHAUD_BLANC" end -- comme la DLL : infrarouge refusé tant qu'elle n'est pas active
	m.pas = function(dt) noter("pas", dt) m.depuis = m.depuis + dt return 0 end
	m.etat = function() noter("etat") if not m.marche then return m.etat_voulu == "active" and "prete" or m.etat_voulu, "" end return m.depuis >= m.delai and m.etat_voulu or "prete", "essai" end
	if not (o and o.seul) then m.avant = faux({seul = true, etat_voulu = o and o.avant_etat, plante = o and o.avant_plante, refuse = o and o.avant_refuse}) end m.seul = nil
	return m
end
local function faux(o) local function f(q) return faux_(f, q) end return f(o) end
local systemes = {}
local function charger(nom)
	local monde, objet = setmetatable({}, {__index = _G}), {listen_command = function() end}
	monde._G = monde
	monde.GetSelf = function() return objet end monde.GetDevice = function(id) return systemes[id].objet end
	monde.dofile = function(f)
		if f:find("Systems/camera_native") then if not FAUX then error("cannot open "..f) end return FAUX end
		local l = assert(loadfile(f)) setfenv(l, monde) return l()
	end
	function objet:performClickableAction(id, x) monde.SetCommand(id, x) end
	systemes[devices[nom]] = {monde = monde, objet = objet}
	monde.dofile(S.."Systems/"..nom:lower()..".lua")
	return monde
end
local OPE, TOU = charger("OPERATEURS"), charger("TOUCHES")
local cmd = OPE.device_commands
local BOU, TOI
local noir, demarrage = 0, 0 -- pas où l'écran montre une image que la caméra ne donne pas ; pas passés sans image
local function passer(s, page_fermee)
	for k = 1, s * 100 do
		BOU.update() TOI.update() if k % 5 == 0 then OPE.update() OPE.update() end
		if not page_fermee and v("PAGE_OP"..(place - 1)) == 4 and v("TUR_MODE") > 1.5 then
			local n = v("MB_CAM_IMAGE")
			if v("MB_IMAGE") ~= 1 or n < 0 or n > 3 then noir = noir + 1 end
			if n == 0 then demarrage = demarrage + 1 end
			if n > 0 and not (FAUX and FAUX.marche and FAUX.depuis >= FAUX.delai) then noir = noir + 1 end
		end
	end
end
local function depart(module, voie)
	FAUX, noir, journal = module, 0, {}
	for _, k in ipairs({"MB_CAM_NATIVE", "MB_CAM_IR", "MB_CAM_ETAT", "MB_CAM_IMAGE", "MB_IMAGE", "ORD_CAM", "TUR_PIP", "TUR_LUM", "MB_CAM_VIE"}) do poser(k, 0) end
	poser("TUR_VOIE", voie or 1) poser("TUR_MODE", 2) poser("TUR_CHAMP", 10) poser("TUR_CAP", 0) poser("TUR_SITE_FIN", 0)
	BOU, TOI = charger("BOULE"), charger("CAMERA_TOILE")
	passer(0.5, true) -- arrivée à la place
	noir, demarrage = 0, 0
end
local function touche(n) TOU.SetCommand(cmd["T_EO_"..n], 1) TOU.SetCommand(cmd["T_EO_"..n], 0) end
local function R() touche("VOIE") end
for i = 1, 5 do poser("ALIM_ECRAN_OP_"..i, 1) end
for _, k in ipairs({"ALIM_BARRE_1", "ALIM_BARRE_2", "ALIM_BARRE_SEC", "CDE_OPTRONIQUE_MISSION"}) do poser(k, 1) end
OPE.post_initialize() OPE.SetCommand(cmd.OP4_ALIM, 1) OPE.SetCommand(cmd.OP4_PAGE_OPTRO, 1)
for _ = 1, 400 do OPE.update() end
voir("poste 4 sur la page de la tourelle", v("PAGE_OP4"), 4)
local function juste(titre) voir(titre.." : jamais une image que la caméra ne donne pas", noir, 0) end

-- 1. module absent : pas d'image, et l'écran sait pourquoi
depart(nil) passer(5) voir("absente : pas d'image", v("MB_CAM_IMAGE"), 0) voir("absente : état", v("MB_CAM_ETAT"), 1) voir("absente : pas d'infrarouge", v("MB_CAM_IR"), 0)
R() passer(0.5) voir("absente : R reste en TV", v("TUR_VOIE"), 1) voir("absente : une seule ligne au journal", #journal, 1) juste("absente")

-- 2. module là, caméra impossible
depart(faux({etat_voulu = "indisponible"})) passer(5) voir("indisponible : pas d'image", v("MB_CAM_IMAGE"), 0) voir("indisponible : état", v("MB_CAM_ETAT"), 3) R() voir("indisponible : TV seule", v("TUR_VOIE"), 1) juste("indisponible")
depart(faux({refuse = true})) passer(11) voir("démarrage refusé : pas d'image", v("MB_CAM_IMAGE"), 0) voir("démarrage refusé : pas plus d'un essai toutes les 5 s", FAUX.appels.demarrer <= 3, true) passer(30) voir("démarrage refusé : abandonnée après trois", FAUX.appels.demarrer, 3) voir("démarrage refusé : état", v("MB_CAM_ETAT"), 3)

-- 3. caméra active
depart(faux()) passer(3) voir("active : TV", v("MB_CAM_IMAGE"), 1) voir("active : numéro de la toile", FAUX.demarrer_vu[1], CAMERA_BOULE.toile) voir("active : démarrage court", demarrage <= 60, true) voir("active : voie", FAUX.voie_vu[1], "TV") voir("active : infrarouge possible", v("MB_CAM_IR"), 1) voir("active : champ", FAUX.champ_vu[1], 10) voir("active : pas", FAUX.pas_vu[1], 0.01)
poser("TUR_CAP", 40) poser("TUR_SITE_FIN", -30) poser("TUR_CHAMP", 2) passer(4) voir("visée à droite : azimut négatif", FAUX.viser_vu[1], -40) voir("visée en bas : site négatif", FAUX.viser_vu[2], -30) voir("à plat : pas de roulis", FAUX.viser_vu[3], 0) voir("zoom", FAUX.champ_vu[1], 2)
poser("TUR_CAP", 0) poser("TUR_SITE_FIN", 0) roulis = 20 passer(4) voir("incliné à droite, vers l'avant : contre-roulis", FAUX.viser_vu[3], -20) voir("horizon droit : repères droits", v("MB_ROULIS_VU"), 0) roulis = 0
R() passer(0.5) voir("IR blanc chaud", v("TUR_VOIE") * 10 + v("MB_CAM_IMAGE"), 22) voir("IR blanc chaud : ordre", FAUX.voie_vu[1], "IR_CHAUD_BLANC") local ordres = FAUX.appels.voie
R() passer(0.5) voir("IR noir chaud", v("TUR_VOIE") * 10 + v("MB_CAM_IMAGE"), 33) voir("IR noir chaud : même image du jeu, aucun ordre", FAUX.appels.voie, ordres)
touche("ECHANGER") passer(0.5) voir("échanger : noir chaud contre blanc chaud", v("MB_CAM_IMAGE"), 2) touche("INCRUSTER") passer(0.1) voir("petite image : l'autre infrarouge", v("MB_PETIT"), 3) touche("ECHANGER") passer(0.1) voir("échanger avec la petite image", v("MB_CAM_IMAGE") * 10 + v("MB_PETIT"), 32)
R() passer(0.5) voir("retour en couleurs", v("MB_CAM_IMAGE"), 1) voir("retour : ordre", FAUX.voie_vu[1], "TV") voir("petite image en couleurs : la même, grossie", v("MB_PETIT"), 1) touche("ECHANGER") passer(0.1) voir("échanger en couleurs : rien", v("TUR_VOIE"), 1) touche("INCRUSTER") passer(0.1) voir("petite image fermée", v("MB_PETIT"), 0) juste("active")
poser("MB_NUIT", 1) passer(0.1) voir("nuit : voile de la voie", v("MB_CAM_VOILE"), CAMERA_BOULE.images[v("MB_CAM_IMAGE")].voile) poser("MB_NUIT", 0) passer(0.1) voir("jour : aucun voile", v("MB_CAM_VOILE"), 0)
-- prise en main : un poste qui n'a pas la caméra ne change pas la voie
poser("ORD_CAM", 2) local avant = v("TUR_VOIE") R() voir("caméra tenue par le poste 2 : voie inchangée", v("TUR_VOIE"), avant) poser("ORD_CAM", 4)
-- page fermée, place quittée, tourelle éteinte : plus rien n'est dessiné
OPE.SetCommand(cmd.OP4_PAGE_AIR, 1) passer(4) voir("page fermée : caméra éteinte", FAUX.marche, false) local n = FAUX.appels.demarrer passer(5) voir("page fermée : elle le reste", FAUX.appels.demarrer, n)
OPE.SetCommand(cmd.OP4_PAGE_OPTRO, 1) passer(2) voir("page rouverte : image", v("MB_CAM_IMAGE"), 1)
place = 0 passer(4) voir("place du pilote : caméra éteinte", FAUX.marche, false) voir("place du pilote : pas d'image", v("MB_IMAGE"), 0) place = 5 passer(3, true) voir("de retour au poste", v("MB_CAM_IMAGE"), 1)
poser("TUR_MODE", 1) passer(0.1) voir("tourelle éteinte : caméra éteinte", FAUX.marche, false) poser("TUR_MODE", 2) passer(2, true) voir("tourelle rallumée", v("MB_CAM_IMAGE"), 1)

-- 4. active puis perdue, puis revenue
depart(faux(), 2) passer(2) voir("IR montré", v("MB_CAM_IMAGE"), 2) FAUX.etat_voulu = "indisponible" passer(0.03) voir("perdue : plus d'image", v("MB_CAM_IMAGE"), 0) voir("perdue : plus d'infrarouge", v("MB_CAM_IR"), 0) R() voir("perdue : R quitte l'infrarouge", v("TUR_VOIE"), 1)
FAUX.etat_voulu = "active" passer(2) voir("revenue", v("MB_CAM_IMAGE"), 1)
-- infrarouge demandé avant que la caméra marche : jamais de passage par les couleurs
do depart(nil, 3) FAUX = faux() TOI = charger("CAMERA_TOILE") local couleurs = 0 for _ = 1, 200 do passer(0.01) if v("MB_CAM_IMAGE") == 1 then couleurs = couleurs + 1 end end voir("IR au départ", v("MB_CAM_IMAGE"), 3) voir("IR au départ : pas d'éclair en couleurs", couleurs, 0) juste("IR au départ") end
-- infrarouge refusé par le module
depart(faux({sans_ir = true}), 3) passer(2) voir("IR refusé : couleurs", v("MB_CAM_IMAGE"), 1) voir("IR refusé : plus proposé", v("MB_CAM_IR"), 0)

-- 5. chaque fonction plante au milieu du vol
for _, f in ipairs({"viser", "champ", "pas", "etat", "voie", "arreter", "demarrer"}) do
	depart(faux({plante = f == "demarrer" and f or nil})) if f == "demarrer" then passer(1) else passer(2) voir(f..", avant", v("MB_CAM_IMAGE"), 1) end
	FAUX.plante = f
	if f == "voie" then poser("TUR_VOIE", 2) elseif f == "arreter" then poser("PAGE_OP4", 1) for _ = 1, 500 do BOU.update() TOI.update() end poser("PAGE_OP4", 4) end
	local bon, e = pcall(passer, 1) voir(f.." plante : rien ne casse", bon and "" or e, "") voir(f.." plante : pas d'image", v("MB_CAM_IMAGE"), 0) voir(f.." plante : état", v("MB_CAM_ETAT"), 3) voir(f.." plante : pas d'infrarouge", v("MB_CAM_IR"), 0)
	local q = FAUX.appels[f] passer(20) voir(f.." plante : abandonnée", FAUX.appels[f], q)
	FAUX.plante = nil poser("TUR_VOIE", 1) poser("TUR_MODE", 1) passer(0.2) poser("TUR_MODE", 2) passer(2) voir(f.." : tourelle éteinte puis rallumée, nouvel essai", v("MB_CAM_IMAGE"), 1)
end
-- le système lui-même s'arrête : la boule ne garde pas une image figée
depart(faux()) passer(2) voir("système vivant", v("MB_CAM_IMAGE"), 1) for _ = 1, 100 do BOU.update() end voir("système figé : pas d'image", v("MB_CAM_IMAGE"), 0)
-- le vrai module, avec une fausse DLL : visée et horizon dans les axes du monde
if io.open(S.."Systems/camera_native.lua") then
	local d, vu, charge = {}, nil, package.loadlib
	for _, f in ipairs({"arreter", "champ"}) do d[f] = function() end end
	d.demarrer = function(o) d.o = o return true end d.voie = function() return true end d.pas = function() return 0 end d.etat = function() return "active", "" end d.viser = function(...) vu = {...} end
	package.loadlib = function() return function() return d end end
	local natif = setmetatable({}, {__index = _G}) natif.get_base_data = function() return {getHeading = function() return -1 end, getPitch = function() return math.rad(tangage) end, getRoll = function() return math.rad(roulis) end, getSelfCoordinates = function() return 0, 9000, 0 end} end
	package.loadlib = function() return function() d.avant = d return d end end
	natif.dofile = function(f) local l = assert(loadfile(f)) setfenv(l, natif) return l() end
	local cap_avion = get_base_data get_base_data = natif.get_base_data
	depart(natif.dofile(S.."Systems/camera_native.lua"))
	for _, a in ipairs({{0, 0, 60, -20}, {0, 25, 57, -5}, {5, -30, 100, -35}, {-4, 15, 250, -60}, {8, 40, 330, 3}}) do
		tangage, roulis = a[1], a[2] poser("TUR_CAP", a[3]) poser("TUR_SITE_FIN", a[4]) passer(6, true)
		local g, s, n = math.rad(a[3]), math.rad(a[4]), "vrai module, tangage "..a[1].." roulis "..a[2].." cap "..a[3]
		voir(n.." : visée nord", vu[5], math.cos(s) * math.cos(g)) voir(n.." : visée haut", vu[6], math.sin(s)) voir(n.." : visée est", vu[7], math.cos(s) * math.sin(g))
		voir(n.." : horizon droit", vu[7] * vu[8] - vu[5] * vu[10], 0) voir(n.." : à l'endroit", vu[9] > 0, true)
	end
	voir("vrai module : numéro de la toile", d.o and d.o.mfd, CAMERA_BOULE.toile) voir("vrai module : format de la toile", d.o and d.o.format, CAMERA_BOULE.format)
	tangage, roulis, package.loadlib, get_base_data = 0, 0, charge, cap_avion
end
-- caméra de la VTH : fixe, infrarouge, à part de la boule
do
	local function devant(siege, bouton, s) place = siege poser("S_CAMERA", siege == 0 and bouton or 0) poser("S_CAMERA_D", siege == 1 and bouton or 0)
		local trous = 0 for _ = 1, s * 100 do BOU.update() TOI.update() if bouton == 1 then
			if v("MB_AVANT_IMAGE") == 0 then trous = trous + 1 end
			if v("MB_AVANT_IMAGE") == 1 and not FAUX.avant.marche then trous = trous + 1 end end end return trous end
	depart(faux()) local a = FAUX.avant devant(0, 0, 4) voir("VTH éteinte : caméra éteinte", a.marche, false)
	do local trous = devant(0, 1, 3) voir("VTH : image en moins d'une seconde ("..trous.." pas)", trous <= 100, true) end voir("VTH : vraie image", v("MB_AVANT_IMAGE"), 1)
	voir("VTH : sa toile, celle de la boule", a.demarrer_vu[1] * 10 + a.demarrer_vu[2], CAMERA_AVANT.toile * 10 + CAMERA_BOULE.toile) voir("VTH : fixe", a.demarrer_vu[3].fixe, 1) voir("VTH : infrarouge", a.demarrer_vu[3].voie, 1)
	voir("VTH : droit devant", a.viser_vu[1] + a.viser_vu[2] + a.viser_vu[3], 0) voir("VTH : dans l'optique du nez", a.viser_vu[4][1], 13.43) voir("VTH : champ", math.tan(math.rad(a.champ_vu[1] / 2)), 0.29) do local u1, v1 = camera_uv(CAMERA_BORDS.g, CAMERA_BORDS.b) local u2, v2 = camera_uv(CAMERA_BORDS.d, CAMERA_BORDS.h) voir("VTH : la partie montree tient dans l'image", u1 >= 0 and u2 <= 1 and v2 >= 0 and v1 <= 1, true) end voir("VTH : boule éteinte", FAUX.marche, false)
	devant(1, 1, 2) voir("copilote : même optique", a.viser_vu[4][1], 13.43) voir("copilote : vraie image", v("MB_AVANT_IMAGE"), 1)
	devant(1, 0, 4) voir("VTH éteinte : tout éteint", a.marche, false)
	place = 5 passer(5, true) voir("au poste : la boule, pas l'avant", v("MB_CAM_IMAGE") * 10 + (a.marche and 1 or 0), 10)
	devant(0, 1, 5) a.etat_voulu = "indisponible" devant(0, 1, 0.02) voir("VTH perdue : plus d'image", v("MB_AVANT_IMAGE"), 0) a.etat_voulu = "active" devant(0, 1, 2) voir("revenue", v("MB_AVANT_IMAGE"), 1)
	for _ = 1, 100 do BOU.update() end voir("système figé : VTH sans image", v("MB_AVANT_IMAGE"), 0)
	for _, f in ipairs({"viser", "champ", "pas", "etat", "demarrer"}) do
		devant(0, 0, 4) depart(faux()) a = FAUX.avant if f ~= "demarrer" then devant(0, 1, 2) end a.plante = f devant(0, 1, 2) voir("avant, "..f.." plante : pas d'image", v("MB_AVANT_IMAGE"), 0) voir("avant, "..f.." plante : la boule garde la sienne", FAUX.appels[f == "demarrer" and "pas" or f] ~= nil or f ~= "pas", true)
		a.plante = nil devant(0, 0, 1) devant(0, 1, 3) voir("avant, "..f.." : éteinte puis rallumée, nouvel essai", v("MB_AVANT_IMAGE"), 1)
	end
	devant(0, 0, 4) depart(faux({avant_refuse = true})) devant(0, 1, 30) voir("avant refusée : trois essais", FAUX.avant.appels.demarrer, 3) voir("avant refusée : pas d'image", v("MB_AVANT_IMAGE"), 0)
	devant(0, 0, 1) place = 5
end
-- partage : rien de nouveau ne voyage
do
	dofile(S.."reseau_liste.lua") local vu = 0 for _, n in ipairs(LISTE_RESEAU) do if n:find("^MB_") then vu = vu + 1 end end voir("partage : aucune valeur locale", vu, 0)
	local connus = {} for _, n in ipairs(LISTE_RESEAU) do connus[n] = true end for _, n in ipairs({"TUR_VOIE", "TUR_CAP", "TUR_SITE_FIN", "TUR_CHAMP", "TUR_BX"}) do voir("partage : "..n, connus[n], true) end
end

-- 5 bis. corrections venues du Tigre : arrêt sûr des touches, manette, nuit d'après le soleil, lumière automatique, champs
do
	depart(faux()) place = 5 passer(2) poser("ORD_CAM", 4)
	local t, vrai = 36000, get_absolute_model_time
	get_absolute_model_time = function() return t end
	local function tenir(n, s, repete) for k = 1, s * 20 do if repete then TOU.SetCommand(cmd["T_EO_"..n], 1) end TOU.update() t = t + 0.05 passer(0.05) end end
	local function bouge() return math.abs(v("ORD_TUR_AZ")) + math.abs(v("ORD_TUR_SITE")) + math.abs(v("ORD_TUR_ZOOMER")) > 0 end
	TOU.update()
	for _, n in ipairs({"HAUT", "BAS", "GAUCHE", "DROITE", "LENT_H", "LENT_B", "LENT_G", "LENT_D", "ZOOM_PLUS", "ZOOM_MOINS"}) do
		TOU.SetCommand(cmd["T_EO_"..n], 1) tenir(n, 5, true) voir(n.." : tenue cinq secondes, bouge encore", bouge(), true)
		TOU.SetCommand(cmd["T_EO_"..n], 0) tenir(n, 0.2) voir(n.." : arrêt au relâchement", bouge(), false)
		tenir(n, 1, true) voir(n.." : repart", bouge(), true) tenir(n, 0.6) voir(n.." : relâché perdu, arrêt", bouge(), false)
		tenir(n, 1)
	end
	TOU.SetCommand(cmd.T_EO_DROITE, 1) tenir("DROITE", 2) voir("sans répétition : tient encore à 2 s", bouge(), true) tenir("DROITE", 1.6) voir("sans répétition : arrêtée après 3 s", bouge(), false) TOU.SetCommand(cmd.T_EO_DROITE, 0)
	tenir("DROITE", 1, true) OPE.SetCommand(cmd.OP4_PAGE_AIR, 1) passer(0.5, true) tenir("DROITE", 0.5, true) voir("page changée, touche encore tenue : arrêt", bouge(), false)
	OPE.SetCommand(cmd.OP4_PAGE_OPTRO, 1) passer(0.5, true) tenir("DROITE", 0.5, true) voir("page rouverte, touche jamais lâchée : toujours arrêtée", bouge(), false)
	TOU.SetCommand(cmd.T_EO_DROITE, 0) tenir("DROITE", 1) tenir("DROITE", 1, true) voir("rappuyée : bouge", bouge(), true) TOU.SetCommand(cmd.T_EO_DROITE, 0) tenir("DROITE", 0.3)
	get_absolute_model_time = vrai
	-- nuit et lumière : une image TV très sombre, un infrarouge calé tout seul, le réglage du joueur par-dessus
	passer(2) poser("TUR_LUM", 0) poser("TUR_VOIE", 1) poser("MB_NUIT", 1) passer(1) voir("TV, nuit : image 1", v("MB_CAM_IMAGE"), 1) voir("TV, nuit : il reste 3 %", 1 - v("MB_CAM_VOILE") < 0.031, true) voir("TV, nuit : lumière", v("MB_CAM_LUM"), 0)
	poser("TUR_LUM", 3) passer(0.1) voir("TV, nuit, +3 : comme avant", v("MB_CAM_VOILE") > 0.45 and v("MB_CAM_VOILE") < 0.55, true)
	for k = 2, 3 do
		local m = CAMERA_BOULE.images[k]
		poser("TUR_VOIE", k) poser("TUR_LUM", 0) passer(1) voir("IR "..k..", nuit : automatique", v("MB_CAM_LUM"), m.nuit) voir("IR "..k..", nuit : voile", v("MB_CAM_VOILE"), m.voile)
		poser("TUR_LUM", 1) passer(0.1) voir("IR "..k..", nuit : le joueur ajoute un cran", v("MB_CAM_LUM"), m.nuit + 1) poser("TUR_LUM", -3) passer(0.1) voir("IR "..k.." : butée", v("MB_CAM_LUM"), -3)
		poser("TUR_LUM", 0) poser("TUR_PIP", 1) passer(0.1) voir("petite image, nuit : sa propre lumière", v("MB_PETIT_LUM"), CAMERA_BOULE.images[5 - k].nuit) poser("TUR_PIP", 0)
		poser("MB_NUIT", 0) passer(0.1) voir("IR "..k..", jour : réglage du joueur seul", v("MB_CAM_LUM") + v("MB_CAM_VOILE"), 0) poser("MB_NUIT", 1)
	end
	-- vrai soleil : 45° nord, 30° est, 21 juin
	LockOn_Options.date = {year = 2026, month = 6, day = 21} lo_to_geo_coords = function(x, z) return {lat = 45 + x / 111000, lon = 30 + z / 78000} end
	for _, q in ipairs({{12, 0, 0}, {24, 1, 1}}) do get_absolute_model_time = function() return q[1] * 3600 end BOU = charger("BOULE") passer(1, true) voir("soleil à "..q[1].." h", v("MB_CAM_NUIT"), q[2]) end
	local avant for q = 18, 24, 0.5 do get_absolute_model_time = function() return q * 3600 end BOU = charger("BOULE") passer(0.5, true) voir("crépuscule "..q.." h : ne revient jamais au jour", not avant or v("MB_CAM_NUIT") >= avant, true) avant = v("MB_CAM_NUIT") end
	get_absolute_model_time, LockOn_Options.date = vrai, nil poser("MB_NUIT", 0) poser("TUR_VOIE", 1) BOU = charger("BOULE") passer(1, true)
	-- ZOOM - et ZOOM + : champ suivant, depuis n'importe quel champ ; la molette garde son cran
	local cran = TOURELLE and TOURELLE.cran or 1.25
	local function apres(n, champ) poser("TUR_CHAMP", champ) local z = v("ORD_TUR_ZOOM") or 0 OPE.CLIC.recevoir(4, n) return champ / cran ^ (v("ORD_TUR_ZOOM") - z) end
	voir("molette : un cran", apres(2290, 10), 8)
	for _, q in ipairs({{1, 40, 20}, {1, 20, 6}, {1, 6, 1.8}, {1, 1.8, 0.8}, {1, 0.8, 0.8}, {-1, 0.8, 1.8}, {-1, 1.8, 6}, {-1, 13, 20}, {-1, 20, 60}, {-1, 60, 60}}) do
		poser("TUR_CHAMP", q[2]) local z = v("ORD_TUR_ZOOM") or 0 poser("OPS4_MENU", 4) poser("OPS4_ACTION", OPE.OP.action[q[1] > 0 and "ZOOM IN" or "ZOOM OUT"]) OPE.SetCommand(cmd.OP4_RAD_CANAL_APPUI, 1) OPE.SetCommand(cmd.OP4_RAD_CANAL_APPUI, 0) voir("champ "..q[2]..(q[1] > 0 and " serré" or " élargi"), q[2] / cran ^ (v("ORD_TUR_ZOOM") - z), q[3])
	end
end

-- 6. page EO TURRET : une seule grande image à la fois, la bonne texture, et IR écrit seulement sur l'infrarouge
do
	local E = {}
	local ordinaire = dofile
	dofile = function(f) if f:find("elements_defs") then return end return ordinaire(f) end
	MakeMaterial = function(t) return t or "" end MakeFont = function() return "police" end SetScale, SetCustomScale = function() end, function() end
	h_clip_relations = {REWRITE_LEVEL = 1, COMPARE = 2, NULL = 0, INCREASE_IF_LEVEL = 3, DECREASE_IF_LEVEL = 5} FOV, MILLYRADIANS = 1, 2
	CreateElement = function(t) return {type = t} end Add = function(e) E[#E + 1] = e end set_circle = function() end
	ECRAN, HUD = "ECRAN_OP_4", false
	ordinaire(S.."Ecrans/operateur.lua") vider()
	local function visible(e) for _, c in ipairs(e.controllers or {}) do if c[1] == "parameter_in_range" then local x = tonumber(v(e.element_params[c[2] + 1]) or 0) or 0 if x <= c[3] or x >= c[4] then return false end end end return true end
	poser("PAGE_OP4", 4) poser("MB_IMAGE", 1) poser("CDE_OPTRONIQUE_MISSION", 1) poser("TUR_CONTRASTE", 4) poser("TUR_LUM", 0) poser("MB_PETIT", 0) poser("MB_CAM_ETAT", 5)
	local function photos() local t = {} for _, e in ipairs(E) do if e.type == "ceTexPoly" and tostring(e.material):find("^m[if]") and visible(e) then t[#t + 1] = e end end return t end
	local function ecrit(mot) for _, e in ipairs(E) do if e.value == mot and visible(e) then return true end end return false end
	for k, nom in ipairs(CAMERA_BOULE.voies) do
		poser("MB_CAM_IMAGE", k) local t = photos()
		voir("page, "..nom.." : une image", #t, 1) voir("page, "..nom.." : sa toile", t[1] and t[1].material, "mfd"..CAMERA_BOULE.toile)
		for q, autre in ipairs(CAMERA_BOULE.voies) do voir("page, "..nom.." : écrit "..autre, ecrit((autre:gsub(" HOT$", ""))), q == k) end
	end
	voir("page : image là, pas de NO VIDEO", ecrit("NO VIDEO"), false)
	-- pas d'image : la raison est écrite
	poser("MB_CAM_IMAGE", 0) for etat, mot in pairs({"CAMERA NOT INSTALLED", "CAMERA OFF", "CAMERA UNAVAILABLE", "CAMERA STARTING"}) do poser("MB_CAM_ETAT", etat) voir("page : "..mot, ecrit(mot) and #photos(), 0) voir("page : NO VIDEO", ecrit("NO VIDEO"), true) end poser("MB_CAM_ETAT", 5)
	-- petite image : l'autre infrarouge ; en couleurs, le milieu grossi
	for _, q in ipairs({{2, 3, 2}, {3, 2, 2}, {1, 1, 2}, {1, 0, 1}, {0, 0, 0}}) do poser("MB_CAM_IMAGE", q[1]) poser("MB_PETIT", q[2]) voir("petite image "..q[1].." / "..q[2], #photos(), q[3]) voir("petite image "..q[1].." / "..q[2].." : message", ecrit("DAY TV  x3"), q[2] == 1) end
	poser("MB_PETIT", 0)
	-- chaque demi-cran des molettes montre une image et son fond, une seule teinte ; plus de lumière éclaircit en blanc chaud, assombrit en noir chaud
	local function teinte(e, x) local r, n = nil, 0 for _, q in ipairs(e.controllers) do if q[1] == "change_color_when_parameter_equal_to_number" and q[3] == x then r, n = q[4], n + 1 end end return r, n end
	for k, m in ipairs(CAMERA_BOULE.images) do poser("MB_CAM_IMAGE", k) for ctr = 1, 6, 0.5 do poser("TUR_CONTRASTE", ctr)
		local t, fonds, avant = photos(), 0, nil
		for _, e in ipairs(E) do if e.type == "ceMeshPoly" and e.element_params and e.element_params[1] == "MB_CAM_IMAGE" and visible(e) and teinte(e, k) then fonds = fonds + 1 end end
		voir("molette contraste "..ctr..", voie "..k.." : image et fond", #t * 10 + fonds, 11)
		for lum = -3, 3, 0.5 do poser("TUR_LUM", -lum) local g, n = teinte(t[1], lum) voir("molettes "..ctr.." / "..lum..", voie "..k, n == 1 and g * m.sens > 0 and (not avant or g * m.sens > avant), true) avant = g * m.sens end
	end end
	voir("miroirs du jeu : jamais touchés", bascules, 0)
	-- toile vide
	E = {} ordinaire(S.."Ecrans/TOILE_CAMERA/init.lua") voir("toile : hors écran", purposes[1], render_purpose.BAKE) voir("toile : toujours dessinée", render_target_always, true) ordinaire(page_subsets[1]) voir("toile : rien de dessiné", #E == 1 and E[1].type, "ceSimple")
	dofile = ordinaire
end
print(essais.." essais, "..fautes.." faute(s)")
