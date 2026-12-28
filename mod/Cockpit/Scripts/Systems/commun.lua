-- Socle de tous les systèmes : reçoit les commandes, garde leur valeur dans CDE_<nom>, tient caches et voyants.
-- Chaque système définit SYSTEME, puis peut définir sur_commande(nom, valeur), sur_temps(dt) et sur_ordre(numéro, valeur) pour les autres commandes du jeu.
-- Le modèle de vol (GlobalEyeFM.dll) lit CDE_<nom> (position) et NB_<nom> (nombre d'appuis ou de crans), il écrit VOY_<nom> (voyant).
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."commandes.lua")
dofile(LockOn_Options.script_path.."positions_depart.lua")
local dev = GetSelf()
local dt = PAS_TEMPS or 0.05 PAS_TEMPS = nil
make_default_activity(dt)
local essai, courant = get_param_handle("ESSAI_LAMPES"), get_param_handle("ALIM_BARRE_SEC")
local invite = get_param_handle("INVITE") -- 1 : poste recopié sur celui de la place 1 (Systems/reseau.lua), rien n'est calculé ici
local RETRO_LAMPE = 0.3 -- un bouton rétroéclairé mais non allumé, par rapport à son voyant
-- Interrupteurs et sélecteurs à voyant intégré : allumé au-dessus de cette valeur (en AUTO la fenêtre reste noire).
local SEUIL_LAMPE = {HYD_COUPURE = 0.5, PRESSURISATION_SECOURS = 0.5, VANNE_1 = 0.5, VANNE_2 = 0.5, PRESSURISATION_MODE = 0.15, POMPE_CARB_G = 0.15, POMPE_CARB_D = 0.15, CONDITIONNEMENT_G = 0.15, CONDITIONNEMENT_D = 0.15, MASQUES_LARGAGE = 0.5}
local retro = {}
local valeur, nombre, lampe, allume, voy, miennes, dernier = {}, {}, {}, {}, {}, {}, {}
local temps, depart = 0, nil
for id, c in pairs(COMMANDES) do
	if c.systeme == SYSTEME then
		miennes[id] = c
		dev:listen_command(id)
		valeur[c.nom] = get_param_handle("CDE_"..c.nom)
		valeur[c.nom]:set(c.defaut)
		nombre[c.nom] = get_param_handle("NB_"..c.nom)
		nombre[c.nom]:set(0)
		if c.lampe then lampe[c.nom] = get_param_handle("LAMPE_"..c.nom); allume[c.nom] = false; if not c.sombre then retro[c.nom] = get_param_handle("RETRO_"..c.zone) end end -- sombre : voyant à part ou alarme, tout noir quand il est éteint
		if c.voy then voy[c.nom] = get_param_handle("VOY_"..c.nom) end
	end
end
function lire(nom) return get_param_handle("CDE_"..nom):get() end
function voyant(nom, oui) if lampe[nom] then allume[nom] = oui and true or false end end
-- Geste fait par le script : l'objet bouge dans le poste, comme si on l'avait cliqué.
function geste(nom, v)
	local id = device_commands[nom]
	local c = COMMANDES[id]
	if c.virtuel then if c.systeme == SYSTEME then SetCommand(id, v) else GetDevice(devices[c.systeme]):SetCommand(id, v) end return end -- sans pièce dans le poste
	if c.systeme == SYSTEME then dev:performClickableAction(id, v, true) else GetDevice(devices[c.systeme]):performClickableAction(id, v, true) end
end
dofile(LockOn_Options.script_path.."Systems/renvois.lua")

function post_initialize()
	local ci = LockOn_Options.init_conditions and LockOn_Options.init_conditions.birth_place or ""
	depart = ci == "GROUND_COLD" and 0 or ci == "AIR_HOT" and 2 or 1
	for id, c in pairs(miennes) do
		local v = c.typ and positions_depart(c.nom, depart) or c.defaut
		if v ~= 0 or c.defaut ~= 0 then if c.virtuel then SetCommand(id, v) else dev:performClickableAction(id, v, true) end end -- repos à -1 : le passage à 0 compte aussi
	end
	if apres_depart then apres_depart(depart) end
end
-- Molette tournée vite : les crans comptent davantage.
local RAPIDE = {PA_HDG = 6, PA_CRS1 = 6, PA_CRS2 = 6, PA_ALT = 5, PA_SPD = 4, PA_VS_MOLETTE = 3, BARO_G = 4, BARO_D = 4, MINIMA_G = 5, MINIMA_D = 5, RADIO_G_FREQ = 40, RADIO_D_FREQ = 40}
function SetCommand(id, v)
	local c = miennes[id]
	if invite:get() > 0.5 and id ~= device_commands["T_PLACE"] and id ~= device_commands["T_DEMANDE_COMMANDES"] then GetDevice(devices["RESEAU"]):SetCommand(id, v) return end
	if not c then if sur_ordre then sur_ordre(id, v) end return end
	if c.typ == "MOLETTE_P" then
		if v == 0 then return end
		local n = v > 0 and 1 or -1
		if RAPIDE[c.nom] and temps - (dernier[c.nom] or -9) < 0.12 then n = n * RAPIDE[c.nom] end
		dernier[c.nom] = temps
		nombre[c.nom]:set(nombre[c.nom]:get() + n)
		valeur[c.nom]:set((valeur[c.nom]:get() + v) % 1)
		if sur_commande then sur_commande(c.nom, n) end
		return
	end
	if v > 0.5 and (c.typ == "BOUTON" or c.typ == "POUSSOIR") then nombre[c.nom]:set(nombre[c.nom]:get() + 1) end
	valeur[c.nom]:set(v)
	if c.typ == "POUSSOIR" then voyant(c.nom, v > 0.5) elseif SEUIL_LAMPE[c.nom] then voyant(c.nom, v > SEUIL_LAMPE[c.nom]) end
	if c.ferme and v < 0.5 then geste(c.ferme, 0) end
	if c.nom == "ESSAI_LAMPES" then essai:set(v) end
	if sur_commande then sur_commande(c.nom, v) end
	renvoi(c.nom, v, temps)
end
function update()
	if sur_pas then sur_pas(dt) end -- calculé partout, même invité
	if invite:get() > 0.5 then return end
	temps = temps + dt
	local tous, sous_tension = essai:get() > 0.5, courant:get() > 0.5
	for nom, p in pairs(lampe) do
		local v = allume[nom]
		if voy[nom] then v = voy[nom]:get() > 0.5 end
		p:set(sous_tension and (tous or v) and 1 or retro[nom] and retro[nom]:get() * RETRO_LAMPE or 0)
	end
	renvois_temps(dt)
	if sur_temps then sur_temps(dt) end
end
need_to_be_closed = false
