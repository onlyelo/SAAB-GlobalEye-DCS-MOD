-- Essai hors du jeu des fonctions sans bouton (Systems/renvois.lua) : tous les systèmes du poste reliés entre eux, chacun dans son monde comme dans DCS.
--   "G:/DCS World/bin/luae.exe" outils/essai_renvois.lua        À lancer à la racine du dépôt.
local S = "mod/Cockpit/Scripts/"
local P, mondes, fautes, essais = {}, {}, 0, 0
local function param(n) if not P[n] then P[n] = {v = 0, get = function(s) return s.v end, set = function(s, v) s.v = v end} end return P[n] end
local base = {} dofile(S.."devices.lua") base.devices = devices
local muet = setmetatable({}, {__index = function() return function() end end})
for _, nom in ipairs({"MOTEURS", "FEU", "ELECTRIQUE", "RADIO_SIMPLE", "CABINE_SIMPLE", "AIR", "ALARMES_SIMPLE", "DEGIVRAGE", "CARBURANT", "ECLAIRAGE_SIMPLE", "NAVIGATION_SIMPLE", "COMMANDES_VOL_SIMPLE"}) do
	local reel, simple = nom:gsub("_SIMPLE", "") -- _SIMPLE : le socle seul, sans le code propre au système
	local M M = setmetatable({devices = devices, LockOn_Options = {script_path = S, init_conditions = {birth_place = "GROUND_COLD"}}, get_param_handle = param, make_default_activity = function() end, print_message_to_user = function() end,
		GetSelf = function() return {listen_command = function() end, performClickableAction = function(_, i, v) M.SetCommand(i, v) end} end,
		GetDevice = function(d) for k, m in pairs(mondes) do if devices[k] == d then return {SetCommand = function(_, i, v) m.SetCommand(i, v) end, performClickableAction = function(_, i, v) if m.COMMANDES[i].virtuel then error("clic sur une fonction sans bouton : "..m.COMMANDES[i].nom) end m.SetCommand(i, v) end} end end return muet end}, {__index = _G})
	M.dofile = function(f) local c = assert(loadfile(f)) setfenv(c, M) return c() end
	if simple > 0 then M.SYSTEME = reel M.dofile(S.."Systems/commun.lua") else M.dofile(S.."Systems/"..reel:lower()..".lua") end
	mondes[reel] = M
