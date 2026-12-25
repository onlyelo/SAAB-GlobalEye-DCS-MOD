-- Socle de tous les systèmes : reçoit les commandes, garde leur valeur dans CDE_<nom>, tient caches et voyants.
-- Chaque système définit SYSTEME, puis peut définir sur_commande(nom, valeur), sur_temps(dt) et sur_ordre(numéro, valeur) pour les autres commandes du jeu.
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."commandes.lua")
local dev = GetSelf()
local dt = 0.05
make_default_activity(dt)
local essai = get_param_handle("ESSAI_LAMPES")
local valeur, lampe, allume, miennes = {}, {}, {}, {}
for id, c in pairs(COMMANDES) do
	if c.systeme == SYSTEME then
		miennes[id] = c
		dev:listen_command(id)
		valeur[c.nom] = get_param_handle("CDE_"..c.nom)
		valeur[c.nom]:set(c.defaut)
		if c.lampe then lampe[c.nom] = get_param_handle("LAMPE_"..c.nom); allume[c.nom] = false end
	end
end
function lire(nom) return get_param_handle("CDE_"..nom):get() end
function voyant(nom, oui) if lampe[nom] then allume[nom] = oui and true or false end end

function post_initialize()
	for id, c in pairs(miennes) do
		if c.defaut ~= 0 then dev:performClickableAction(id, c.defaut, true) end
	end
end
function SetCommand(id, v)
	local c = miennes[id]
	if not c then if sur_ordre then sur_ordre(id, v) end return end
	if c.typ == "MOLETTE_P" then v = valeur[c.nom]:get() + v end
	valeur[c.nom]:set(v)
	if c.typ == "POUSSOIR" then voyant(c.nom, v > 0.5) end
	if c.ferme and v < 0.5 then dev:performClickableAction(device_commands[c.ferme], 0, true) end
	if c.nom == "ESSAI_LAMPES" then essai:set(v) end
	if sur_commande then sur_commande(c.nom, v) end
end
function update()
	local tous = essai:get() > 0.5
	for nom, p in pairs(lampe) do p:set((tous or allume[nom]) and 1 or 0) end
	if sur_temps then sur_temps(dt) end
end
need_to_be_closed = false
