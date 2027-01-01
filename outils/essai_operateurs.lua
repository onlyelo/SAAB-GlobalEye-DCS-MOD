-- Essai hors jeu des consoles des opérateurs, avec des pistes simulées selon docs/CONTRAT_CAPTEURS.md.
-- "/g/DCS World/bin/luae.exe" outils/essai_operateurs.lua [fichier d'état pour outils/ecrans/apercu_jeu.lua]
dofile("outils/ecrans/lfs_faux.lua")
local S = "mod/Cockpit/Scripts/"
LockOn_Options = {script_path = S, common_script_path = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/", init_conditions = {birth_place = "AIR_HOT"}}
local P, ecritures = {}, 0
function P_() return P end
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(nom) P[nom] = P[nom] or {v = 0, set = function(s, v) CONTROLE(nom, v) ecritures = ecritures + 1 s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[nom] end
function make_default_activity() end
function get_absolute_model_time() return 36000 end
local place, messages, sons = 2, {}, 0
function get_player_crew_index() return place end
function print_message_to_user(t) messages[#messages + 1] = t end
function create_sound_host() return {create_sound = function() return {play_once = function() sons = sons + 1 end} end} end
function dispatch_action() end
function set_aircraft_draw_argument_value() end
dofile(S.."devices.lua")

-- Systèmes chargés à part, comme dans le jeu, et capables de s'envoyer des gestes.
local fautes, essais, systemes = 0, 0, {}
local function charger(nom)
	local monde, objet = setmetatable({}, {__index = _G}), {listen_command = function() end}
	monde._G = monde
	monde.GetSelf = function() return objet end
	monde.GetDevice = function(id) return systemes[id].objet end
	monde.dofile = function(f) local l = assert(loadfile(f)) setfenv(l, monde) local r = {l()} if f:find("reglages_capteurs") then monde.SOURCE_D_ESSAI = true monde.JOURNAL_CAPTEURS = false end return unpack(r) end
	function objet:performClickableAction(id, v) monde.SetCommand(id, v) end
	function objet:SetCommand(id, v) monde.SetCommand(id, v) end
	systemes[devices[nom]] = {monde = monde, objet = objet}
	monde.dofile(S.."Systems/"..nom:lower()..".lua")
	if nom == "OPERATEURS" then local pas = monde.update monde.update = function() pas() pas() end end -- 40 pas par seconde
	return monde
end
local OPE = charger("OPERATEURS")
local TOU = charger("TOUCHES")
local cmd = OPE.device_commands
local function v(nom) return P[nom] and P[nom].v end
local function poser(nom, x) get_param_handle(nom):set(x) end
local function voir(titre, lu, attendu)
	essais = essais + 1
	local bon = type(lu) == "number" and type(attendu) == "number" and math.abs(lu - attendu) < 0.01 or lu == attendu
	if not bon then fautes = fautes + 1 print("FAUTE "..titre.." : "..tostring(lu).." au lieu de "..tostring(attendu)) end
end
local function passer(s) for _ = 1, s * 20 do OPE.update() end end
local function clic(nom, x) OPE.SetCommand(cmd[nom], x or 1) if not x then OPE.SetCommand(cmd[nom], 0) end passer(0.5) end
local function tenir(nom) OPE.SetCommand(cmd[nom], 1) passer(0.5) end -- touche qui reste enfoncée
local function cran(poste, n) for _ = 1, math.abs(n) do OPE.SetCommand(cmd["OP"..poste.."_RAD_CANAL"], n > 0 and 0.05 or -0.05) end passer(0.5) end
local function touche(nom, garder) TOU.SetCommand(cmd["T_OP_"..nom], 1) if garder then passer(garder) end TOU.SetCommand(cmd["T_OP_"..nom], 0) passer(0.5) end

-- avion au cap vrai 90 (magnétique 95), radar en route
for k, x in pairs({ALIM_BARRE_1 = 1, ALIM_BARRE_2 = 1, ALIM_BARRE_SEC = 1, NAV_CAP = math.rad(95), NAV_ECART_MAG = 5, NAV_ALT = 30000, NAV_PORTEE = 40, TUR_CHAMP = 20, TUR_AZ = 0, TUR_SITE = 0, TUR_AZ_FIN = 0, TUR_SITE_FIN = 0, TUR_MODE = 2, TUR_LAT = "N42 10.80", TUR_LON = "E042 28.80", L16_NB = 3, L16_ETAT = 2}) do poser(k, x) end
local function piste(k, id, cat, num, est, nord, alt, vit, rte, src, nom)
	for c, x in pairs({ID = id, CAT = cat, NUM = num, X = est * 1852, Y = nord * 1852, ALT = alt, VIT = vit, RTE = rte, AGE = 2, SRC = src, NOM = nom}) do poser("PST"..k.."_"..c, x) end
end
piste(1, 1, 1, 101, 40, 0, 28000, 450, 270, 1, "UNK")        -- droit devant
piste(2, 2, 1, 102, 0, -80, 22000, 420, 0, 9, "F-16C")       -- 80 NM à droite
piste(3, 3, 1, 103, 120, 60, 31000, 510, 225, 5, "SU-27")
piste(4, 4, 2, 104, 60, -40, 0, 18, 90, 2, "TANKER")
piste(5, 1, 3, 105, 30, 20, 900, 25, 180, 2, "UNK")
piste(6, 2, 1, 106, 230, 0, 30000, 400, 90, 8, "1234")       -- hors portée ; nom tout en chiffres
poser("PST_NB", 6)
for c, x in pairs({ETAT = 1, REL = 35, NOM = "SA-10", FORCE = 0.4}) do poser("ESM1_"..c, x) end
for c, x in pairs({ETAT = 3, REL = -100, NOM = "SA-6", FORCE = 0.9}) do poser("ESM2_"..c, x) end
poser("ESM_NB", 2)
-- sites : direction seule (SA-10), utilisable (SA-6 qui tire), large et éteint (SA-11), reconnu à la caméra (SA-15). etat, nom, azimut vrai, milles, ellipse, zone, âge / 10, piste
local function site(k, etat, nom, az, d, ell, zone, age, num) for c, x in pairs({ETAT = etat, NOM = nom, X = math.cos(math.rad(az)) * d * 1852, Z = math.sin(math.rad(az)) * d * 1852, ELL = ell, ZONE = zone * 10, AGE = age, PISTE = num}) do poser("SIT"..k.."_"..c, x) end end
site(1, 213, "SA-6", 350, 40, 380685, 13.5, 0, 105) site(2, 111, "SA-10", 125, 0, 0, 64.8, 0, 0) site(3, 2, "SA-11", 60, 90, 1201530, 27, 24, 0) site(4, 4, "SA-15", 160, 60, 0, 6.5, 6, 0)
-- zones à fouiller au radar du sol : azimut vrai, milles, côté
for k, q in ipairs({{130, 50, 10}, {200, 70, 5}, {318, 95, 2}}) do poser("ZSOL"..k.."_T", q[3]) poser("ZSOL"..k.."_X", math.cos(math.rad(q[1])) * q[2] * 1852) poser("ZSOL"..k.."_Z", math.sin(math.rad(q[1])) * q[2] * 1852) end
OPE.post_initialize() TOU.post_initialize() passer(1)

voir("menu au départ : pistes", v("OPS1_MENU"), 3) voir("page air", v("PAGE_OP1"), 1) voir("pistes, air, mer et sol", v("EOP1_NB"), 6)
-- carte des postes : le nord en haut, 390 pixels pour la portée, milieu en (589, 447)
local function symbole(i, num) for k = 1, 44 do local P = "EOP"..i.."_S"..k if (v(P) or 0) > 0 and v(P.."N") == num then return k, v(P.."X"), v(P.."Y") end end return 0 end
do local k, x, y = symbole(1, 101) voir("inconnue à l'est : rangée avec les inconnus", k >= 1 and k <= 12, true) voir("inconnue à l'est : x", x, 97.5) voir("inconnue à l'est : y", y, 0) S1 = "EOP1_S"..k end
voir("sa vitesse vient vers nous", v(S1.."VX2") < 0, true)
do local k, x, y = symbole(1, 102) voir("ami au sud : rangé avec les amis", k, 13) voir("ami au sud : x", x, 0) voir("ami au sud : y", y, 195) end
voir("hors portée effacée", v("EOP1_S14"), 0) voir("nom en chiffres reste un texte", type(v("EOP1_L4NOM")), "string")
voir("page mer du poste 2", v("EOP2_NB"), 2) voir("sol en premier", v("EOP2_L1N"), 105)
voir("zones à fouiller : trois", v("EOP2_RZ1") + v("EOP2_RZ2") + v("EOP2_RZ3") + v("EOP2_RZ4"), 3) voir("zone : taille dite", v("EOP2_RZ1T"), "AREA 10 NM") voir("zone : côté de 10 milles", math.floor(math.sqrt((v("EOP2_RZ11X1") - v("EOP2_RZ11X2")) ^ 2 + (v("EOP2_RZ11Y1") - v("EOP2_RZ11Y2")) ^ 2) * 10 + 0.5) / 10, 24.4) voir("zone : pas sur la page AIR", v("EOP1_RZ1"), 0)
-- page SURF : un nouvel appui sur la touche, ou J, choisit MIX, SEA ou GROUND, pour ce poste seulement
voir("surf : tout au départ", v("OPS2_SURF"), 1)
clic("OP2_PAGE_MER", 0) voir("surf : navires seuls", v("EOP2_NB"), 1) voir("surf : le navire", v("EOP2_L1N"), 104) voir("surf : navires, pas de zone à fouiller", v("EOP2_RZ1"), 0) voir("surf : message", v("OPS2_MSG"), "SURFACE TRACKS SEA") voir("surf : l'autre est compté", v("EOP2_CACHES"), 1) voir("surf : la touche reste enfoncée", v("CDE_OP2_PAGE_MER"), 1)
place = 3 TOU.SetCommand(cmd.T_EO_SURF, 1) TOU.SetCommand(cmd.T_EO_SURF, 0) passer(0.5) voir("surf : véhicules seuls", v("EOP2_NB"), 1) voir("surf : le véhicule", v("EOP2_L1N"), 105)
clic("OP2_PAGE_AIR", 1) clic("OP2_PAGE_MER", 1) voir("surf : revenir à la page garde le choix", v("OPS2_SURF"), 3) voir("surf : les autres postes ne changent pas", v("OPS1_SURF"), 1)
clic("OP2_PAGE_MER", 0) voir("surf : de nouveau tout", v("EOP2_NB"), 2) voir("surf : rien de caché", v("EOP2_CACHES"), 0)
place = 2 TOU.SetCommand(cmd.T_EO_SURF, 1) TOU.SetCommand(cmd.T_EO_SURF, 0) passer(0.5) voir("surf : refusé ailleurs", v("OPS1_MSG"), "SURFACE PAGE ONLY") voir("surf : inchangé", v("OPS1_SURF"), 1) place = 2

-- écran et clavier cliquables : zones de 1360/30 x 892,5/34 pixels, codes envoyés comme le fait Systems/touches.lua
function sur_ecran(i, x, y, droit) OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], -(0.5 + ((droit and 1100 or 0) + math.floor(y / 26.25) * 30 + math.floor(x / 45.3333) + 1) * 0.0002)) OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], 0) passer(0.3) end
local TOUCHES = OPE.CLIC.TOUCHES
-- bouton visible dont l'ordre est celui-ci (mots de « fait »), touché en son milieu ; sans bouton : faute
function bouton(i, ...)
	local q, b0 = {...}, nil
	for _, g in ipairs(OPE.OP.groupes) do for _, b in ipairs(g.boutons) do
		if b.fait and b.fait[1] == q[1] and b.fait[2] == q[2] and (q[3] == nil or b.fait[3] == q[3]) then
			local x1, y1, x2, y2 = OPE.OP.place(b)
			if OPE.CLIC.sous(i, math.floor((x1 + x2) / 2 / 45.3333), math.floor((y1 + y2) / 2 / 26.25)) == b then b0 = b end
		end
	end end
	voir("bouton présent : "..table.concat({tostring(q[1]), tostring(q[2])}, " ")..", poste "..i, b0 ~= nil, true)
	if b0 then local x1, y1, x2, y2 = OPE.OP.place(b0) sur_ecran(i, (x1 + x2) / 2, (y1 + y2) / 2) end