end
local id = mondes.MOTEURS.device_commands
local function passer(s) for _ = 1, math.floor(s / 0.05 + 0.5) do for _, m in pairs(mondes) do m.update() end end end
local function agir(n, v) local c = mondes.MOTEURS.COMMANDES[id[n]] if not c then fautes = fautes + 1 print("FAUTE commande absente", n) return end mondes[c.systeme].SetCommand(id[n], v) end
local function voir(titre, n, attendu) essais = essais + 1 local v = param(n).v if math.abs((tonumber(v) or -99) - attendu) > 0.001 then fautes = fautes + 1 print("FAUTE", titre, n, "attendu", attendu, "lu", v) end end
for _, m in pairs(mondes) do m.post_initialize() end
passer(3)
agir("BATT_MASTER", 1) passer(2) voir("batterie", "CDE_OXYGENE_EQUIPAGE", 1) voir("batterie", "CDE_OXYGENE_PASSAGERS", 1) for i = 1, 3 do voir("centrale", "NB_CALAGE_IRS_"..i, 1) end
agir("MOTEUR_G_MARCHE", 1) passer(1) voir("demarrage", "NB_DEMARRAGE_G", 1) voir("demarrage, l'autre", "NB_DEMARRAGE_D", 0) voir("sondes", "CDE_DEGIVRAGE_SONDES", 1) voir("relache", "CDE_DEMARRAGE_G", 0)
param("S_DEM_G"):set(1) agir("MOTEUR_G_MARCHE", 0) passer(1) voir("demarrage abandonne", "NB_DEMARRAGE_G", 2) voir("sondes", "CDE_DEGIVRAGE_SONDES", 0) param("S_DEM_G"):set(0)
param("S_N2_D"):set(65) agir("MOTEUR_D_MARCHE", 1) passer(1) voir("deja lance : demarreur au repos", "NB_DEMARRAGE_D", 0) agir("MOTEUR_D_MARCHE", 0) param("S_N2_D"):set(0)
agir("DEMARREUR", 0.2) passer(1) voir("brassage", "CDE_VENTILATION_MOTEUR", 1) voir("brassage", "NB_DEMARRAGE_D", 1) voir("brassage, l'autre", "NB_DEMARRAGE_G", 2) param("S_DEM_D"):set(1)
agir("DEMARREUR", 0.1) passer(1) voir("fin du brassage", "CDE_VENTILATION_MOTEUR", 0) voir("fin du brassage", "NB_DEMARRAGE_D", 2) param("S_DEM_D"):set(0)
agir("EXTINCTEUR_MOTEUR_G", 1) passer(2) voir("tirette sans feu", "NB_EXTINCTEUR_BOUTEILLE", 0) agir("EXTINCTEUR_MOTEUR_G", 0)
param("S_FEU_G"):set(1) agir("EXTINCTEUR_MOTEUR_G", 1) passer(2) voir("tirette au feu", "NB_EXTINCTEUR_BOUTEILLE", 1)
param("VOY_EXTINCTEUR_APU"):set(1) agir("EXTINCTEUR_APU", 1) passer(2) voir("tirette APU au feu", "NB_EXTINCTEUR_BOUTEILLE", 2)
agir("ELT", 1) voir("balise", "CDE_BALISE_SECOURS", 1) agir("ELT", 0) voir("balise", "CDE_BALISE_SECOURS", 0)
agir("LAT_D_MICRO_MASQUE", 1) voir("masque", "CDE_MASQUES", 1) agir("LAT_D_MICRO_MASQUE", 0) voir("masque", "CDE_MASQUES", 0)
agir("TUNE_RADIO", 0) voir("detresse", "CDE_RADIO_SECOURS", 1) agir("TUNE_RADIO", 0.1) voir("detresse", "CDE_RADIO_SECOURS", 0)
agir("TEMP_ARRIERE", 0.7) voir("cabine de repos", "CDE_TEMP_REPOS", 0.7) agir("LAT_G_ECLAIRAGE_PLANCHE", 0.5) voir("bandeau", "CDE_ECLAIRAGE_BANDEAU", 0.5)
agir("DISJ_G_CNTL", 1) passer(1) voir("disjoncteurs", "NB_DISJONCTEURS", 1)
agir("DISJ_D_ESSAI", 1) agir("DISJ_D_ESSAI", 0) agir("DISJ_D_ESSAI", 1) passer(1) voir("essai 1", "CDE_ESSAI_LAMPES", 1) passer(2.5) voir("essai 2", "CDE_ESSAI_FEU", 1) voir("essai 1 fini", "CDE_ESSAI_LAMPES", 0) passer(2.5) voir("essai 3", "CDE_ESSAI_DECROCHAGE", 1) passer(2.5) voir("essai 4", "CDE_ESSAI_GPWS", 1) passer(2.5) voir("essai 5", "CDE_ESSAI_FUITE", 1) passer(3)
for _, n in ipairs({"ESSAI_LAMPES", "ESSAI_FEU", "ESSAI_DECROCHAGE", "ESSAI_GPWS", "ESSAI_FUITE"}) do voir("essais finis", "CDE_"..n, 0) end
param("S_PORTE_POSTE"):set(1) agir("PORTE_POSTE_VERROU", 1) passer(1) voir("porte ouverte : fermer", "NB_PORTE_POSTE_APPEL", 1) param("S_PORTE_POSTE"):set(0)
agir("PORTE_POSTE_VERROU", 0) passer(1) voir("deverrouiller ouvre", "NB_PORTE_POSTE_APPEL", 2) agir("PORTE_POSTE_VERROU", 1) passer(1) voir("porte deja fermee", "NB_PORTE_POSTE_APPEL", 2)
print(essais.." essais, "..fautes.." faute(s)") os.exit(fautes == 0 and 0 or 1)
