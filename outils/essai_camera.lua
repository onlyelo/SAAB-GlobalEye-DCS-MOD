-- Essai hors jeu de la vraie caméra (Systems/camera_toile.lua, Systems/boule.lua, page EO TURRET) avec un faux module à la place de Systems/camera_native.lua.
-- "/g/DCS World/bin/luae.exe" outils/essai_camera.lua
local S = "mod/Cockpit/Scripts/"
dofile("outils/ecrans/lfs_faux.lua")
LockOn_Options = {script_path = S, common_script_path = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/", init_conditions = {birth_place = "AIR_HOT"}}
local P = {}
function get_param_handle(nom) P[nom] = P[nom] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[nom] end
local function v(nom) return P[nom] and P[nom].v end
local function poser(nom, x) get_param_handle(nom):set(x) end
function make_default_activity() end
function get_absolute_model_time() return 36000 end
function print_message_to_user() end
function create_sound_host() return {create_sound = function() return {play_once = function() end} end} end
function set_aircraft_draw_argument_value() end
local place, miroir, bascules = 5, {}, 0 -- place 5 : poste 4 ; le jeu garde un état des miroirs par place
function get_player_crew_index() return place end
function dispatch_action(_, c) if c == 1625 then miroir[place], bascules = not miroir[place], bascules + 1 end end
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
	m.genre = function(x) noter("genre", x) end
	m.voie = function(x) noter("voie", x) return x == "TV" or m.marche and m.depuis >= m.delai and m.etat_voulu == "active" and not m.sans_ir and not (m.sans_noir and x == "IR_CHAUD_NOIR") end -- comme la DLL : infrarouge refusé tant qu'elle n'est pas active
	m.pas = function(dt) noter("pas", dt) m.depuis = m.depuis + dt return m.genre_vu and m.genre_vu[1] or 0 end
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
local noir, sans_miroir = 0, 0 -- pas où l'écran n'aurait rien à montrer ; pas où l'image du miroir est affichée, miroir éteint
local assise, demarrage = 0, 0 -- demarrage : pas passés sans image, la vraie caméra se mettant en route
local function passer(s, page_fermee)
	for k = 1, s * 100 do
		BOU.update() TOI.update() if k % 5 == 0 then OPE.update() OPE.update() end
		if not page_fermee and v("PAGE_OP"..(place - 1)) == 4 and v("TUR_MODE") > 1.5 then
			local n = v("MB_CAM_IMAGE")
			if v("MB_IMAGE") ~= 1 or n < 0 or n > 6 then noir = noir + 1 end
			if n == 0 then demarrage = demarrage + 1 end
			if n > 2 and not (FAUX and FAUX.marche and FAUX.depuis >= FAUX.delai) then noir = noir + 1 end
			if n > 0 and n < 3 and not miroir[place] then sans_miroir = sans_miroir + 1 end
		end
	end
end
local function depart(module, voie)
	FAUX, miroir, noir, sans_miroir, journal, bascules = module, {}, 0, 0, {}, 0
	for _, k in ipairs({"MB_CAM_NATIVE", "MB_CAM_IR", "MB_CAM_ETAT", "MB_CAM_IMAGE", "MB_IMAGE", "ORD_CAM", "TUR_PETIT", "TUR_PIP", "TUR_LUM", "MB_CAM_VIE"}) do poser(k, 0) end
	poser("TUR_VOIE", voie or 1) poser("TUR_MODE", 2) poser("TUR_CHAMP", 10) poser("TUR_CAP", 0) poser("TUR_SITE_FIN", 0)
	BOU, TOI = charger("BOULE"), charger("CAMERA_TOILE")
	passer(0.5, true) -- arrivée à la place
	noir, sans_miroir, demarrage = 0, 0, 0
end
local function R() TOU.SetCommand(cmd.T_EO_VOIE, 1) TOU.SetCommand(cmd.T_EO_VOIE, 0) end
for i = 1, 5 do poser("ALIM_ECRAN_OP_"..i, 1) end
for _, k in ipairs({"ALIM_BARRE_1", "ALIM_BARRE_2", "ALIM_BARRE_SEC", "CDE_OPTRONIQUE_MISSION"}) do poser(k, 1) end
OPE.post_initialize() OPE.SetCommand(cmd.OP4_ALIM, 1) OPE.SetCommand(cmd.OP4_PAGE_OPTRO, 1)
for _ = 1, 400 do OPE.update() end
voir("poste 4 sur la page de la tourelle", v("PAGE_OP4"), 4)
local function sans_coupure(titre, reste) voir(titre.." : démarrage de 4 s au plus", demarrage <= (reste or 400), true) voir(titre.." : jamais d'image vide", noir, 0) voir(titre.." : miroir jamais montré éteint", sans_miroir <= 1, true) end

-- 1. module absent : comme avant
depart(nil) passer(5) voir("absente : image du miroir", v("MB_CAM_IMAGE"), 1) voir("absente : état", v("MB_CAM_ETAT"), 1) voir("absente : pas d'infrarouge", v("MB_CAM_IR"), 0) voir("absente : miroir allumé une fois", bascules, 1)
R() passer(0.5) voir("absente : R, LOW LIGHT", v("MB_CAM_IMAGE"), 2) R() passer(0.5) voir("absente : R, retour en couleurs", v("TUR_VOIE") * 10 + v("MB_CAM_IMAGE"), 11) voir("absente : une seule ligne au journal", #journal, 1) sans_coupure("absente")

-- 2. module là, caméra impossible
depart(faux({etat_voulu = "indisponible"})) passer(5) voir("indisponible : miroir", v("MB_CAM_IMAGE"), 1) voir("indisponible : état", v("MB_CAM_ETAT"), 3) R() R() voir("indisponible : deux voies", v("TUR_VOIE"), 1) sans_coupure("indisponible")
depart(faux({refuse = true})) passer(11) voir("démarrage refusé : miroir", v("MB_CAM_IMAGE"), 1) voir("démarrage refusé : pas plus d'un essai toutes les 5 s", FAUX.appels.demarrer <= 3, true) passer(30) voir("démarrage refusé : abandonnée après trois", FAUX.appels.demarrer, 3) sans_coupure("démarrage refusé")

-- 3. caméra active
depart(faux()) passer(3) voir("active : image native", v("MB_CAM_IMAGE"), 3) voir("active : numéro de la toile", FAUX.demarrer_vu[1], CAMERA_BOULE.toile) voir("active : miroir jamais allumé", bascules, 0) voir("active : démarrage court", demarrage <= 60, true) voir("active : voie", FAUX.voie_vu[1], "TV") voir("active : infrarouge possible", v("MB_CAM_IR"), 2) voir("active : champ", FAUX.champ_vu[1], 10) voir("active : pas", FAUX.pas_vu[1], 0.01)
poser("TUR_CAP", 40) poser("TUR_SITE_FIN", -30) poser("TUR_CHAMP", 2) passer(4) voir("visée à droite : azimut négatif", FAUX.viser_vu[1], -40) voir("visée en bas : site négatif", FAUX.viser_vu[2], -30) voir("à plat : pas de roulis", FAUX.viser_vu[3], 0) voir("zoom", FAUX.champ_vu[1], 2)
poser("TUR_CAP", 0) poser("TUR_SITE_FIN", 0) roulis = 20 passer(4) voir("incliné à droite, vers l'avant : contre-roulis", FAUX.viser_vu[3], -20) voir("horizon droit : repères droits", v("MB_ROULIS_VU"), 0)
R() passer(0.5) voir("LOW LIGHT : vraie caméra", v("MB_CAM_IMAGE"), 6) voir("LOW LIGHT : horizon droit", v("MB_ROULIS_VU"), 0) roulis = 0
passer(4) voir("LOW LIGHT : caméra allumée, miroir éteint", FAUX.marche and not miroir[5], true) voir("LOW LIGHT : ordre", FAUX.voie_vu[1], "TV") voir("LOW LIGHT : infrarouge toujours possible", v("MB_CAM_IR"), 2)
R() passer(0.5) voir("IR chaud blanc", v("TUR_VOIE") * 10 + v("MB_CAM_IMAGE"), 34) voir("IR chaud blanc : ordre", FAUX.voie_vu[1], "IR_CHAUD_BLANC") voir("IR : miroir jamais allumé", bascules, 0)
R() passer(0.5) voir("IR chaud noir", v("TUR_VOIE") * 10 + v("MB_CAM_IMAGE"), 45) voir("IR chaud noir : ordre", FAUX.voie_vu[1], "IR_CHAUD_NOIR") R() passer(0.5) voir("retour en couleurs", v("MB_CAM_IMAGE"), 3)
poser("TUR_VOIE", 3) TOU.SetCommand(cmd.T_EO_INCRUSTER, 1) TOU.SetCommand(cmd.T_EO_INCRUSTER, 0) passer(1.5) voir("petite image sous l'infrarouge : aucune, pas de miroir", v("MB_PETIT") + (miroir[5] and 10 or 0), -1) TOU.SetCommand(cmd.T_EO_ECHANGER, 1) TOU.SetCommand(cmd.T_EO_ECHANGER, 0) passer(0.5) voir("échanger depuis l'infrarouge", v("TUR_VOIE"), 1) voir("petite image à côté des couleurs : LOW LIGHT, même caméra", v("MB_PETIT") + (miroir[5] and 10 or 0), 6) TOU.SetCommand(cmd.T_EO_INCRUSTER, 1) TOU.SetCommand(cmd.T_EO_INCRUSTER, 0) sans_coupure("active")
-- prise en main : un poste qui n'a pas la caméra ne change pas la voie
poser("ORD_CAM", 2) local avant = v("TUR_VOIE") R() voir("caméra tenue par le poste 2 : voie inchangée", v("TUR_VOIE"), avant) poser("ORD_CAM", 4)
-- page fermée, place quittée, tourelle éteinte : plus rien n'est dessiné
OPE.SetCommand(cmd.OP4_PAGE_AIR, 1) passer(4) voir("page fermée : caméra éteinte", FAUX.marche, false) voir("page fermée : miroir éteint", miroir[5] or false, false) local n = FAUX.appels.demarrer passer(5) voir("page fermée : elle le reste", FAUX.appels.demarrer, n)
OPE.SetCommand(cmd.OP4_PAGE_OPTRO, 1) passer(2) voir("page rouverte : image native", v("MB_CAM_IMAGE"), 3)
place = 0 passer(4) voir("place du pilote : caméra éteinte", FAUX.marche, false) voir("place du pilote : pas d'image", v("MB_IMAGE"), 0) place = 5 passer(3, true) voir("de retour au poste", v("MB_CAM_IMAGE"), 3)
poser("TUR_MODE", 1) passer(0.1) voir("tourelle éteinte : caméra éteinte", FAUX.marche, false) poser("TUR_MODE", 2) passer(2, true) voir("tourelle rallumée", v("MB_CAM_IMAGE"), 3)

-- 4. active puis perdue, puis revenue
depart(faux(), 3) passer(2) voir("IR montré", v("MB_CAM_IMAGE"), 4) FAUX.etat_voulu = "indisponible" passer(0.03) voir("perdue : miroir aussitôt", v("MB_CAM_IMAGE"), 1) voir("perdue : miroir rallumé", miroir[5], true) voir("perdue : plus d'infrarouge", v("MB_CAM_IR"), 0) R() voir("perdue : R quitte l'infrarouge", v("TUR_VOIE"), 1)
FAUX.etat_voulu = "active" passer(2) voir("revenue : image native", v("MB_CAM_IMAGE"), 3) voir("perdue : deux pas au plus avant le miroir", noir <= 2 and sans_miroir <= 2, true) voir("revenue : miroir éteint", miroir[5], false)
-- la nuit, lumière amplifiée : sans caméra, l'infrarouge demandé par un autre poste retombe sur LOW LIGHT
depart(nil, 3) poser("TUR_LUM", 3) passer(1) voir("IR demandé ailleurs, absent ici : LOW LIGHT", v("MB_CAM_IMAGE"), 2) poser("TUR_LUM", 0)
-- départ en LOW LIGHT : l'infrarouge est essayé tout seul, la caméra reste
depart(faux(), 2) passer(1) voir("départ de nuit : infrarouge possible", v("MB_CAM_IR"), 2) voir("départ de nuit : image amplifiée", v("MB_CAM_IMAGE"), 6) passer(4) voir("départ de nuit : caméra gardée, jamais de miroir", FAUX.marche and bascules == 0, true) R() voir("départ de nuit : R passe à l'infrarouge", v("TUR_VOIE"), 3)
-- infrarouge demandé avant que la caméra marche : jamais de passage par les couleurs natives
do depart(nil, 3) FAUX = faux() TOI = charger("CAMERA_TOILE") local couleurs = 0 for _ = 1, 200 do passer(0.01) if v("MB_CAM_IMAGE") == 3 then couleurs = couleurs + 1 end end voir("IR au départ", v("MB_CAM_IMAGE"), 4) voir("IR au départ : pas d'éclair en couleurs", couleurs, 0) sans_coupure("IR au départ") end
-- chaud noir refusé seul : trois voies
depart(faux({sans_noir = true}), 3) passer(2) voir("chaud noir refusé : chaud blanc montré", v("MB_CAM_IMAGE") * 10 + v("MB_CAM_IR"), 41) R() passer(0.5) voir("chaud noir refusé : R saute au DAY TV", v("TUR_VOIE"), 1) poser("TUR_VOIE", 4) passer(0.5) voir("chaud noir demandé ailleurs : chaud blanc, écrit comme tel", v("MB_CAM_IMAGE"), 4)
-- infrarouge refusé par le module
depart(faux({sans_ir = true}), 3) passer(2) voir("IR refusé : couleurs", v("MB_CAM_IMAGE"), 3) voir("IR refusé : plus proposé", v("MB_CAM_IR"), 0)

-- 5. chaque fonction plante au milieu du vol
for _, f in ipairs({"viser", "champ", "pas", "etat", "voie", "arreter", "demarrer"}) do
	depart(faux({plante = f == "demarrer" and f or nil})) if f == "demarrer" then passer(1) else passer(2) voir(f..", avant", v("MB_CAM_IMAGE"), 3) end
	noir, sans_miroir, FAUX.plante = 0, 0, f
	if f == "voie" then poser("TUR_VOIE", 3) elseif f == "arreter" then poser("PAGE_OP4", 1) for _ = 1, 500 do BOU.update() TOI.update() end poser("PAGE_OP4", 4) end
	local bon, e = pcall(passer, 1) voir(f.." plante : rien ne casse", bon and "" or e, "") voir(f.." plante : miroir", v("MB_CAM_IMAGE") < 3 and miroir[5], true) voir(f.." plante : état", v("MB_CAM_ETAT"), 3) voir(f.." plante : pas d'infrarouge", v("MB_CAM_IR"), 0) voir(f.." plante : pas de trou", noir <= 2 and sans_miroir <= 2, true)
	local q = FAUX.appels[f] passer(20) voir(f.." plante : abandonnée", FAUX.appels[f], q)
	FAUX.plante = nil poser("TUR_VOIE", 1) poser("TUR_MODE", 1) passer(0.2) poser("TUR_MODE", 2) passer(2) voir(f.." : tourelle éteinte puis rallumée, nouvel essai", v("MB_CAM_IMAGE"), 3)
end
-- le système lui-même s'arrête : la boule ne l'attend pas
depart(faux()) passer(2) voir("système vivant", v("MB_CAM_IMAGE"), 3) for _ = 1, 100 do BOU.update() end voir("système figé : miroir", v("MB_CAM_IMAGE") + (miroir[5] and 10 or 0), 11)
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
			if v("MB_AVANT_IMAGE") == 0 and not miroir[place] then trous = trous + 1 end
			if v("MB_AVANT_IMAGE") == 1 and not FAUX.avant.marche then trous = trous + 1 end end end return trous end
	depart(faux()) local a = FAUX.avant devant(0, 0, 4) voir("VTH éteinte : caméra éteinte", a.marche, false) voir("VTH éteinte : miroir éteint", miroir[0] or false, false)
	voir("VTH : pas de trou", devant(0, 1, 3) <= 31, true) voir("VTH : vraie image", v("MB_AVANT_IMAGE"), 1) voir("VTH : miroir jamais allumé", miroir[0] or false, false)
	voir("VTH : sa toile, celle de la boule", a.demarrer_vu[1] * 10 + a.demarrer_vu[2], CAMERA_AVANT.toile * 10 + CAMERA_BOULE.toile) voir("VTH : fixe", a.demarrer_vu[3].fixe, 1) voir("VTH : infrarouge", a.demarrer_vu[3].voie, 1)
	voir("VTH : droit devant", a.viser_vu[1] + a.viser_vu[2] + a.viser_vu[3], 0) voir("VTH : dans l'optique du nez", a.viser_vu[4][1], 13.43) voir("VTH : champ", math.tan(math.rad(a.champ_vu[1] / 2)), CAMERA_BORDS.d) voir("VTH : boule éteinte", FAUX.marche, false)
	devant(1, 1, 2) voir("copilote : même optique", a.viser_vu[4][1], 13.43) voir("copilote : vraie image", v("MB_AVANT_IMAGE"), 1)
	devant(1, 0, 4) voir("VTH éteinte : tout éteint", a.marche, false) voir("VTH éteinte : miroir aussi", miroir[1] or false, false)
	place = 5 passer(5, true) voir("au poste : la boule, pas l'avant", v("MB_CAM_IMAGE") * 10 + (a.marche and 1 or 0), 30)
	devant(0, 1, 5) a.etat_voulu = "indisponible" devant(0, 1, 0.02) voir("perdue : miroir aussitôt", v("MB_AVANT_IMAGE") + (miroir[0] and 10 or 0), 10) a.etat_voulu = "active" devant(0, 1, 2) voir("revenue", v("MB_AVANT_IMAGE"), 1)
	for _ = 1, 100 do BOU.update() end voir("système figé : miroir", v("MB_AVANT_IMAGE") + (miroir[0] and 10 or 0), 10)
	for _, f in ipairs({"viser", "champ", "pas", "etat", "demarrer"}) do
		devant(0, 0, 4) depart(faux()) a = FAUX.avant if f ~= "demarrer" then devant(0, 1, 2) end a.plante = f devant(0, 1, 2) voir("avant, "..f.." plante : miroir", v("MB_AVANT_IMAGE") + (miroir[0] and 10 or 0), 10) voir("avant, "..f.." plante : la boule garde la sienne", FAUX.appels[f == "demarrer" and "pas" or f] ~= nil or f ~= "pas", true)
		a.plante = nil devant(0, 0, 1) devant(0, 1, 3) voir("avant, "..f.." : éteinte puis rallumée, nouvel essai", v("MB_AVANT_IMAGE"), 1)
	end
	devant(0, 0, 4) depart(faux({avant_refuse = true})) devant(0, 1, 30) voir("avant refusée : trois essais", FAUX.avant.appels.demarrer, 3) voir("avant refusée : miroir", miroir[0], true)
	devant(0, 0, 1) place = 5
end
-- partage : rien de nouveau ne voyage
do
	dofile(S.."reseau_liste.lua") local vu = 0 for _, n in ipairs(LISTE_RESEAU) do if n:find("^MB_") then vu = vu + 1 end end voir("partage : aucune valeur locale", vu, 0)
	local connus = {} for _, n in ipairs(LISTE_RESEAU) do connus[n] = true end for _, n in ipairs({"TUR_VOIE", "TUR_CAP", "TUR_SITE_FIN", "TUR_CHAMP", "TUR_BX"}) do voir("partage : "..n, connus[n], true) end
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
	poser("PAGE_OP4", 4) poser("MB_IMAGE", 1) poser("CDE_OPTRONIQUE_MISSION", 1) poser("TUR_CONTRASTE", 4) poser("TUR_LUM", 0) poser("TUR_PETIT", 0)
	for k, m in ipairs(CAMERA_BOULE.images) do for demande = 1, 4 do
		poser("MB_CAM_IMAGE", k) poser("TUR_VOIE", demande) poser("MB_CAM_ETAT", k > 2 and 5 or 3)
		local images, ir, source = {}, false, {}
		for _, e in ipairs(E) do if visible(e) then
			if e.type == "ceTexPoly" and (e.material == "mirrors" or tostring(e.material):find("^mfd")) then images[#images + 1] = e.material end
			if e.value and e.value:find("^IR ") then ir = true end if e.value and e.value:find("^SOURCE") then source[#source + 1] = e.value end
		end end
		voir("page, image "..k..", voie "..demande.." : une image", #images, 1) voir("page, image "..k.." : texture", images[1], m.texture) voir("page, image "..k.." : IR écrit", ir, m.voie > 2) voir("page, image "..k.." : source", table.concat(source, "+"), k > 2 and "SOURCE: CAMERA" or "SOURCE: MIRROR")
	end end
	-- petite image : la vraie caméra elle aussi ; à côté de l'infrarouge, un message
	for _, q in ipairs({{3, 6, 2, 0}, {6, 3, 2, 0}, {4, -1, 1, 1}, {1, 2, 2, 0}, {0, 0, 0, 0}}) do
		poser("MB_CAM_IMAGE", q[1]) poser("MB_PETIT", q[2]) local n, miroirs, mot = 0, 0, 0
		for _, e in ipairs(E) do if visible(e) then if e.type == "ceTexPoly" then if e.material == "mirrors" then miroirs = miroirs + 1 elseif tostring(e.material):find("^mfd") then n = n + 1 end end if e.value == "NO SECOND PICTURE WITH IR" then mot = mot + 1 end end end
		voir("petite image "..q[1].." / "..q[2], (n + miroirs) * 10 + mot, q[3] * 10 + q[4]) voir("petite image "..q[1].." / "..q[2].." : miroirs", miroirs, q[1] == 1 and 2 or 0)
	end
	poser("MB_PETIT", 0)
	-- genre TV : demandé à la caméra, rendu à la page ; module absent : 0, sans erreur
	depart(faux()) poser("TUR_GENRE", 4) passer(3) voir("genre TV : transmis", v("MB_CAM_GENRE"), 4) poser("TUR_GENRE", 0) passer(0.5) voir("genre TV : rendu", v("MB_CAM_GENRE"), 0)
	depart(nil) passer(2) voir("module absent : genre 0", v("MB_CAM_GENRE"), 0)
	-- chaque demi-cran des molettes montre une image, une seule
	poser("MB_CAM_IMAGE", 3) poser("TUR_VOIE", 1) poser("MB_CAM_ETAT", 5)
	for ctr = 1, 6, 0.5 do poser("TUR_CONTRASTE", ctr) for lum = -3, 3, 0.5 do
		local n, teinte = 0, 0
		for _, e in ipairs(E) do if e.type == "ceTexPoly" and tostring(e.material):find("^mfd") and visible(e) then n = n + 1 for _, q in ipairs(e.controllers) do if q[1] == "change_color_when_parameter_equal_to_number" and q[3] == lum then teinte = teinte + 1 end end end end
		voir("molettes "..ctr.." / "..lum..": une image, une teinte", n * 10 + teinte, 11)
	end end
	-- toile vide
	E = {} ordinaire(S.."Ecrans/TOILE_CAMERA/init.lua") voir("toile : hors écran", purposes[1], render_purpose.BAKE) voir("toile : toujours dessinée", render_target_always, true) ordinaire(page_subsets[1]) voir("toile : rien de dessiné", #E == 1 and E[1].type, "ceSimple")
	dofile = ordinaire
end
print(essais.." essais, "..fautes.." faute(s)")