end
function frapper(i, ...) for _, t in ipairs({...}) do for n, u in ipairs(TOUCHES) do if u == t then OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], -(0.5 + (2200 + n) * 0.0002)) OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], 0) break end end end passer(0.3) end
function taper_mot(i, s) for c in s:gmatch(".") do frapper(i, c) end end
do
	local g0 = {} for k, p in pairs(P) do g0[k] = p.v end
	do -- bullseye et zones de l'éditeur, comme si GlobalEyeZones.lua les envoyait
		local D, x, z = OPE.DESSINS, 0, 0
		if OPE.get_base_data then local d = OPE.get_base_data() if d and d.getSelfCoordinates then local a, _, b = d.getSelfCoordinates() x, z = a, b end end
		local b0, x0, z0 = v("EOP_BULL_ON"), v("EOP_BULL_X"), v("EOP_BULL_Z")
		D.lire(string.format("GEZ1|7|1|1|P,2,1,%d,%d,%d,%d,%d,%d;T,1,%d,%d,ZONE", x + 20000, z, x, z + 20000, x - 20000, z, x + 5000, z + 5000)) passer(1)
		voir("zone : dessinée au poste 1", v("EOP1_D2_1") == 1 and v("EOP1_D2_3") == 1, true) voir("zone : son nom", v("EOP1_DT1T"), "ZONE")
		bouton(1, "zones") voir("zones : cachées d'un clic", v("OPS1_DZ") == 1 and v("EOP1_D2_1") == 0, true) voir("zones : l'autre poste les garde", v("OPS2_DZ"), 0)
		frapper(1, "`") passer(0.5) voir("zones : remises au clavier", v("OPS1_DZ") == 0 and v("EOP1_D2_1") == 1, true)
		D.lire("GEZ1|8|1|1|") passer(1) voir("zones : mission sans dessin", v("EOP1_D2_1"), 0)
		P.EOP_BULL_ON.v, P.EOP_BULL_X.v, P.EOP_BULL_Z.v = b0, x0, z0
	end
	sur_ecran(1, 686, 447) voir("clic : inconnue devant choisie", v("OPS1_SEL"), 101) voir("clic : pas encore de BRAA", v("EOP1_BR"), 0)
	sur_ecran(1, 589, 642) voir("clic : seconde piste", v("OPS1_SEL"), 102) voir("clic : la première devient la référence", v("OPS1_REF"), 101) voir("BRAA affiché", v("EOP1_BR"), 1)
	voir("BRAA : titre", v("EOP1_BRT"), "TRK 101 TO TRK 102") voir("BRAA : relèvement et distance", v("EOP1_BRV"), "212/89") voir("BRAA : aspect", tostring(v("EOP1_BRA")):find("HOT") ~= nil or tostring(v("EOP1_BRA")):find("FLANK") ~= nil, true)
	voir("BRAA : trait de l'une", math.abs(v("EOP1_BTX1") - 97.5) < 1 and math.abs(v("EOP1_BTY1")) < 1, true) voir("BRAA : à l'autre", math.abs(v("EOP1_BTX2")) < 1 and math.abs(v("EOP1_BTY2") + 195) < 1, true)
	voir("BRAA : sans bullseye reçu", v("EOP1_BRB") + v("EOP1_BUM"), 0) voir("BRAA : liste raccourcie", v("EOP1_L5"), 0)
	-- interception : 101 à 450 kt vers 102 qui monte au nord à 420 kt ; la rencontre est au même instant pour les deux
	do
		local t, vit, e, n = OPE.CLIC.interception({X = 40 * 1852, Y = 0, VIT = 450, RTE = 270}, {X = 0, Y = -80 * 1852, VIT = 420, RTE = 0})
		voir("interception : distance parcourue juste", math.abs(math.sqrt(e * e + n * n) - vit * 0.514444 * t) < 5, true) voir("interception : la cible y est", math.abs(-80 * 1852 + 420 * 0.514444 * t - n) < 5 and math.abs(e + 40 * 1852) < 1, true)
		t = OPE.CLIC.interception({X = 0, Y = 0, VIT = 300, RTE = 0}, {X = 0, Y = 50 * 1852, VIT = 500, RTE = 0}) voir("interception : cible qui s'éloigne plus vite, impossible", t, nil)
		t, vit = OPE.CLIC.interception({X = 0, Y = 0, VIT = 0, RTE = 0}, {X = 0, Y = 60 * 1852, VIT = 450, RTE = 180}) voir("interception : face à face, 60 NM à 900 kt en 4 min", math.abs(t - 240) < 1 and vit == 450, true)
	end
	voir("interception : affichée", v("EOP1_ITE"), 1) voir("interception : trait et point", v("EOP1_IT") + v("EOP1_IP"), 2)
	poser("EOP_BULL_X", 10 * 1852) poser("EOP_BULL_Z", 40 * 1852) poser("EOP_BULL_ON", 1) passer(0.3)
	voir("bullseye : repère à l'est, un peu au nord", v("EOP1_BU") == 1 and math.abs(v("EOP1_BUX") - 97.5) < 0.5 and math.abs(v("EOP1_BUY") + 24.375) < 0.5, true) voir("bullseye : notre place", v("EOP1_BUMT"), "BULL 261/41") voir("bullseye : la piste", v("EOP1_BUST"), "BULL 209/98") voir("bullseye : la référence", v("EOP1_BRB1"), "BULL 185/10")
	sur_ecran(1, 881, 301, true) voir("clic droit : référence fixée", v("OPS1_REF"), 103) sur_ecran(1, 686, 447) voir("clic droit : elle reste quand on change de piste", v("OPS1_REF") * 1000 + v("OPS1_SEL"), 103101)
	sur_ecran(1, 230, 600, true) voir("clic droit dans le vide : effacé", v("EOP1_BR"), 0)
	sur_ecran(1, 300, 600) voir("clic dans le vide : curseur", v("OPS1_CUR"), 1) voir("curseur au bon endroit", math.abs(v("OPS1_CX") + 289) < 23 and math.abs(v("OPS1_CY") - 153) < 14, true) frapper(1, "ESC") voir("ESC : curseur rangé", v("OPS1_CUR"), 0)
	sur_ecran(1, 1200, 19.5 * 26.25) voir("clic dans la liste : première ligne", v("OPS1_SEL"), v("EOP1_L1N"))
	-- onglets, luminosité, radios
	sur_ecran(1, 7.5 * 45.33, 20) voir("onglet SURF", v("PAGE_OP1"), 2) sur_ecran(1, 5.5 * 45.33, 20) voir("onglet AIR", v("PAGE_OP1"), 1)
	do local a = v("CDE_OP1_LUM_ECRAN") sur_ecran(1, 2.5 * 45.33, 20) voir("luminosité moins", v("CDE_OP1_LUM_ECRAN"), a - 0.1) sur_ecran(1, 4.5 * 45.33, 20) voir("luminosité plus", v("CDE_OP1_LUM_ECRAN"), a) end
	bouton(1, "direct", 92) voir("bandeau audio ouvert", v("EOP1_BANDE"), 1) bouton(1, "menu", "RAD_COM") voir("onglet RADIO", v("OPS1_MENU"), 1) sur_ecran(1, 1150, 380) voir("radio choisie : VHF 2", v("OPS1_RADIO"), 2) bouton(1, "radio", 4) voir("radio choisie : UHF 1", v("OPS1_RADIO"), 4)
	taper_mot(1, "251000") frapper(1, "ENTER") voir("clavier : fréquence", v("ORD_FREQ2"), 251000) voir("clavier : fréquence dite", v("OPS1_MSG"), "UHF 1 SET 251.000")
	taper_mot(1, "127.500") frapper(1, "ENTER") voir("clavier : avec un point", v("ORD_FREQ2"), 127500) taper_mot(1, "140.000") frapper(1, "ENTER") voir("clavier : hors bande refusée", v("ORD_FREQ2"), 127500) frapper(1, "ESC")
	bouton(1, "emettre", 1) voir("émettre sur VHF 1", v("OPS1_EMIS"), 1) voir("émettre : dit", v("OPS1_MSG"), "TRANSMIT ON VHF 1")
	bouton(1, "menu", "RAD_MENU") voir("onglet ACTIONS", v("OPS1_MENU"), 4) sur_ecran(1, 28 * 45.33, 340) voir("onglet STATION", v("OPS1_MENU"), 6) sur_ecran(1, 19 * 45.33, 340) voir("onglet LIST", v("OPS1_MENU"), 3)
	-- casque, radios, lampes, chrono, oxygène, alerte : tout se fait à l'écran
	do
		local g = {} for _, n in ipairs({"AUD_VHF1", "AUD_UHF1"}) do g[n] = v("CDE_OP1_"..n) end
		for _, q in ipairs({{1, 1}, {4, 1}, {1, 0}, {4, 0}}) do local n = OPE.OP.ecoutes[q[1]][1] poser("CDE_OP1_"..n, 1 - q[2]) bouton(1, "bascule", n) voir("écoute "..n.." d'un clic", v("CDE_OP1_"..n), q[2]) end
		for _, n in ipairs({"AUD_VEILLE", "AUD_ECOUTE", "AUD_EMISSION", "INT_L1", "INT_L2", "INT_L3", "INT_L4", "OXYGENE", "AUD_LAMPE", "AUD_VOL", "INT_VOL", "HAUT_LUM"}) do g[n] = v("CDE_OP1_"..n) end
		bouton(1, "geste", "AUD_EMISSION") voir("TRANSMIT", v("EOP1_MODE"), 3) bouton(1, "geste", "AUD_ECOUTE") voir("LISTEN", v("EOP1_MODE"), 2) bouton(1, "geste", "AUD_VEILLE") voir("STBY", v("EOP1_MODE"), 1)
		for k = 1, 4 do bouton(1, "geste", "INT_L"..k) voir("interphone "..k, v("EOP1_LIGNE"), k) end
		bouton(1, "appel") voir("CALL : appel lancé", v("APPEL_OP1"), 1) bouton(1, "appel") voir("CALL : arrêté", v("APPEL_OP1"), 0)
		poser("CDE_OP1_OXYGENE", 0) bouton(1, "oxygene") voir("oxygène 100", v("EOP1_OXY"), 1) bouton(1, "oxygene") voir("oxygène secours", v("EOP1_OXY"), 2) bouton(1, "oxygene") voir("oxygène normal", v("EOP1_OXY"), 0)
		poser("S_CAB_ALT", 20000) passer(0.3) voir("cabine haute : mettre le masque", v("EOP1_MASQUE"), 1) bouton(1, "oxygene") voir("masque mis", v("EOP1_MASQUE"), 0) poser("S_CAB_ALT", 6000) bouton(1, "oxygene") bouton(1, "oxygene")
		bouton(1, "menu", "station") bouton(1, "coup", "CHRONO_RAZ") bouton(1, "coup", "CHRONO") passer(3) voir("chrono parti", v("CHRONO_OP1") >= 2, true) bouton(1, "coup", "CHRONO") bouton(1, "coup", "CHRONO_RAZ") passer(1) voir("chrono arrêté à zéro", v("CHRONO_OP1"), 0)
		poser("CDE_OP1_AUD_VOL", 0.5) bouton(1, "regler", "AUD_VOL", 0.1) voir("casque plus fort", v("CDE_OP1_AUD_VOL"), 0.6) bouton(1, "regler", "AUD_VOL", -0.1) voir("casque moins fort", v("CDE_OP1_AUD_VOL"), 0.5)
		poser("CDE_OP1_HAUT_LUM", 0) bouton(1, "regler", "HAUT_LUM", -0.1) voir("lampe : pas sous zéro", v("CDE_OP1_HAUT_LUM"), 0) bouton(1, "regler", "HAUT_LUM", 0.1) voir("lampe : écrite", v("EOP1_LUM2"), 10)
		bouton(1, "geste", "OXYGENE", 0.2) voir("oxygène secours direct", v("EOP1_OXY"), 2) bouton(1, "geste", "OXYGENE", 0) voir("oxygène normal direct", v("EOP1_OXY"), 0)
		bouton(1, "alerte") voir("alerte : un appui ne suffit pas", v("ALERTE_OP"), 0) voir("alerte : dit", v("OPS1_MSG"), "TOUCH AGAIN: GENERAL ALERT") bouton(1, "alerte") voir("alerte : deux appuis", v("ALERTE_OP"), 1) bouton(1, "alerte") voir("alerte : arrêtée", v("ALERTE_OP"), 0) passer(8)
		bouton(1, "alerte") passer(8) bouton(1, "alerte") voir("alerte : trop tard, il faut recommencer", v("ALERTE_OP"), 0) passer(8)
		for n, x in pairs(g) do poser("CDE_OP1_"..n, x) end bouton(1, "menu", "RAD_DATA") passer(0.5) sons = 0
	end
	-- tous les boutons : chacun cliqué en 9 points, aux cinq postes, sur chaque page et chaque menu ; le bon ordre part, une seule fois
	do
		local OP, CLIC, prete = OPE.OP, OPE.CLIC, nil
		for _, f in pairs(CLIC) do if type(f) == "function" then for n = 1, 60 do local nom, val = debug.getupvalue(f, n) if not nom then break end if nom == "O" and val.actions then prete = val end end end end
		voir("menu : lignes sur la grille", OP.zone, 1360 * 0.42 / 0.64 / CLIC.RANGEES)
		-- la liste elle-même : ordres connus, place dans l'écran, texte qui tient
		for _, nom in ipairs(OP.actions) do voir("action connue : "..nom, type(prete.actions[OP.action[nom]]), "function") end
		local noms = {} for _, g in ipairs(OP.groupes) do for _, b in ipairs(g.boutons) do
			local t = (b.t or "ligne").." "..b.c.."/"..b.r
			if b.fait then
				local genre, q = b.fait[1], b.fait[2]
				voir("bouton "..t.." : ordre connu", type(CLIC.FAIRE[genre]), "function")
				if genre == "direct" then voir("bouton "..t.." : ordre direct", type(prete.directs[q]), "function") elseif genre == "action" then voir("bouton "..t.." : action", OP.action[q] ~= nil, true) noms[q] = true
				elseif genre == "geste" or genre == "bascule" or genre == "regler" or genre == "coup" then for i = 1, 5 do voir("bouton "..t.." : commande", cmd["OP"..i.."_"..q] ~= nil, true) end end
			end
			voir("bouton "..t.." : dans la grille", b.c >= 0 and b.r >= 0 and b.c + b.l <= 30 and b.r + b.h <= 34, true)
			local x1, y1, x2, y2 = OP.place(b)
			voir("bouton "..t.." : assez grand", x2 - x1 >= 40 and y2 - y1 >= 20, true)
			if b.t and not b.cote then local haut = math.min(b.grand or 25, (x2 - x1 - 10) / (#b.t * 0.68)) voir("bouton "..t.." : lisible ("..math.floor(haut * 10) / 10 ..")", haut >= 14.5, true) end
			for _, e in ipairs(b.e and b.e[2] or {}) do voir("bouton "..t.." : état "..e[1].." lisible", (x2 - x1 - 10) / (#e[1] * 0.68) >= 14.5, true) end
			for _, e in ipairs(b.feu or {}) do voir("bouton "..t.." : état "..e[5].." lisible", (x2 - x1 - 10) / (#e[5] * 0.68) >= 14.5, true) end
		end end
		for _, nom in ipairs(OP.actions) do voir("action à l'écran : "..nom, noms[nom], true) end
		-- les clics
		local vrais, parti, image = {}, {}, prete.image_sol
		for n, fa in pairs(CLIC.FAIRE) do vrais[n] = fa CLIC.FAIRE[n] = function(i, a, b) parti[#parti + 1] = {i, n, a, b} end end
		local function toucher(i, x, y) OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], -(0.5 + (math.floor(y / 26.25) * 30 + math.floor(x / 45.3333) + 1) * 0.0002)) OPE.SetCommand(cmd["OP"..i.."_RAD_CANAL_APPUI"], 0) end
		local PG, vus, compte = {"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON", "PAGE_MER"}, {}, 0
		local function montre(i, si) for _, q in ipairs(si) do
			local x = q[1] == "P" and v("PAGE_OP"..i) or v(OP.parametre(i, q[1])) or 0
			if x < q[2] or x > q[3] then return false end
		end return true end
		local pages = {} for i = 1, 5 do pages[i] = PG[v("PAGE_OP"..i)] end
		local MENUS = {{1}, {3}, {3, 1, true}, {5}, {6}} for k, q in ipairs(OP.categories) do MENUS[#MENUS + 1] = {4, q.debut} MENUS[#MENUS + 1] = {4, q.fin} end
		poser("EOP_DZ_N", 3)
		-- sans argument : les cinq postes ; « bouton<n> » : ce poste, et rien après ; « sans » : aucun (essais lancés en même temps)
		local seul = tostring(arg[3]):match("^bouton(%d)$") local de, a = tonumber(seul) or 1, (arg[3] == "sans" or arg[3] == "clic") and 0 or tonumber(seul) or 5
		for i = de, a do for pg = 1, 6 do -- 6 : écran du radar du sol
			OPE.SetCommand(cmd["OP"..i.."_"..PG[pg]], 1) poser("OPS"..i.."_SOL", pg == 6 and 1 or 0) poser("SOL_PATCH", 0)
			for tour, m in ipairs(MENUS) do
				poser("SOL_PATCH", pg == 6 and tour % 3 == 0 and 1 or 0) -- éventail, ou image carrée
				poser("OPS"..i.."_VUE", (tour + i) % 2) poser("ORD_TUR_SUIVI", i) poser("ORD_TUR_MAIN", math.floor(tour / 2) % 2) poser("OPS"..i.."_PANN", tour % 2) poser("OPS"..i.."_BAND", tour % 4 == 3 and 1 or 0)
				poser("OPS"..i.."_MENU", m[1]) poser("OPS"..i.."_ACTION", m[2] or 1) poser("OPS"..i.."_SEL", m[3] and 102 or 0) poser("OPS"..i.."_REF", m[3] and 101 or 0) passer(0.3)
				local dessus = {} -- cases prises par ce qui est dessiné par-dessus
				for k = #OP.groupes, 1, -1 do local g = OP.groupes[k]
					if montre(i, g.si) then
						for _, b in ipairs(g.boutons) do
							local x1, y1, x2, y2 = OP.place(b)
							local pris = 0 for c = b.c, b.c + b.l - 1 do for r = b.r, b.r + b.h - 1 do pris = pris + (dessus[r * 30 + c] and 1 or 0) end end
							local nom = ("poste %d, page %d, menu %d : %s"):format(i, pg, m[1], b.t or "ligne "..tostring(b.fait and b.fait[2]))
							if pris > 0 and pris < b.l * b.h and not b.muet then voir("bouton à moitié caché, "..nom, pris, 0) end
							if pris == 0 then
								for _, x in ipairs({x1 + 1, (x1 + x2) / 2, x2 - 1}) do for _, y in ipairs({y1 + 1, (y1 + y2) / 2, y2 - 1}) do
									parti = {} toucher(i, x, y) compte = compte + 1
									local q = parti[1]
									if b.fait and not (#parti == 1 and q[1] == i and q[2] == b.fait[1] and q[3] == b.fait[2] and q[4] == b.fait[3]) or not b.fait and #parti > 0 then voir("clic, "..nom, q and tostring(q[2]).." "..tostring(q[3]) or "rien", b.fait and b.fait[1].." "..tostring(b.fait[2]) or "rien") end
								end end
								vus[b] = true
							end
						end
						for _, b in ipairs(g.boutons) do for c = b.c, b.c + b.l - 1 do for r = b.r, b.r + b.h - 1 do if dessus[r * 30 + c] == g then voir("deux boutons au même endroit : "..tostring(b.t), true, false) end dessus[r * 30 + c] = g end end end
						if g.zone then for c = g.zone[1], g.zone[1] + g.zone[3] - 1 do for r = g.zone[2], g.zone[2] + g.zone[4] - 1 do dessus[r * 30 + c] = dessus[r * 30 + c] or g end end end
					end
				end
			end
			poser("OPS"..i.."_PANN", 0) poser("OPS"..i.."_BAND", 0) poser("OPS"..i.."_SOL", 0) poser("OPS"..i.."_VUE", 0) poser("OPS"..i.."_REF", 0) poser("OPS"..i.."_SEL", 0)
		end poser("ORD_TUR_SUIVI", 0) poser("ORD_TUR_MAIN", 0) OPE.SetCommand(cmd["OP"..i.."_"..pages[i]], 1) end
		for n, fa in pairs(vrais) do CLIC.FAIRE[n] = fa end
		for _, g in ipairs(OP.groupes) do for _, b in ipairs(g.boutons) do if a > 0 and not vus[b] and not (b.fait and b.fait[1] == "ligne") then voir("bouton jamais atteint : "..tostring(b.t).." "..b.c.."/"..b.r, false, true) end end end
		print("clics essayés : "..compte)
		if seul then print(essais.." contrôles, "..fautes.." faute(s)") os.exit(fautes > 0 and 1 or 0) end
		poser("EOP_DZ_N", 0) for i = 1, 5 do poser("OPS"..i.."_ACTION", 1) poser("OPS"..i.."_MENU", 3) end
		passer(0.5) for i = 1, 5 do voir("menu : page remise, poste "..i, PG[v("PAGE_OP"..i)], pages[i]) end
	end
	-- clavier NAME : chaque touche, aux cinq postes, page normale, caméra et radar du sol ; puis un nom gardé, montré, retiré
	do
		local OP, PG = OPE.OP, {"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON"}
		local pages = {} for i = 1, 5 do pages[i] = PG[v("PAGE_OP"..i)] end
		for i = 1, 5 do for _, pg in ipairs({1, 2, 4, 5}) do
			OPE.SetCommand(cmd["OP"..i.."_"..PG[pg]], 1) passer(0.3) poser("OPS"..i.."_MENU", 3) poser("OPS"..i.."_SEL", 0) passer(0.3)
			if pg == 4 then bouton(i, "nom") voir("nom : sans piste, refusé", v("OPS"..i.."_MENU") * 10 + (v("OPS"..i.."_MSG") == "SELECT A TRACK FIRST" and 1 or 0), 31) end
			poser("OPS"..i.."_SEL", 103) passer(0.3) bouton(i, "nom") voir("nom : bouton NAME, poste "..i..", page "..pg, v("OPS"..i.."_MENU"), 5)
			for _, t in ipairs(OP.lettres) do for k = 1, #t do
				for _ = 1, 2 do bouton(i, "touche_nom", "BACK") end bouton(i, "lettre", t:sub(k, k)) voir("nom : touche, poste "..i..", page "..pg, v("OPS"..i.."_MSG"), "NAME: "..t:sub(k, k).."_")
			end end
			bouton(i, "menu", "RAD_DATA") voir("nom : LIST ferme le clavier", v("OPS"..i.."_MENU"), 3)
		end poser("ORD_TUR_SUIVI", 0) poser("ORD_TUR_MAIN", 0) OPE.SetCommand(cmd["OP"..i.."_"..pages[i]], 1) end
		OPE.SetCommand(cmd.OP1_PAGE_AIR, 1) passer(0.5) poser("OPS1_SEL", 103) passer(0.3) bouton(1, "nom")
		for _, c in ipairs({"B", "A", "D"}) do bouton(1, "lettre", c) end bouton(1, "touche_nom", "SPACE") bouton(1, "lettre", "7") voir("nom : tapé", v("OPS1_MSG"), "NAME: BAD.7_") bouton(1, "touche_nom", "SAVE") passer(0.5)
		voir("nom : gardé", v("EOP1_DNOM"), "BAD 7") voir("nom : clavier refermé", v("OPS1_MENU"), 3) voir("nom : dit", v("OPS1_MSG"), "TRK 103 NAMED BAD 7") voir("nom : sous le symbole", ({symbole(1, 103)})[1] > 0 and v("EOP1_S"..({symbole(1, 103)})[1].."T1") == "BAD 7", true)
		-- mêmes touches au clavier du poste, quand le volet est ouvert : des chiffres restent un nom, pas un code laser
		bouton(1, "nom") taper_mot(1, "1688") frapper(1, "ENTER") passer(0.3) voir("nom : chiffres au clavier", v("EOP1_DNOM"), "T-1688") bouton(1, "nom") frapper(1, "ESC") voir("nom : ESC ferme", v("OPS1_MENU"), 3) voir("nom : inchangé", v("EOP1_DNOM"), "T-1688")
		bouton(1, "nom") bouton(1, "touche_nom", "NO NAME") passer(0.5) voir("nom : NO NAME l'enlève", v("EOP1_DNOM"), "SU-27") voir("nom : le symbole reprend le sien", v("EOP1_S"..({symbole(1, 103)})[1].."T1"), "SU-27")
		poser("OPS1_MENU", 4) poser("OPS1_ACTION", OP.action["NAME TRACK"]) OPE.SetCommand(cmd.OP1_RAD_CANAL_APPUI, 1) OPE.SetCommand(cmd.OP1_RAD_CANAL_APPUI, 0) voir("nom : ligne du menu", v("OPS1_MENU"), 5) bouton(1, "menu", "RAD_DATA")
		-- laser : ARM puis FIRE, à chaque poste
		local optro, cama = v("CDE_OPTRONIQUE_MISSION"), v("ORD_CAM") poser("CDE_OPTRONIQUE_MISSION", 1)
		for i = 1, 5 do
			OPE.SetCommand(cmd["OP"..i.."_PAGE_OPTRO"], 1) passer(0.3) poser("ORD_CAM", 0)
			poser("ORD_LAS_ARME", 0) poser("ORD_LAS_TIR", 0) sur_ecran(i, 1155, 262) voir("laser : ARM, poste "..i, v("ORD_LAS_ARME"), 1)
			sur_ecran(i, 1290, 262) voir("laser : FIRE, poste "..i, v("ORD_LAS_TIR"), 1) sur_ecran(i, 1290, 262) voir("laser : STOP, poste "..i, v("ORD_LAS_TIR"), 0)
			poser("ORD_LAS_ARME", 0) sur_ecran(i, 1290, 262) voir("laser : pas de tir en sécurité", v("ORD_LAS_TIR"), 0)
			poser("EOP_RTE_N", 0) bouton(i, "direct", 53) voir("route : bouton WPT", v("OPS"..i.."_MSG"), "NO ROUTE")
			OPE.SetCommand(cmd["OP"..i.."_"..pages[i]], 1)
		end
		poser("CDE_OPTRONIQUE_MISSION", optro) poser("ORD_CAM", cama) poser("ORD_LAS_ARME", 0) poser("ORD_LAS_TIR", 0)
		for i = 1, 5 do poser("OPS"..i.."_MENU", 3) poser("OPS"..i.."_ACTION", 1) poser("OPS"..i.."_SEL", 0) end
		OPE.SetCommand(cmd.OP1_PAGE_AIR, 1) passer(9)
	end
	-- nom donné à une piste, partagé entre les postes
	sur_ecran(1, 686, 447) taper_mot(1, "VIPER 1") voir("clavier : saisie montrée", v("OPS1_MSG"), "ENTRY VIPER.1_") frapper(1, "BKSP", "2", "ENTER") voir("clavier : piste nommée", v("EOP1_DNOM"), "VIPER 2")
	OPE.SetCommand(cmd.OP2_PAGE_AIR, 1) passer(0.5) sur_ecran(2, 686, 447) voir("nom vu au poste 2", v("EOP2_DNOM"), "VIPER 2") frapper(1, "DEL") voir("DEL : nom retiré", v("EOP1_DNOM"), "UNK")
	frapper(1, "F2") voir("F2 : page SURF", v("PAGE_OP1"), 2) frapper(1, "F1") voir("F1 : page AIR", v("PAGE_OP1"), 1) frapper(1, "PGUP") voir("PG UP : portée", v("OPS1_PORTEE") ~= 160, true) frapper(1, "HOME") voir("HOME : portée d'origine", v("OPS1_PORTEE"), 160)
	frapper(1, "F12") voir("F12 : référence", v("OPS1_REF"), 101) frapper(1, "END") voir("END : effacé", v("OPS1_REF"), 0)
	-- poste sans courant : rien ne répond
	poser("OP1_ALIM", 0) local avant = v("OPS1_SEL")
	poser("OP1_ALIM", g0.OP1_ALIM or 1) OPE.SetCommand(cmd.OP2_PAGE_MER, 1) passer(0.5)
	poser("EOP_BULL_ON", 0) poser("OPS1_SEL", 0) poser("OPS2_SEL", 0) poser("OPS1_REF", 0) poser("OPS2_REF", 0) poser("OPS1_RADIO", g0.OPS1_RADIO) poser("OPS1_EMIS", g0.OPS1_EMIS) poser("ORD_FREQ2", 0) poser("OPS1_CX", 0) poser("OPS1_CY", 0) passer(9)
end
poser("OPS1_MASQ", 48) passer(1) -- navires et véhicules cachés : la molette passe d'un avion à l'autre
cran(1, 1) voir("première piste choisie", v("OPS1_SEL"), 101) voir("relèvement magnétique", v("EOP1_DBRG"), 95) voir("distance", v("EOP1_DDIST"), 40) voir("source", v("EOP1_DSRC"), "MAIN") voir("repère", v("EOP1_SELV"), 1)
cran(1, 2) voir("troisième piste", v("OPS1_SEL"), 103) voir("ligne en évidence", v("EOP1_RANG"), 3) cran(1, 2) voir("retour au début", v("OPS1_SEL"), 101) cran(1, -1) voir("en arrière", v("OPS1_SEL"), 106)
poser("CDE_RADAR_MISSION", 1) cran(1, 1) clic("OP1_RAD_CANAL_APPUI") voir("IFF", v("ORD_IFF"), 1) voir("IFF : piste", v("ORD_IFF_PISTE"), 101) voir("message", v("OPS1_MSG"), "IFF SENT TO TRK 101") passer(7) voir("message effacé", v("OPS1_MSG"), "---")
clic("OP2_RAD_CANAL_APPUI") voir("sans piste choisie", v("ORD_IFF"), 1)
tenir("OP1_RAD_NAV") cran(1, 1) voir("portée 240", v("OPS1_PORTEE"), 240) voir("la lointaine paraît", v("EOP1_S14"), 1) voir("les autres postes gardent la leur", v("OPS2_PORTEE"), 160) clic("OP1_RAD_CANAL_APPUI") voir("portée de départ", v("OPS1_PORTEE"), 160)
tenir("OP1_RAD_MENU") cran(1, 2) clic("OP1_RAD_CANAL_APPUI") voir("classer hostile", v("ORD_ID"), 3) voir("piste classée", v("ORD_ID_PISTE"), 101) voir("compteur", v("ORD_ID_N"), 1)
local function jusqua(nom) cran(1, OPE.OP.action[nom] - v("OPS1_ACTION")) voir("molette jusqu'à "..nom, v("OPS1_ACTION"), OPE.OP.action[nom]) end
jusqua("SLAVE TURRET") clic("OP1_RAD_CANAL_APPUI") voir("tourelle asservie", v("ORD_TUR_PISTE"), 101)
jusqua("TURRET RIGHT") OPE.SetCommand(cmd.OP1_RAD_CANAL_APPUI, 1) OPE.update() voir("tourelle à droite", v("ORD_TUR_AZ"), 0.5) OPE.SetCommand(cmd.OP1_RAD_CANAL_APPUI, 0) passer(1) voir("elle s'arrête", v("ORD_TUR_AZ"), 0)
jusqua("RADAR MODE") clic("OP1_RAD_CANAL_APPUI") voir("mode radar", v("ORD_RADAR_MODE"), 1)

voir("écoute : émetteurs", v("EOP3_NB"), 2) voir("à droite : x", v("EOP_E1X") > 0 and v("EOP_E1Y") < 0, true) voir("tir : à gauche", v("EOP_E2X") < 0, true) voir("tir en rouge", v("EOP3_L2"), 3)
do -- sites : place, zones, textes ; tout reste dans la carte
	local r = 390 / 160 -- sur la carte, nord en haut : 100 degrés à gauche de notre nez, cap 90
	voir("site : le tireur d'abord", v("EOP3_U1N"), "SA-6") voir("site : à sa place, x", v("EOP3_U1X"), 40 * r * math.sin(math.rad(-10))) voir("site : à sa place, y", v("EOP3_U1Y"), -40 * r * math.cos(math.rad(-10))) voir("site : erreur dite", v("EOP3_U1D"), "ERR 3.8 NM") voir("site : ellipse pleine", v("EOP3_U1P") + v("EOP3_U1Q"), 2)
	voir("site : sa ligne n'est plus au bord", v("EOP3_K2"), 0) voir("direction seule : au bord", v("EOP3_K1"), 1) voir("trois sites dessinés", (v("EOP3_U1") > 0 and 1 or 0) + (v("EOP3_U2") > 0 and 1 or 0) + (v("EOP3_U3") > 0 and 1 or 0) + v("EOP3_U4"), 3)
	local d, mini, maxi = {}, 1e9, 0 for j = 1, 3 do d[v("EOP3_U"..j.."N")] = j for q = 1, 24 do maxi = math.max(maxi, math.sqrt((v("EOP3_U"..j.."Z"..q.."X") or 0) ^ 2 + (v("EOP3_U"..j.."Z"..q.."Y") or 0) ^ 2)) end end voir("zones : pas démesurées", maxi < 4000, true)
	local U = "EOP3_U"..d["SA-15"] voir("reconnu : zone sûre, sans ellipse", v(U.."T") * 10 + v(U.."P"), 10) voir("reconnu : dit", v(U.."D"), "IDENTIFIED")
	for q = 1, 24 do local l = math.sqrt((v(U.."Z"..q.."X") - v(U.."X")) ^ 2 + (v(U.."Z"..q.."Y") + v(U.."Y")) ^ 2) mini = math.min(mini, l) maxi = q == 1 and l or math.max(maxi, l) end voir("reconnu : un cercle de 6,5 milles", math.abs(mini - 6.5 * r) < 0.2 and math.abs(maxi - 6.5 * r) < 0.2, true)
	U = "EOP3_U"..d["SA-11"] voir("éteint : gris, et depuis quand", v(U.."D")..v(U.."S"), "SILENT 4 MIN1") voir("éteint : ellipse en tirets", v(U.."P") * 10 + v(U.."Q"), 10)
	voir("hors de toute zone", v("EOP3_QD"), 0) poser("SIT1_ZONE", 400) passer(0.5) voir("dans la zone : dit", v("EOP3_QDT"), "INSIDE SA-6 ZONE") poser("SIT1_ZONE", 135) passer(0.5)
	voir("pilotes : l'émetteur le plus dangereux", v("OPS6_EMET") == 2 or v("PAGE_OP6") ~= 3, true)
end
do -- une seule carte : l'écoute et la caméra s'y posent à toutes les pages, et le panneau suit ce que l'on touche
	local C, a, b = OPE.OP.surv, v("PAGE_OP1"), v("OPS1_SEL")
	poser("OPS1_BAND", 0) poser("OPS1_MENU", 3) OPE.SetCommand(cmd.OP1_PAGE_AIR, 1) passer(0.5)
	voir("écoute : pistes gardées sur la carte", v("EOP3_S1") + v("EOP3_S13") + v("EOP3_S25") > 0, true) voir("écoute : trait de la direction seule", v("EOP3_BL1"), 1) voir("écoute : son nom reste dans la carte", math.abs(v("EOP3_K1X")) <= C.l and math.abs(v("EOP3_K1Y")) <= C.h, true)
	voir("couche ESM : éteinte sur SURV", v("EOP1_EC"), 0) bouton(1, "ecoute") voir("couche ESM : allumée", v("EOP1_EC"), 1) voir("couche ESM : même place qu'à la page ESM", v("EOP1_U1X"), v("EOP3_U1X"))
	sur_ecran(1, C.x + v("EOP1_U1X"), C.y + v("EOP1_U1Y")) voir("émetteur touché : son panneau", v("EOP1_PAN"), 2) voir("émetteur touché : choisi", v("OPS1_EMET"), 2) voir("émetteur touché : son relèvement", v("EOP1_QBR") ~= "---" and v("EOP1_LB") == 1, true)
	OPE.SetCommand(cmd.OP1_PAGE_AIR, 1) bouton(1, "ecoute") voir("couche ESM : éteinte", v("EOP1_EC"), 0)
	bouton(1, "direct", 34) voir("caméra en fenêtre sur SURV", v("EOP1_CAM"), 1) voir("caméra : page inchangée", v("PAGE_OP1"), 1) bouton(1, "page", 4) voir("caméra : en grand", v("EOP1_PAN") == 3 and v("EOP1_CAM") == 0, true) bouton(1, "page", 1) voir("caméra : revient en fenêtre", v("EOP1_CAM"), 1) bouton(1, "direct", 34) voir("caméra : fermée", v("EOP1_CAM"), 0)
	bouton(1, "radar") voir("radar du sol depuis SURV", v("PAGE_OP1") * 10 + v("EOP1_IMAGE"), 21) bouton(1, "radar") voir("radar du sol : fermé", v("EOP1_IMAGE"), 0)
	OPE.SetCommand(cmd["OP1_"..({"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON"})[a]], 1) poser("OPS1_SEL", b) poser("OPS1_EMET", 0) poser("ORD_CAM", 0) poser("ORD_TUR_SUIVI", 0) poser("ORD_TUR_LARGE", 0) poser("ORD_TUR_PISTE", 0) passer(0.5)
end
cran(3, 1) voir("émetteur choisi", v("OPS3_EMET"), 1) clic("OP3_RAD_CANAL_APPUI") voir("direction seule : pas de piste", v("OPS3_MSG"), "NO FIX YET - BEARING ONLY") cran(3, 1) clic("OP3_RAD_CANAL_APPUI") voir("site situé : sa piste", v("OPS3_SEL"), 105) cran(3, -1)
tenir("OP3_RAD_NAV") cran(3, -1) voir("page ESM : l'échelle se règle", v("OPS3_PORTEE"), 80) cran(3, 1) tenir("OP3_RAD_DATA")
voir("tourelle : dans le champ", v("EOP4_S1N"), 101) voir("tourelle : au centre", v("EOP4_S1X"), 589 - 410) voir("tourelle : plus bas que nous", v("EOP4_S1Y") > 447 - 432, true) voir("tourelle : le seul ami dans le champ", v("EOP4_S13N"), 106) voir("tourelle : hors champ", v("EOP4_S10"), 0)
poser("ORD_CAM", 0) tenir("OP4_RAD_NAV") cran(4, 1) voir("zoom", v("ORD_TUR_ZOOM"), 1)
voir("liaison 16 : pistes reçues", v("EOP5_NB"), 2)

tenir("OP1_RAD_COM") cran(1, 3) clic("OP1_RAD_CANAL_APPUI") voir("émettre sur UHF 1", v("OPS1_EMIS"), 4)
tenir("OP1_AUD_EMISSION") voir("émission", v("EOP1_MODE"), 3) voir("une seule touche de mode", v("CDE_OP1_AUD_VEILLE"), 0) voir("niveau entendu", v("EOP1_NIVEAU"), 36) 
-- interphone : AFT, CKPT, ALL, OFF ; trois joueurs, pilote (0), poste 2 (moi) et poste 4
do
	local avant = place place = 3 for _, n in ipairs({"G", "A4"}) do poser("MB_PILOTE_"..n, 1) end for _, n in ipairs({"G", "OP2", "OP4"}) do poser("CDE_CASQUE_"..n, 1) end passer(0.5)
	voir("au départ : tout l'avion", v("EOP1_LIGNE"), 3) voir("qui m'entend", v("EOP2_AVEC"), "HEARD BY P 4")
	poser("CDE_CASQUE_OP4", 0) passer(0.3) voir("casque posé : il n'entend pas", v("EOP2_AVEC"), "HEARD BY P") poser("CDE_CASQUE_OP4", 1)
	tenir("OP2_INT_L1") voir("cabine arrière", v("EOP2_LIGNE"), 1) voir("pas le pilote", v("EOP2_AVEC"), "HEARD BY 4") voir("une seule touche", v("CDE_OP2_INT_L3"), 0)
	poser("CDE_LAT_G_INTERCOM", 1) poser("TETE_G_PARLE", 1) passer(0.3) voir("pilotes entre eux : je ne vois rien", v("EOP2_PARLE"), 0)
	tenir("OP2_INT_L2") voir("poste de pilotage", v("EOP2_AVEC"), "HEARD BY P") voir("j'entends le pilote", v("EOP2_PARLE"), 6)
	poser("TETE_G_PARLE", 0) poser("TETE_A4_PARLE", 1) passer(0.3) voir("le poste 4 parle à tous", v("EOP2_PARLE"), 4)
	tenir("OP2_INT_L4") voir("coupé", v("EOP2_AVEC"), "INTERCOM OFF") voir("coupé : n'entend personne", v("EOP2_PARLE"), 0) tenir("OP2_INT_L3")
	poser("TETE_A4_PARLE", 0) poser("CDE_LAT_G_INTERCOM", 0) for _, n in ipairs({"G", "A4"}) do poser("MB_PILOTE_"..n, 0) end for _, n in ipairs({"G", "OP2", "OP4"}) do poser("CDE_CASQUE_"..n, 0) end passer(0.3)
	voir("personne", v("EOP2_AVEC"), "NO ONE LISTENING") place = avant
end
clic("OP1_OXYGENE", 0.2) voir("oxygène secours", v("EOP1_OXY"), 2) clic("OP1_RAD_VOL", 0.25) voir("volume", v("EOP1_VOL1"), 25)
tenir("OP2_AUD_ALERTE") voir("alerte", v("ALERTE_OP"), 2) voir("voyant d'appel devant", v("APPEL_OP2"), 1) voir("message", messages[#messages], "ALERTE GÉNÉRALE : poste opérateur 2") voir("carillon", sons, 1)
OPE.SetCommand(cmd.OP2_AUD_ALERTE, 0) passer(0.5) voir("alerte finie", v("ALERTE_OP"), 0) voir("appel fini", v("APPEL_OP2"), 0)

place = 2 -- poste 1
touche("PORTEE_PLUS") voir("touche : portée", v("OPS1_PORTEE"), 240) touche("PORTEE_MOINS") touche("PISTE_SUIVANTE") voir("touche : piste", v("OPS1_SEL"), 102)
poser("ORD_CAM", 0) touche("AMI") voir("touche : ami", v("ORD_ID"), 2) touche("IFF") voir("touche : IFF", v("ORD_IFF"), 2) touche("TOURELLE_PISTE") voir("touche : tourelle asservie", v("ORD_TUR_PISTE"), 102) touche("TOURELLE_PISTE") voir("touche : tourelle lâchée", v("ORD_TUR_PISTE"), 0)
-- curseur des cartes : Q S D Z ou Maj droite + flèches
poser("OPS1_SEL", 0) local pa = v("NB_ENT_AP") or 0
TOU.SetCommand(cmd.T_EO_DROITE, 1) passer(0.5) voir("curseur montré", v("OPS1_CUR"), 1) voir("curseur vers la droite", v("OPS1_CX") > 20, true) voir("la caméra ne bouge pas", v("ORD_TUR_AZ"), 0) voir("curseur dessiné", v("EOP1_CUR"), 1) TOU.SetCommand(cmd.T_EO_DROITE, 0) passer(0.2) local cx = v("OPS1_CX") passer(1) voir("curseur arrêté", v("OPS1_CX"), cx)
TOU.SetCommand(cmd.T_PA, 1) passer(0.2) TOU.SetCommand(cmd.T_PA, 0) passer(0.2) voir("curseur à gauche, sans pilote auto", (v("NB_ENT_AP") or 0) == pa and v("OPS1_CX") < cx, true)
poser("OPS1_CX", 200) poser("OPS1_CY", 100) passer(0.5) TOU.SetCommand(cmd.T_VOLETS_PLUS, 1) TOU.SetCommand(cmd.T_VOLETS_PLUS, 0) passer(0.3) voir("point du sol envoyé à la caméra", v("ORD_TUR_POINT"), 1)
voir("point : au sud-est de l'avion", v("ORD_TUR_PX") > 0 and v("ORD_TUR_PY") < 0, true) voir("point : distance", math.sqrt(v("ORD_TUR_PX") ^ 2 + v("ORD_TUR_PY") ^ 2) / 1852, math.sqrt(50000) / 390 * 160)
poser("OPS1_CX", 0) poser("OPS1_CY", 209) TOU.SetCommand(cmd.T_OP_TOURELLE_H, 1) passer(0.1) TOU.SetCommand(cmd.T_OP_TOURELLE_H, 0) passer(0.2) voir("toucher une piste la choisit", v("OPS1_SEL"), 102)
TOU.SetCommand(cmd.T_VOLETS_PLUS, 1) TOU.SetCommand(cmd.T_VOLETS_PLUS, 0) passer(0.2) voir("F : caméra sur la piste du curseur", v("ORD_TUR_PISTE"), 102) TOU.SetCommand(cmd.T_VOLETS_PLUS, 1) TOU.SetCommand(cmd.T_VOLETS_PLUS, 0) passer(0.2) voir("F encore : lâchée", v("ORD_TUR_PISTE"), 0)
passer(21) voir("curseur caché après 20 s", v("OPS1_CUR"), 0)
place = 5 poser("PST1_IDENT", 1) poser("PST1_NOM", "Su-27") passer(0.5) voir("type supposé : point d'interrogation", v("EOP4_L2NOM"), "Su-27?") poser("PST1_IDENT", 0) poser("PST1_NOM", "UNK")
-- caméra : touches directes, seulement au poste et sur la page tourelle
poser("ORD_CAM", 0) place = 5 local vol = v("NB_ENT_AP") or 0 TOU.SetCommand(cmd.T_FREIN, 1) passer(0.1) voir("caméra : part doucement", v("ORD_TUR_SITE") > 0.05 and v("ORD_TUR_SITE") < 0.12, true) passer(1.6) voir("caméra : haut", v("ORD_TUR_SITE"), 1) TOU.SetCommand(cmd.T_EO_DROITE, 1) passer(0.3) voir("caméra : en biais", v("ORD_TUR_AZ") + v("ORD_TUR_SITE"), 2)
TOU.SetCommand(cmd.T_FREIN, 0) passer(0.3) voir("caméra : à droite seule", v("ORD_TUR_AZ") + 10 * v("ORD_TUR_SITE"), 1) TOU.SetCommand(cmd.T_EO_DROITE, 0) passer(0.3) voir("caméra : arrêtée", v("ORD_TUR_AZ"), 0)
TOU.SetCommand(cmd.T_PA, 1) passer(1.7) voir("caméra : à gauche", v("ORD_TUR_AZ"), -1) TOU.SetCommand(cmd.T_PA, 0) passer(0.3) voir("le pilote auto n'a pas bougé", v("NB_ENT_AP") or 0, vol)
TOU.SetCommand(cmd.T_EO_ZOOM_PLUS, 1) TOU.SetCommand(cmd.T_EO_DROITE, 1) passer(1.2) voir("zoom tenu", v("ORD_TUR_ZOOMER"), 1) TOU.SetCommand(cmd.T_EO_DROITE, 0) passer(0.1) voir("zoom : continue quand on lâche la direction", v("ORD_TUR_ZOOMER") + v("ORD_TUR_AZ"), 1) TOU.SetCommand(cmd.T_EO_ZOOM_PLUS, 0) passer(0.1) voir("zoom relâché", v("ORD_TUR_ZOOMER"), 0) TOU.SetCommand(cmd.T_EO_ZOOM_MOINS, 1) TOU.SetCommand(cmd.T_EO_ZOOM_MOINS, 0) passer(0.05) voir("zoom : appui bref, petit pas", v("ORD_TUR_ZOOMER") < 0 and v("ORD_TUR_ZOOMER") > -0.4, true) passer(0.1) voir("zoom : puis plus rien", v("ORD_TUR_ZOOMER"), 0)
TOU.SetCommand(cmd.T_EO_LENT_D, 1) passer(2) voir("caméra lente : vitesse constante", math.abs(v("ORD_TUR_AZ") - 0.08) < 0.001, true) TOU.SetCommand(cmd.T_EO_HAUT, 1) passer(0.2) voir("caméra lente : en biais", v("ORD_TUR_SITE") > 0.07, true) TOU.SetCommand(cmd.T_EO_HAUT, 0) TOU.SetCommand(cmd.T_EO_LENT_D, 0) passer(0.1) voir("caméra lente : arrêtée", v("ORD_TUR_AZ") + v("ORD_TUR_SITE"), 0)
TOU.SetCommand(cmd.T_EO_AXE_AZ, 0.5) passer(0.2) voir("manette posée hors du centre : ignorée", v("ORD_TUR_AZ"), 0) TOU.SetCommand(cmd.T_EO_AXE_AZ, 0) TOU.SetCommand(cmd.T_EO_AXE_ZOOM, 0) -- elle ne compte qu'après être passée au centre
TOU.SetCommand(cmd.T_EO_AXE_AZ, 0.5) TOU.SetCommand(cmd.T_EO_AXE_ZOOM, -1) passer(0.2) voir("manette : à droite, fin", math.abs(v("ORD_TUR_AZ") - 0.224) < 0.01, true) voir("manette : zoom arrière", math.abs(v("ORD_TUR_ZOOMER") + 1) < 0.01, true) TOU.SetCommand(cmd.T_EO_AXE_AZ, 0.01) TOU.SetCommand(cmd.T_EO_AXE_ZOOM, 0) passer(0.1) voir("manette : au centre", math.abs(v("ORD_TUR_AZ")) + math.abs(v("ORD_TUR_ZOOMER")), 0)
local function voie() TOU.SetCommand(cmd.T_EO_VOIE, 1) TOU.SetCommand(cmd.T_EO_VOIE, 0) end
voie() voir("sans infrarouge : la TV reste", v("TUR_VOIE"), 1) poser("MB_CAM_IR", 1) voie() voir("voie suivante", v("TUR_VOIE"), 2) touche("CONTRASTE_PLUS") voir("contraste", v("TUR_CONTRASTE"), 5) touche("LUM_MOINS") voir("plus sombre", v("TUR_LUM"), -1)
-- molettes CAM BRT et CAM CONT : elles suivent les touches aux cinq pupitres, règlent par demi-crans, et ne prennent rien à un autre poste
do
	local function pres(a, b) return math.abs(a - b) < 0.001 end
	voir("molettes : suivent les touches", pres(v("CDE_OP2_CAM_LUM"), 2 / 6) and pres(v("CDE_OP2_CAM_CTR"), 0.8) and pres(v("CDE_OP5_CAM_CTR"), 0.8), true)
	local mien = v("ORD_CAM") voir("molettes : la caméra n'a pas changé de main", mien, 4)
	OPE.SetCommand(cmd.OP4_CAM_LUM, 0.75) passer(0.1) voir("molette : plus claire", v("TUR_LUM"), 1.5) voir("molette : les autres suivent", pres(v("CDE_OP1_CAM_LUM"), 0.75), true)
	OPE.SetCommand(cmd.OP4_CAM_CTR, 0.3) voir("molette : contraste, demi-cran", v("TUR_CONTRASTE"), 2.5)
	OPE.SetCommand(cmd.OP2_CAM_CTR, 1) voir("molette d'un autre poste : refusée", v("TUR_CONTRASTE"), 2.5) passer(0.1) voir("molette d'un autre poste : remise en place", pres(v("CDE_OP2_CAM_CTR"), 0.3), true)
	poser("ORD_CAM", 0) OPE.SetCommand(cmd.OP2_CAM_CTR, 0.4) voir("caméra libre : la molette la prend", v("ORD_CAM") * 10 + v("TUR_CONTRASTE"), 23) poser("ORD_CAM", 4)
	voie() voir("autre voie : son propre réglage", v("TUR_LUM") * 10 + v("TUR_CONTRASTE"), 4) voie() voie() voir("retour : réglage retrouvé", v("TUR_LUM") * 10 + v("TUR_CONTRASTE"), 18)
end
local function appui(n) TOU.SetCommand(cmd["T_EO_"..n], 1) TOU.SetCommand(cmd["T_EO_"..n], 0) end
appui("ECHANGER") voir("échange : noir chaud, mêmes réglages", v("TUR_VOIE") * 100 + v("TUR_LUM") * 10 + v("TUR_CONTRASTE"), 318) appui("ECHANGER") voir("échange : retour", v("TUR_VOIE"), 2)
appui("INCRUSTER") voir("petite image", v("TUR_PIP"), 1) appui("INCRUSTER") voir("petite image fermée", v("TUR_PIP"), 0)
place = 4 TOU.SetCommand(cmd.T_EO_VOIE, 1) TOU.SetCommand(cmd.T_EO_VOIE, 0) voir("autre page : rien", v("TUR_VOIE"), 2) TOU.SetCommand(cmd.T_PA, 1) TOU.SetCommand(cmd.T_PA, 0) voir("autre page : pilote auto intouchable depuis l'arrière", v("NB_ENT_AP") or 0, vol)
place = 4
place = 6 touche("PORTEE_PLUS") voir("poste 5", v("OPS5_PORTEE"), 240) place = 0 touche("PORTEE_PLUS") voir("pilote : rien", v("OPS1_PORTEE"), 160)

poser("PST2_ID", 0) passer(0.5) voir("piste perdue", v("EOP1_D"), 0) voir("repère effacé", v("EOP1_SELV"), 0)
for k = 1, 32 do piste(k, 2, 1, 200 + k, k, 0, 20000, 400, 90, 9, "F-16C") end passer(0.5) voir("amis non dessinés", v("EOP1_CACHES"), 20) voir("liste pleine", v("EOP1_L6N"), 206) voir("liste : compte écrit", v("EOP1_LISTE"), "1 TO 9 OF 32  +20 HIDDEN") tenir("OP1_RAD_DATA") cran(1, 20) voir("la liste suit le choix", v("EOP1_RANG") > 0, true)
-- les avions bougent tous : coût d'une seconde pour cinq écrans
ecritures = 0
local t = os.clock()
for s = 1, 200 do for k = 1, 32 do get_param_handle("PST"..k.."_X"):set(k * 1852 + s * 50) end for _ = 1, 5 do OPE.update() end end
print(string.format("coût : %.2f ms par passage (20 par seconde), %d écritures par seconde", (os.clock() - t), ecritures / 50))
if arg[1] then
	-- état lu par l'aperçu : mêmes noms, tabulation, valeur
	dofile = dofile
	local f = io.open(arg[1], "w")
	for _, x in ipairs({"efm/build/etats/x_croisiere.txt"}) do for l in io.lines(x) do if not P[l:match("^(%S+)") or ""] then f:write(l, "\n") end end end
	for k = 7, 32 do poser("PST"..k.."_ID", 0) end
	piste(1, 1, 1, 101, 40, 10, 28000, 450, 270, 1, "UNK") piste(2, 2, 1, 102, 0, -80, 22000, 420, 0, 9, "F-16C") piste(3, 3, 1, 103, 120, 60, 31000, 510, 225, 5, "SU-27") piste(4, 4, 2, 104, 60, -40, 0, 18, 90, 2, "TANKER") piste(5, 1, 3, 105, 30, 20, 900, 25, 180, 2, "UNK") piste(6, 2, 1, 106, 130, -30, 30000, 400, 90, 8, "E-2D")
	for i = 1, 5 do poser("OPS"..i.."_SEL", ({102, 104, 0, 101, 106})[i]) poser("OPS"..i.."_PORTEE", 160) end
	poser("TUR_AZ", -14) poser("TUR_DIST", 41.2) poser("TUR_PISTE", 101) poser("TUR_MODE", 3) poser("CDE_RADAR_MISSION", 1) poser("CDE_OPTRONIQUE_MISSION", 1) poser("CDE_AUTOPROTECTION", 1)
	for k, x in pairs({CM_ETAT = 4, CM_MODE = 2, CM_PROG_NOM = "MIXED", CM_LEURRES = 112, CM_PAILLETTES = 28, CM_BROUILLEUR = 1, MAW_ETAT = 2, CM_ALERTE = 2, CM_ALERTE_T = "MISSILE IR  7 H  3.2 NM", CM_CONSEIL = 1, CM_CONSEIL_T = "FLARES", CM_CONSEIL_R = "IR MISSILE", CM_CONSEIL_OK = 1, CM_M1_ETAT = 3, CM_M1_REL = -150, CM_M1_DIST = 3.2, CM_M1_NOM = "IR", CM_M2_ETAT = 1, CM_M2_REL = 60, CM_M2_DIST = 24, CM_M2_NOM = "SU-27"}) do poser(k, x) end -- contre-mesures : missile en vue, mode SEMI
	poser("RADIO1_ACTIVE", 127.5) poser("RADIO2_ACTIVE", 260) poser("NAV_CAP_TXT", 95) poser("PAGE_BAS", tonumber(arg[2]) or 0) passer(1) -- arg[2] : page de l'écran du bas
	for i = 1, 5 do poser("ALIM_ECRAN_OP_"..i, 1) end
	if arg[3] == "clic" then -- vue avec bullseye, BRAA et interception
		poser("EOP_BULL_X", 25 * 1852) poser("EOP_BULL_Z", 55 * 1852) poser("EOP_BULL_ON", 1) poser("OPS1_SEL", 102) poser("OPS1_REF", 101) poser("OPS5_SEL", 103) poser("OPS5_REF", 106) poser("OPS2_REF", 101) passer(1)
	end
	for nom, p in pairs(P) do f:write(nom, "\t", tostring(p.v), "\n") end
	f:close()
end
-- Avec le vrai système MISSION et ses objets fictifs : les deux moitiés du contrat se comprennent.
do
	for k = 1, 32 do poser("PST"..k.."_ID", 0) end
	local avion = {x = 0, z = 0}
	function get_base_data() return setmetatable({getSelfCoordinates = function() return avion.x, 9000, avion.z end, getHeading = function() return 0 end}, {__index = function() return function() return 0 end end}) end
	function lo_to_geo_coords(x, z) return {lat = 42 + x / 111120, lon = 42 + z / 82500} end
	function geo_to_lo_coords(lat, lon) return {x = (lat - 42) * 111120, z = (lon - 42) * 82500} end
	get_terrain_related_data = get_terrain_related_data or function() end
	local MIS = charger("MISSION")
	MIS.post_initialize()
	for _, n in ipairs({"RADAR_MISSION", "OPTRONIQUE_MISSION", "LIAISON_16", "AUTOPROTECTION"}) do MIS.SetCommand(cmd[n], 1) end
	poser("MISSION_ALIM", 1) poser("NAV_CAP", 0) poser("NAV_ECART_MAG", 0) poser("OPS1_PORTEE", 320) poser("OPS1_SEL", 0)
	local function voler(s) for _ = 1, s * 20 do MIS.update() OPE.update() end end
	voler(60)
	voir("ensemble : des pistes", v("PST_NB") > 0, true) voir("ensemble : des symboles", v("EOP4_NB"), v("PST_NB"))
	place = 5 poser("OPS4_SEL", 0) touche("PISTE_SUIVANTE") local n = v("OPS4_SEL") voir("ensemble : piste choisie", n > 100, true)
	touche("HOSTILE") voler(1) voir("ensemble : classée hostile", v("EOP4_D"), 3) touche("AMI") voler(1) voir("ensemble : reclassée amie", v("EOP4_D"), 2)
	poser("ORD_CAM", 0) touche("TOURELLE_PISTE") voler(6) voir("ensemble : tourelle en suivi", v("TUR_MODE"), 3) voir("ensemble : sur la bonne piste", v("TUR_PISTE"), n)
	voir("ensemble : cible suivie, sans repère par-dessus la croix", v("EOP4_SELV"), 0)
	for k = 1, 32 do if v("PST"..k.."_NUM") == n and v("PST"..k.."_ID") >= 1 then
		local cap = math.deg(math.atan2(v("PST"..k.."_X"), v("PST"..k.."_Y")))
		voir("ensemble : la visée est sur la piste", math.abs((cap - v("NAV_CAP") - v("TUR_AZ_FIN") + 180) % 360 - 180) < 1, true)
	end end
	TOU.SetCommand(cmd.T_OP_ZOOM_PLUS, 1) voler(1) TOU.SetCommand(cmd.T_OP_ZOOM_PLUS, 0) voir("ensemble : zoom tenu une seconde", v("TUR_CHAMP") < 25 and v("TUR_CHAMP") > 12, true) TOU.SetCommand(cmd.T_OP_TOURELLE_D, 1) voler(1) TOU.SetCommand(cmd.T_OP_TOURELLE_D, 0) voler(1) voir("ensemble : la main reprend, puis le point du sol est tenu", v("TUR_MODE"), 4)
	touche("TOURELLE_PISTE") voler(1) voir("ensemble : rien sous la croix", v("OPS4_MSG"), "GROUND POINT HELD")
	touche("PISTE_SUIVANTE") touche("PISTE_PRECEDENTE") touche("TOURELLE_PISTE") voler(4) voir("ensemble : suivi repris", v("TUR_MODE"), 3)
	touche("PISTE_SUIVANTE") local m = v("OPS4_SEL") touche("TOURELLE_PISTE") voler(4) voir("ensemble : une autre piste, sans lâcher d'abord", v("TUR_PISTE"), m)
	touche("TOURELLE_PISTE") voler(0.4) voir("ensemble : lâchée", v("TUR_PISTE"), 0) TOU.SetCommand(cmd.T_OP_TOURELLE_PISTE, 1) TOU.SetCommand(cmd.T_OP_TOURELLE_PISTE, 0) voler(1) voir("ensemble : verrouillée à la volée", v("TUR_PISTE"), m) voir("ensemble : message", v("OPS4_MSG"), "LOCKED ON TRK "..m) touche("RADAR") voir("ensemble : mode radar", v("ORD_RADAR_MODE"), 2)
	-- image radar du sol, demandée au poste 2 autour du curseur, puis agrandie, puis retour à la carte
	do
		poser("ORD_CAM", 0) place = 3 poser("ORD_SOL_ORI", 2)
		local function t2(n) TOU.SetCommand(cmd[n], 1) TOU.SetCommand(cmd[n], 0) voler(1) end
		poser("OPS2_CUR", 0) poser("OPS2_SEL", 0) t2("T_EO_ECHANGER") voir("sol : sans curseur ni piste", v("OPS2_MSG"), "PUT CURSOR ON AREA")
		poser("OPS2_CUR", 1) poser("OPS2_CX", 100) poser("OPS2_CY", 100) voler(1)
		voir("sol : cadre de la zone sur la carte", v("EOP2_Z"), 1) voir("sol : taille annoncée", v("EOP2_ZT"), "MAP 10.0 NM") voir("sol : côté annoncé", v("EOP2_ZC"), "RIGHT 135")
		voir("sol : le trait part vers le curseur", v("EOP2_Z5X2") > 0 and v("EOP2_Z5Y2") < 0 and math.abs(v("EOP2_Z5X2") + v("EOP2_Z5Y2")) < 2, true)
		poser("OPS2_CX", 0) voler(1) voir("sol : angle mort annoncé", v("EOP2_ZT"), "BLIND ZONE") voir("sol : cadre ambre", v("EOP2_Z"), 2) poser("OPS2_CX", 100) poser("OPS2_CY", 100)
		t2("T_EO_ECHANGER")
		-- le cadre dessiné d'avance dit la même chose que l'image
		voir("sol : image demandée", v("SOL_ETAT"), 1) voir("sol : page image", v("OPS2_SOL"), 1) voir("sol : carte cachée", v("EOP2_CARTE"), 0) voir("sol : image montrée", v("EOP2_IMAGE"), 1) voir("sol : curseur au centre", v("OPS2_CX"), 0)
		voir("sol : même distance que sur la carte", math.abs(math.sqrt(v("SOL_DE") ^ 2 + v("SOL_DN") ^ 2) / 1852 - math.sqrt(20000) / 390 * v("OPS2_PORTEE")) < 1.5, true)
		voir("sol : relèvement", v("EOP_SOLB"), 135) voir("sol : côté sur l'image", v("EOP_SOLC"), "RIGHT 135") voir("sol : distance", math.abs(v("EOP_SOLD") - math.sqrt(20000) / 390 * v("OPS2_PORTEE")) < 1.5, true)
		voir("sol : l'avion est au bas de l'image", math.abs(v("EOP_SOLX")) < 5 and v("EOP_SOLY") > 300, true) voir("sol : il vole vers le haut à gauche", math.abs(math.deg(v("EOP_SOLN")) - 135) < 1, true)
		t2("T_EO_ZOOM_PLUS") voir("sol : zone plus petite", v("SOL_L"), 4.7 * 1852) t2("T_EO_ZOOM_MOINS") voir("sol : zone plus grande", v("SOL_L"), 10 * 1852)
		poser("OPS2_CUR", 1) poser("OPS2_CX", 0) poser("OPS2_CY", -194) t2("T_VOLETS_PLUS")
		voir("sol : F vise 2,5 milles plus loin que le centre", math.abs((math.sqrt(v("ORD_TUR_PX") ^ 2 + v("ORD_TUR_PY") ^ 2) - math.sqrt(v("SOL_DE") ^ 2 + v("SOL_DN") ^ 2)) / 1852 - 2.5) < 0.2, true)
		t2("T_EO_VOIE") voir("sol : retour à la carte", v("EOP2_CARTE"), 1) voir("sol : cadre de la dernière image", v("EOP2_W"), 1)
		-- écran du radar : éventail, modes, côté, portée, curseur
		poser("OPS2_CUR", 0) poser("OPS2_SEL", 0)
		t2("T_EO_VOIE") voir("radar : R rouvre l'image laissée", v("EOP_SOLVUE"), 4) t2("T_EO_INCRUSTER") voir("radar : C ramène l'éventail", v("EOP_SOLVUE"), 1) voir("radar : message", v("OPS2_MSG"), "REAL BEAM MAP")
		t2("T_EO_INCRUSTER") voir("radar : C, véhicules qui roulent", v("OPS2_MSG"), "GROUND MOVING TARGETS") t2("T_EO_INCRUSTER") voir("radar : C, haute résolution", v("EOP_SOLVUE"), 3)
		t2("T_EO_ZOOM_PLUS") voir("radar : E, portée plus courte", v("ORD_SOL_P"), 3) t2("T_EO_ZOOM_MOINS") voir("radar : A, portée plus longue", v("EOP_SOLPNM"), 40)
		poser("OPS2_CUR", 1) poser("OPS2_CX", 0) poser("OPS2_CY", 363 - 370) voler(1) voir("radar : curseur droit devant à 20 milles", v("EOP2_CURT"), "AZ 000R  R 20.0") voir("radar : angle mort annoncé", v("EOP2_ZT"), "BLIND ZONE")
		poser("OPS2_CX", 370 * math.sin(math.rad(30))) poser("OPS2_CY", 363 - 370 * math.cos(math.rad(30))) voler(1)
		voir("radar : curseur à droite", v("EOP2_CURT"), "AZ 030R  R 20.0") voir("radar : cadre de la zone", v("EOP2_Z"), 1) voir("radar : cadre autour du curseur", math.abs((v("EOP2_Z1X1") + v("EOP2_Z3X1")) / 2 - 185) < 1.5 and math.abs((v("EOP2_Z1Y1") + v("EOP2_Z3Y1")) / 2 + v("OPS2_CY")) < 1.5, true)
		t2("T_EO_VOIE") voir("radar : carte, curseur sur le même point", math.abs(v("OPS2_CX") / 390 * v("OPS2_PORTEE") - 10) < 0.3 and math.abs(-v("OPS2_CY") / 390 * v("OPS2_PORTEE") - 17.3) < 0.3, true) t2("T_EO_VOIE") voir("radar : retour, même azimut", v("EOP2_CURT"):sub(1, 7), "AZ 030R")
		do -- U et Y : taille de l'image fine depuis l'éventail, sans toucher à la portée ni prendre d'image
			local l0, p0, n0 = v("ORD_SOL_L"), v("ORD_SOL_P"), v("SOL_N")
			poser("ORD_SOL_L", 5) t2("T_EO_TAILLE_MOINS") voir("taille : U, plus petite", v("EOP2_ZT"), "MAP 3.3 NM") voir("taille : message", v("OPS2_MSG"), "IMAGE SIZE 3.3 NM")
			t2("T_EO_TAILLE_MOINS") t2("T_EO_TAILLE_MOINS") voir("taille : la plus petite", v("EOP2_ZT"), "MAP 0.67 NM") t2("T_EO_TAILLE_MOINS") voir("taille : butée", v("OPS2_MSG"), "SMALLEST SIZE AT THIS RANGE")
			for _ = 1, 5 do t2("T_EO_TAILLE_PLUS") end voir("taille : Y, plus grande", v("EOP2_ZT"), "MAP 20.0 NM") t2("T_EO_TAILLE_PLUS") voir("taille : interdite à 20 milles", v("OPS2_MSG"), "LARGEST SIZE AT THIS RANGE") voir("taille : inchangée", v("ORD_SOL_L"), 3)
			voir("taille : portée gardée", v("ORD_SOL_P"), p0) voir("taille : aucune image prise", v("SOL_N"), n0) voir("taille : toujours l'éventail", v("EOP_SOLVUE"), 3) poser("ORD_SOL_L", l0)
		end
		t2("T_EO_ECHANGER") voir("radar : V fait l'image fine", v("EOP_SOLVUE"), 4) voir("radar : distance de l'image", math.abs(v("EOP_SOLD") - 20) < 0.5, true) do -- sur l'image : U et Y montrent le prochain cadre, V le prend ; E et A prennent tout de suite
			if not RADAR_IMAGE then dofile("mod/Cockpit/Scripts/radar_sol.lua") end
			local r0, n0 = RADAR_IMAGE.rang(v("SOL_L")), v("SOL_N") local function cadre(k) local l = RADAR_IMAGE.largeurs[k] return string.format(l < 1 and "NEXT %.2f NM" or "NEXT %.1f NM", l) end
			voir("image : cadre d'après montré", v("EOP2_ZT"), cadre(r0 + 1)) t2("T_EO_TAILLE_MOINS") voir("image : U, cadre plus petit", v("EOP2_ZT"), cadre(r0 + 2)) voir("image : U ne prend rien", v("SOL_N"), n0)
			t2("T_EO_ECHANGER") voir("image : V prend le cadre", RADAR_IMAGE.rang(v("SOL_L")), r0 + 2) voir("image : une image de plus", v("SOL_N"), n0 + 1) voir("image : toujours l'image", v("EOP_SOLVUE"), 4) voir("image : durée annoncée", v("OPS2_MSG"):match("^RADAR MAPPING %d+ S$") ~= nil, true)
			t2("T_EO_ZOOM_MOINS") voir("image : A élargit tout de suite", RADAR_IMAGE.rang(v("SOL_L")), r0 + 1) voir("image : cadre suivant", v("EOP2_ZT"), cadre(r0 + 2))
			t2("T_EO_TAILLE_PLUS") t2("T_EO_TAILLE_PLUS") voir("image : Y, cadre plus grand que l'image", v("EOP2_ZT"), cadre(r0)) t2("T_EO_ECHANGER") voir("image : V revient à la grande", RADAR_IMAGE.rang(v("SOL_L")), r0)
			voir("durée : plus loin, plus long", RADAR_IMAGE.duree(4, 100 * 1852) > 2 * RADAR_IMAGE.duree(4, 20 * 1852), true) voir("grain : plus loin, plus fort", RADAR_IMAGE.grain(100 * 1852) > 1.5 * RADAR_IMAGE.grain(20 * 1852), true)
			voir("zone aveugle : 176 degrés de chaque côté", RADAR_IMAGE.etat(true, 4, 40 * 1852, 3), 1) voir("zone aveugle : droit devant", RADAR_IMAGE.etat(true, 4, 40 * 1852, 1), -2) voir("zone aveugle : derrière à gauche", RADAR_IMAGE.etat(true, 4, 40 * 1852, -177), 1)
		end
		t2("T_EO_INCRUSTER") voir("image : C rend sa taille au cadre", v("ORD_SOL_L"), RADAR_IMAGE.rang(v("SOL_L")))
		do -- V depuis la page SURV : l'image s'ouvre sur la page SURFACE
			OPE.SetCommand(cmd.OP2_PAGE_AIR, 1) voler(1) poser("OPS2_CUR", 1) poser("OPS2_CX", 60) poser("OPS2_CY", -60) t2("T_EO_ECHANGER") voler(1) voir("V depuis SURV : page SURFACE", v("PAGE_OP2") == 2 and v("EOP2_IMAGE") == 1, true) voir("V depuis SURV : image", v("EOP_SOLVUE"), 4)
			voir("V depuis SURV : message", v("OPS2_MSG"):sub(1, 13), "RADAR MAPPING") t2("T_EO_INCRUSTER")
		end
		t2("T_LACET") voir("radar : X regarde à gauche", v("OPS2_MSG"), "LOOK LEFT") voir("radar : curseur hors de vue", v("OPS2_CUR"), 0)
		poser("OPS2_CUR", 1) poser("OPS2_CX", 0) poser("OPS2_CY", 363 - 77) voler(1) voir("radar : azimut compté du nez", v("EOP2_CURT"):sub(1, 7), "AZ 090L") voir("radar : taille permise à 4 milles", v("EOP2_ZT"), "MAP 4.7 NM")
		t2("T_LACET") t2("T_LACET") voir("radar : de nouveau devant", v("ORD_SOL_AXE"), 1) t2("T_EO_INCRUSTER") voir("radar : retour au premier mode", v("ORD_SOL_MODE"), 1)
		-- gel : le curseur garde son point quand l'avion avance ; W tourne l'écran ; tout réglage dégèle
		poser("OPS2_CUR", 1) poser("OPS2_CX", 100) poser("OPS2_CY", 0) t2("T_TRAIN") voir("gel : annoncé", v("OPS2_MSG"), "RADAR FROZEN") voir("gel : ordre", v("ORD_SOL_FRZ"), 1)
		poser("EOP_SOLPX", 0) poser("EOP_SOLPZ", 0) poser("EOP_SOLPCAP", 0) poser("EOP_SOLPOSE", 1)
		voler(1) t2("T_VOLETS_PLUS") local avant = v("ORD_TUR_PY") avion.x = 5000 voler(1) t2("T_VOLETS_PLUS") voir("gel : le point du curseur est resté 5 km derrière", math.abs(v("ORD_TUR_PY") - avant + 5000) < 50, true) voir("gel : le curseur mesure depuis le gel", v("EOP2_CURT"):sub(1, 3), "AZ ") avion.x = 0 poser("EOP_SOLPOSE", 0)
		TOU.SetCommand(cmd.T_LACET, -1) TOU.SetCommand(cmd.T_LACET, 0) voler(1) voir("sens : W, nez en haut", v("ORD_SOL_ORI"), 1)
		t2("T_LACET") voir("sens : à gauche, éventail couché", math.abs(math.deg(v("EOP_SOLTOUR")) - 90) < 1, true) voir("gel : X dégèle", v("ORD_SOL_FRZ"), 0)
		t2("T_LACET") t2("T_LACET")
		-- caméra à côté du radar : elle va où va le curseur, ou suit la piste choisie, avec une largeur de sol à peu près constante
		poser("OPS2_SEL", 0) poser("ORD_TUR_PISTE", 0) poser("OPS2_CUR", 1) poser("OPS2_CX", 0) poser("OPS2_CY", 363 - 370)
		t2("T_EO_CAMERA") voir("caméra : P l'allume", v("EOP2_CAM"), 1) voir("caméra : message", v("OPS2_MSG"), "CAMERA FOLLOWS RADAR") voir("caméra : éteinte ailleurs", v("EOP1_CAM"), 0) voler(4)
		voir("caméra : point du curseur, à 20 milles", math.abs(v("ORD_TUR_PY") / 1852 - 20) < 0.2 and v("TUR_MODE") == 4, true) voir("caméra : elle y regarde", v("EOP2_T") == 1 and math.abs(v("EOP2_TX") - 179) < 12 and math.abs(v("EOP2_TY") - 8) < 12, true) voir("caméra : champ serré tout seul", v("TUR_CHAMP"), 0.8)
		local ordres = v("ORD_TUR_POINT") voler(2) voir("caméra : curseur immobile, rien n'est renvoyé", v("ORD_TUR_POINT"), ordres)
		poser("OPS2_CY", 363 - 185) voler(4) voir("caméra : elle suit le curseur", math.abs(v("ORD_TUR_PY") / 1852 - 10) < 0.2 and v("ORD_TUR_POINT") > ordres, true)
		t2("T_EO_CHAMP") voler(1) voir("caméra : O, plus large", v("OPS2_MSG"), "CAMERA WIDTH 800 M") voir("caméra : champ suivi", math.abs(v("TUR_CHAMP") - 2.2) < 0.1, true)
		for k = 1, 32 do if v("PST"..k.."_ID") >= 1 then poser("OPS2_SEL", v("PST"..k.."_NUM")) break end end voler(2) voir("caméra : piste choisie, suivie", v("ORD_TUR_PISTE"), v("OPS2_SEL"))
		-- Espace : la caméra en main, le curseur du radar la suit ; Espace encore : le curseur reste sur le point trouvé
		poser("OPS2_SEL", 0) poser("OPS2_CUR", 1) poser("OPS2_CX", 60) poser("OPS2_CY", 363 - 185) poser("OPS2_MENU", 4) voler(3)
		t2("T_EO_MAIN") voir("main : prise", v("EOP2_CAM"), 2) voir("main : le menu se ferme", v("OPS2_MENU"), 3) voir("main : message", v("OPS2_MSG"), "CAMERA BY HAND") voler(1)
		local x0, y0, champ = v("OPS2_CX"), v("OPS2_CY"), v("TUR_CHAMP") voir("main : le curseur n'a pas sauté", math.abs(x0 - 60) < 4 and math.abs(y0 - 178) < 4, true)
		t2("T_EO_ZOOM_MOINS") voir("main : A élargit la caméra, pas le radar", v("TUR_CHAMP") > champ and v("ORD_SOL_P") == 4, true)
		TOU.SetCommand(cmd.T_EO_DROITE, 1) voler(3) TOU.SetCommand(cmd.T_EO_DROITE, 0) voler(2)
		local dx, dy = v("TUR_GX") - avion.x, v("TUR_GZ") - avion.z
		voir("main : la caméra est partie à droite, le curseur avec elle", v("OPS2_CX") > x0 + 10 and math.abs(v("OPS2_CX") - 370 / 20 / 1852 * dy) < 3 and math.abs(363 - v("OPS2_CY") - 370 / 20 / 1852 * dx) < 3, true)
		local cx, n = v("OPS2_CX"), v("ORD_TUR_POINT") t2("T_EO_MAIN") voir("main : rendue", v("EOP2_CAM"), 1) voler(2) voir("main : le curseur reste sur le point", math.abs(v("OPS2_CX") - cx) < 1 and v("ORD_TUR_POINT") == n, true)
		TOU.SetCommand(cmd.T_EO_DROITE, 1) voler(1) TOU.SetCommand(cmd.T_EO_DROITE, 0) voler(1) voir("main : le curseur mène de nouveau la caméra", v("OPS2_CX") > cx + 20 and v("ORD_TUR_POINT") > n, true)
		t2("T_EO_CAMERA") voir("caméra : P l'éteint", v("EOP2_CAM"), 0) poser("OPS2_SEL", 0) poser("ORD_TUR_PISTE", 0)
		t2("T_EO_VOIE")
		-- X : l'avion au centre ; Z : le curseur au centre, sur le même point du monde
		poser("OPS2_CUR", 1) poser("OPS2_CX", 195) poser("OPS2_CY", 0) voler(0.2) TOU.SetCommand(cmd.T_LACET, -1) TOU.SetCommand(cmd.T_LACET, 0) voler(0.3)
		voir("carte : Z, le curseur vient au centre", v("OPS2_LIB") == 1 and math.abs(v("OPS2_CX")) < 2 and math.abs(v("OPS2_CY")) < 2, true) voir("carte : Z, l'avion part à gauche", math.abs(v("EOP2_AX") + 195) < 2 and math.abs(v("EOP2_AY")) < 2, true)
		-- marques : au curseur, à la bonne place, effacée en remarquant dessus, connue du FMS par sa place dans la grille
		poser("OPS2_CUR", 1) poser("OPS2_CX", 0) poser("OPS2_CY", 0) voler(1) t2("T_AEROFREINS") voir("marque : posée", v("MRQ1"), 1)
		voir("marque : à droite, à la moitié de la portée", math.abs(v("MRQ1_Z") / 1852 - v("OPS2_PORTEE") / 2) < 0.5 and math.abs(v("MRQ1_X")) < 500, true) voir("marque : dessinée sous le curseur", v("EOP2_M1") == 1 and math.abs(v("EOP2_M1X")) < 2 and math.abs(v("EOP2_M1Y")) < 2, true)
		t2("T_LACET") voler(1) voir("marque : même point après X, l'avion au centre", v("OPS2_LIB") == 0 and math.abs(v("EOP2_M1X") - 195) < 2 and math.abs(v("EOP2_M1Y")) < 2, true)
		poser("OPS2_CX", 197) poser("OPS2_CY", 0) t2("T_VOLETS_PLUS") voir("marque : F accroche la caméra dessus", v("OPS2_MSG"), "TURRET TO MARK 1") t2("T_AEROFREINS") voir("marque : effacée", v("MRQ1"), 0)
		t2("T_EO_FOND") voir("fond : éteint", v("EOP2_FOND"), 0) t2("T_EO_FOND") voir("fond : moyen", v("EOP2_FOND"), 0.5) t2("T_EO_FOND") voir("fond : clair", v("EOP2_FOND"), 1)
		-- une caméra pour cinq postes : la touche CAM la prend, la demande, la force ou la rend
		local function cam(i) OPE.SetCommand(cmd["OP"..i.."_CAMERA"], 1) OPE.SetCommand(cmd["OP"..i.."_CAMERA"], 0) voler(1) end
		local function lampes(i) return (v("LAMPE_OP"..i.."_CAMERA") > 0.5 and "V" or "-")..(v("LAMPE_OP"..i.."_CAMERA_ATT") > 0.5 and "O" or "-") end
		poser("COURANT", 1) for i = 1, 5 do poser("OPS"..i.."_ATT", 0) poser("OPS"..i.."_VUE", 0) poser("OPS"..i.."_CUR", 0) poser("OPS"..i.."_SEL", 0) end
		poser("ORD_CAM", 0) voler(1) voir("cam : libre", v("EOP2_CAMT"), "CAM: FREE") voir("cam : éteints", lampes(1)..lampes(2), "----")
		cam(1) voir("cam : prise par le 1", v("ORD_CAM"), 1) voir("cam : vert au 1", lampes(1), "V-") voir("cam : vu du 2", v("EOP2_CAMT"), "CAM: STN 1")
		cam(2) voir("cam : le 2 attend", v("ORD_CAM") * 10 + v("OPS2_ATT"), 11) voir("cam : orange au 2", lampes(2), "-O") voir("cam : le 1 est prévenu", v("OPS1_MSG"), "STATION 2 WANTS THE CAMERA") voir("cam : le 1 le lit", v("EOP1_CAMT"), "STN 2 ASKS")
		voler(10) voir("cam : l'attente dure", lampes(2)..v("ORD_CAM"), "-O1") cam(3) voir("cam : le 3 derrière le 2", v("OPS3_ATT"), 2)
		local az = v("TUR_CHAMP") local function plus() OPE.SetCommand(cmd.OP2_RAD_CANAL_APPUI, 0.11) OPE.SetCommand(cmd.OP2_RAD_CANAL_APPUI, 0) voler(0.2) end place = 3 plus() voir("cam : le 2 ne la commande pas", v("TUR_CHAMP"), az) voir("cam : dit pourquoi", v("OPS2_MSG"), "STATION 1 HAS THE CAMERA")
		cam(1) voir("cam : rendue, le 2 la reçoit", v("ORD_CAM"), 2) voir("cam : vert au 2", v("LAMPE_OP2_CAMERA"), 1) voir("cam : éteint au 1", lampes(1), "--") plus() voir("cam : le 2 la commande", v("TUR_CHAMP") < az, true)
		cam(3) voir("cam : premier appui, rien ne bouge", v("ORD_CAM"), 2) voir("cam : on demande un deuxième appui", v("OPS3_MSG"), "PRESS AGAIN TO FORCE") voler(4) cam(3) voir("cam : trop tard, à refaire", v("ORD_CAM"), 2)
		cam(3) voir("cam : deux appuis rapprochés la forcent", v("ORD_CAM") * 10 + v("OPS3_ATT"), 30) voir("cam : l'ancien est prévenu", v("OPS2_MSG"), "CAMERA TAKEN BY STATION 3") voir("cam : le 2 perd le vert", lampes(2), "--")
		cam(3) voir("cam : rendue, libre", v("ORD_CAM"), 0)
		-- l'image reste permise à tous, et la caméra ne saute pas quand elle change de main
		poser("PAGE_OP2", 2) poser("OPS2_SOL", 1) poser("OPS2_CUR", 1) poser("OPS2_CX", 60) poser("OPS2_CY", 0) voler(1) cam(1) local pt = v("ORD_TUR_POINT")
		t2("T_EO_CAMERA") voler(2) voir("cam : le 2 voit l'image", v("EOP2_CAM"), 1) voir("cam : sans la bouger", v("ORD_TUR_POINT"), pt) voir("cam : image seule", v("OPS2_MSG"), "VIEW ONLY - STATION 1 HAS IT")
		cam(1) t2("T_EO_PRENDRE") voir("cam : touche H", v("ORD_CAM"), 2) voler(2) voir("cam : pas de saut en la prenant", v("ORD_TUR_POINT"), pt) poser("OPS2_CX", 90) voler(2) voir("cam : puis elle suit le curseur du 2", v("ORD_TUR_POINT") > pt, true)
		cam(1) TOU.update() place = 1 TOU.update() voler(1) voir("cam : place quittée, le suivant la reçoit", v("ORD_CAM"), 1) cam(1) voir("cam : libre", v("ORD_CAM"), 0)
		place = 3 TOU.update() cam(2) voir("cam : reprise", v("ORD_CAM"), 2) place = 1 TOU.update() voler(1) voir("cam : place quittée, libre", v("ORD_CAM"), 0) voir("cam : l'image reste", v("OPS2_VUE"), 1)
		place = 3 TOU.update() TOU.SetCommand(cmd.T_EO_DROITE, 1) voler(1) TOU.SetCommand(cmd.T_EO_DROITE, 0) voler(1) voir("cam : revenu, le curseur la reprend", v("ORD_CAM"), 2) cam(2)
		TOU.SetCommand(cmd.T_EO_DROITE, 1) voler(1) TOU.SetCommand(cmd.T_EO_DROITE, 0) voler(1) voir("cam : rendue exprès, elle reste libre", v("ORD_CAM"), 0)
		-- laser : armer, tirer, code ; coordonnées tapées ; points de route
		local function t3(n) TOU.SetCommand(cmd["T_OP_"..n], 1) TOU.SetCommand(cmd["T_OP_"..n], 0) voler(0.2) end
		local function taper(s) for c in s:gmatch("%d") do t3("N"..c) end end
		poser("PAGE_OP2", 4) OPE.SetCommand(cmd.OP2_PAGE_OPTRO, 1) voler(1) place = 3 poser("ORD_CAM", 0) poser("ORD_LAS_ARME", 0) poser("ORD_LAS_TIR", 0)
		t2("T_ECLAIRAGE") voir("laser : L sans armer", v("OPS2_MSG"), "LASER IS SAFE - ARM IT FIRST") voir("laser : rien ne part", v("ORD_LAS_TIR"), 0)
		OPE.SetCommand(cmd.OP2_LASER, 1) OPE.SetCommand(cmd.OP2_LASER, 0) voler(0.3) voir("laser : bouton, armé", v("ORD_LAS_ARME"), 1) voir("laser : voyant orange", v("LAMPE_OP2_LASER_ATT"), 1) voir("laser : pas vert", v("LAMPE_OP2_LASER") < 0.5, true)
		t2("T_ECLAIRAGE") voir("laser : tir", v("ORD_LAS_TIR"), 1) t2("T_ECLAIRAGE") voir("laser : arrêt", v("ORD_LAS_TIR"), 0) t2("T_PHARES") voir("laser : Alt droite L, sécurité", v("ORD_LAS_ARME"), 0)
		taper("151") voir("saisie : en cours", v("OPS2_MSG"), "ENTRY 151_") t3("SAISIE_EFFACER") taper("12") t3("SAISIE_VALIDER") voir("laser : code tapé", v("ORD_LAS_CODE"), 1512) taper("1900") t3("SAISIE_VALIDER") voir("laser : mauvais code refusé", v("ORD_LAS_CODE"), 1512) for _ = 1, 4 do t3("SAISIE_EFFACER") end
		t2("T_PHARES") t2("T_ECLAIRAGE") place = 4 t2("T_EO_PRENDRE") t2("T_EO_PRENDRE") t2("T_EO_PRENDRE") voir("laser : la caméra change de main, sécurité", v("ORD_CAM") * 10 + v("ORD_LAS_ARME") + v("ORD_LAS_TIR"), 30) t2("T_EO_PRENDRE") place = 3
		do
			for k = 1, 9 do poser("MRQ"..k, 0) end
			local g = lo_to_geo_coords(avion.x + 20000, avion.z + 10000) local function dms(a, n) local m = math.floor(math.abs(a) * 6000 + 0.5) return string.format("%0"..n.."d%04d", math.floor(m / 6000), m % 6000) end
			taper(dms(g.lat, 2)..dms(g.lon, 3)) t3("SAISIE_VALIDER") voir("coordonnées : marque posée au bon endroit", v("MRQ1") == 1 and math.abs(v("MRQ1_X") - avion.x - 20000) < 30 and math.abs(v("MRQ1_Z") - avion.z - 10000) < 30, true) voir("coordonnées : la caméra y va", v("OPS2_MSG"), "CAMERA TO MARK 1")
			voler(4) voir("coordonnées : elle le vise", v("TUR_MODE") == 4 and math.abs(v("TUR_GX") - avion.x - 20000) < 60 and math.abs(v("TUR_GZ") - avion.z - 10000) < 60, true)
			taper("0100000010000") t3("SAISIE_VALIDER") voir("coordonnées : trop loin", v("OPS2_MSG"), "POINT TOO FAR - CHECK ENTRY")
		end
		poser("EOP_RTE_N", 2) poser("NAV_ACTIF", 2) for k = 1, 2 do poser("EOP_RTE"..k.."_X", avion.x + 9000 * k) poser("EOP_RTE"..k.."_Z", avion.z) poser("EOP_RTE"..k.."_NOM", "WP0"..k) end
		t3("CAMERA_ROUTE") voir("route : le point visé par l'avion", v("OPS2_MSG"), "CAMERA TO WP02") t3("CAMERA_ROUTE") voir("route : le suivant", v("OPS2_MSG"), "CAMERA TO WP01") voler(3)
		do -- le point visé est au centre de l'image, et le relief compte
			local alt = v("NAV_ALT") poser("NAV_ALT", 9000 * 3.28084)
			local avant, lus = package.loaded.terrain, 0 package.loaded.terrain = {GetHeight = function() lus = lus + 1 return 500 end}
			local vus, R = {}, {RTC1 = 2, RTC1_X = 1000, RTC1_Z = 0, RTC2 = 1, RTC2_X = 90000, RTC2_Z = 0}
			local C = dofile("mod/Cockpit/Scripts/Systems/points_camera.lua")({OP = OPE.OP, h = function() return {get = function() return "A" end} end, mettre = function() end, lire_param = function(n) return R[n] or 0 end, texte = tostring, vers_vrai = function(a, b) return b, a end, ici = function() return 0, 0 end, en_piste = function(e, n) return {dist = math.sqrt(e * e + n * n) / 1852} end, placer = function(p) vus[#vus + 1] = p.ALT end})
			C.montrer(1) C.montrer(1) package.loaded.terrain = avant
			voir("route : hauteur du sol, lue une seule fois et jamais au loin", ("%d %.0f %.0f"):format(lus, vus[1], vus[2]), "1 1640 0")
			for k = 1, 2 do poser("RTC"..k, k) poser("RTC"..k.."_X", v("EOP_RTE"..k.."_X")) poser("RTC"..k.."_Z", v("EOP_RTE"..k.."_Z")) poser("RTC"..k.."_NOM", "WP0"..k) end
			local pg = v("PAGE_OP2") OPE.SetCommand(cmd.OP2_PAGE_OPTRO, 1) voler(2)
			local dx, dy = v("EOP2_R1X") + OPE.OP.cx - OPE.OP.image.x, v("EOP2_R1Y") + OPE.OP.cy - OPE.OP.image.y
			voir("route : visible dans la caméra", v("EOP2_R1"), 1) voir(("route : au centre de l'image (%.0f, %.0f)"):format(dx, dy), math.abs(dx) < 40 and math.abs(dy) < 40, true) voir("route : son nom", tostring(v("EOP2_RT1")):sub(1, 6), "WP01  ")
			poser("MRQ9", 1) poser("MRQ9_X", v("RTC1_X")) poser("MRQ9_Z", v("RTC1_Z")) voler(1) voir("marque : visible dans la caméra", v("EOP2_M9") == 1 and math.abs(v("EOP2_M9X") - v("EOP2_R1X")) < 1, true) poser("MRQ9", 0)
			poser("RTC1", 0) voler(1) voir("route : effacée, plus rien", v("EOP2_R1"), 0) poser("RTC2", 0) poser("NAV_ALT", alt)
			OPE.SetCommand(cmd["OP2_"..({"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON"})[pg]], 1) voler(1)
		end
		voir("route : elle y regarde", math.abs(v("TUR_GX") - avion.x - 9000) < 60, true)
		do -- boutons MARK et TO MK de la caméra, à chaque bout du bouton ; bullseye posé par un poste
			for k = 1, 9 do poser("MRQ"..k, 0) end
			local pg, menu = v("PAGE_OP2"), v("OPS2_MENU") OPE.SetCommand(cmd.OP2_PAGE_OPTRO, 1) poser("OPS2_MENU", 0) poser("OPS2_CUR", 0) poser("OPS2_SEL", 0) voler(1)
			bouton(2, "direct", 54) voir("TO MK : aucune marque, dit quoi faire", v("OPS2_MSG"), "NO MARK - PUT ONE WITH MARK")
			local gx, gz = v("TUR_GX"), v("TUR_GZ") bouton(2, "direct", 31) voir("MARK : la marque est sous la croix", v("MRQ1") == 1 and math.abs(v("MRQ1_X") - gx) < 150 and math.abs(v("MRQ1_Z") - gz) < 150, true)
			poser("OPS2_MSG", "---") bouton(2, "direct", 54) voir("TO MK", v("OPS2_MSG"), "CAMERA TO MARK 1")
			for k = 1, 9 do poser("MRQ"..k, 0) end poser("MRQ3", 1) poser("MRQ3_X", avion.x + 15000) poser("MRQ3_Z", avion.z + 4000) bouton(2, "direct", 54) voler(4) voir("TO MK : la caméra regarde la marque", math.abs(v("TUR_GX") - avion.x - 15000) < 80 and math.abs(v("TUR_GZ") - avion.z - 4000) < 80, true)
			local n, m = #OPE.OP.actions, 0 for k, t in ipairs(OPE.OP.actions) do if t == "CAMERA TO MARK" then m = k end end
			local function menu_(k) poser("OPS2_MENU", 4) poser("OPS2_ACTION", k) OPE.SetCommand(cmd.OP2_RAD_CANAL_APPUI, 1) OPE.SetCommand(cmd.OP2_RAD_CANAL_APPUI, 0) voler(0.3) end
			TOU.SetCommand(cmd.T_EO_DROITE, 1) voler(0.5) TOU.SetCommand(cmd.T_EO_DROITE, 0) menu_(m) voir("CAMERA TO MARK du menu, juste après un déplacement à la main", v("OPS2_MSG"), "CAMERA TO MARK 3") voler(4) voir("CAMERA TO MARK du menu : elle y va", math.abs(v("TUR_GX") - avion.x - 15000) < 80, true)
			local b0, x0, z0 = v("EOP_BULL_ON"), v("EOP_BULL_X"), v("EOP_BULL_Z")
			poser("EOP_BULL_ON", 1) poser("EOP_BULL_X", avion.x + 50000) poser("EOP_BULL_Z", avion.z) voler(1) local avant = v("EOP1_BUMT")
			menu_(OPE.OP.action["SET BULLSEYE"]) voir("bullseye : posé sous la croix", v("BULL_ON") == 1 and math.abs(v("BULL_X") - avion.x - 15000) < 150 and math.abs(v("BULL_Z") - avion.z - 4000) < 150, true) voir("bullseye : dit", tostring(v("OPS2_MSG")):sub(1, 8), "BULLSEYE")
			voler(1) local pose = v("EOP1_BUMT") voir("bullseye : les autres postes le voient", pose ~= avant and tostring(pose):sub(1, 5) == "BULL ", true) voir("bullseye : même lecture partout", v("EOP5_BUMT"), pose)
			menu_(OPE.OP.action["MISSION BULLSEYE"]) voler(1) voir("bullseye : retour à celui de la mission", v("BULL_ON") == 0 and v("EOP1_BUMT") == avant, true) voir("bullseye : retour dit", v("OPS2_MSG"), "MISSION BULLSEYE")
			poser("EOP_BULL_ON", 0) menu_(OPE.OP.action["MISSION BULLSEYE"]) voir("bullseye : mission sans bullseye", v("OPS2_MSG"), "NO MISSION BULLSEYE") menu_(OPE.OP.action["SET BULLSEYE"]) voler(1) voir("bullseye : posé même sans celui de la mission", v("BULL_ON") == 1 and v("EOP1_BUMT") ~= avant, true)
			poser("BULL_ON", 0) poser("EOP_BULL_ON", b0) poser("EOP_BULL_X", x0) poser("EOP_BULL_Z", z0) for k = 1, 9 do poser("MRQ"..k, 0) end
			OPE.SetCommand(cmd["OP2_"..({"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON"})[pg]], 1) poser("OPS2_MENU", menu) voler(1)
		end
		t2("T_EO_PRENDRE")
	end
end
-- passerelle absente : l'arrière garde le profil de touches de l'avant
place = 5 voler = nil PAGE = nil poser("PAGE_OP4", 4) passer(0.3) local function tenir(n, x) TOU.SetCommand(cmd[n], x or 1) passer(1.7) local a, b = v("ORD_TUR_AZ"), v("ORD_TUR_SITE") TOU.SetCommand(cmd[n], 0) passer(0.3) return a * 10 + b, v("ORD_TUR_AZ") + v("ORD_TUR_SITE") end
for _, q in ipairs({{"T_EO_BAS", 1, -1}, {"T_EO_DROITE", 1, 10}, {"T_FREIN", 1, 1}, {"T_PA", 1, -10}, {"T_TANGAGE", -1, 1}, {"T_TANGAGE", 1, -1}, {"T_ROULIS", -1, -10}, {"T_ROULIS", 1, 10}}) do
	local a, b = tenir(q[1], q[2]) voir("profil de l'avant, "..q[1].." "..q[2], math.abs(a - q[3]) < 0.01, true) voir("profil de l'avant, "..q[1].." relâché", b, 0)
end
voir("arrière : manche et freins de l'avion au repos", math.abs(v("ENT_TANGAGE") or 0) + math.abs(v("ENT_ROULIS") or 0) + math.abs(v("ENT_FREIN") or 0), 0)
do local a = tenir("T_AUTOMANETTE") voir("Maj + Q : lent à gauche", a < -0.5 and a > -1.5, true) end
TOU.SetCommand(cmd.T_GAZ, 0.7) TOU.SetCommand(cmd.T_VOLETS_MOINS, 1) passer(0.2) voir("arrière : gaz coupés", v("ENT_GAZ") or 0, 0)
place = 0 TOU.SetCommand(cmd.T_TANGAGE, 1) TOU.SetCommand(cmd.T_FREIN, 1) passer(0.1) voir("pilote : manche et freins", v("ENT_TANGAGE") + v("ENT_FREIN"), 2) TOU.SetCommand(cmd.T_TANGAGE, 0) TOU.SetCommand(cmd.T_FREIN, 0) passer(0.1)
-- contre-mesures : le poste 3 seul, par ses touches ou son menu ; les pilotes par les leurs
do
	local function t(n, p) place = p poser("NB_CM_DEMANDE", 0) TOU.SetCommand(cmd[n], 1) TOU.SetCommand(cmd[n], 0) passer(0.2) return v("NB_CM_DEMANDE") end
	poser("CM_ETAT", 2) poser("CM_MODE", 1)
	for k, n in ipairs({"LARGUER", "LEURRE", "PAILLETTE", "MODE", "PROG", "BROUILLEUR"}) do voir("contre-mesures, poste 3 : "..n, t("T_OP_CM_"..n, 4), k) voir("contre-mesures, poste 2 : refusé "..n, t("T_OP_CM_"..n, 3), 0) voir("contre-mesures, pilote : "..n, t("T_CM_"..n, 0), k) voir("contre-mesures, touche du pilote à l'arrière : rien, "..n, t("T_CM_"..n, 4), 0) end
	voir("contre-mesures : le poste 2 est renvoyé au 3", v("OPS2_MSG"), "COUNTERMEASURES: STATION 3")
	t("T_OP_CM_MODE", 4) voir("contre-mesures : mode dit", v("OPS3_MSG"), "COUNTERMEASURES SEMI-AUTO")
	poser("CM_ETAT", 1) voir("contre-mesures, au sol : refusé", t("T_OP_CM_LARGUER", 4), 0) voir("contre-mesures, au sol : dit", v("OPS3_MSG"), "NO RELEASE ON GROUND")
	poser("CM_ETAT", 2) poser("OPS3_MENU", 4) for i, k in ipairs({1, 4, 5, 6, 2, 3}) do local n = OPE.OP.categories[6].debut + i - 1 poser("OPS3_ACTION", n) poser("NB_CM_DEMANDE", 0) OPE.SetCommand(cmd.OP3_RAD_CANAL_APPUI, 1) voir("contre-mesures, menu : "..OPE.OP.actions[n], v("NB_CM_DEMANDE"), k) end
end
print(essais.." essais, "..fautes.." faute(s)")
