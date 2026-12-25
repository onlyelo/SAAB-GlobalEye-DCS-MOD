-- Système COMMANDES_VOL : commandes de vol électriques. Le manche du joueur arrive ici (VOL_ROULIS, VOL_TANGAGE),
-- le calculateur commande l'avion. Manche lâché : l'inclinaison et la pente sont tenues, comme sur le vrai Global 6500.
-- Provisoire : à remplacer par le modèle de vol EFM. Gains mesurés en jeu à 150 m/s : 1.0 de manche = 10 g ou 55°/s de roulis.
SYSTEME = "COMMANDES_VOL"
local TANGAGE, ROULIS, GAZ = 2001, 2002, 2004                       -- numéros des axes dans le jeu
local NEUTRE = 0.08                                                 -- jeu au centre : les manettes ne reviennent jamais pile à zéro
local ROULIS_MAX, INCLINAISON_MAX, TENUE_MAX = 15, 60, 33           -- °/s, °, °
local TIRER, POUSSER = 1.2, 0.8                                     -- g ajoutés ou retirés en butée
local capteurs = get_base_data()
local deg, rad = math.deg, math.rad
local roulis, tangage, lacet = get_param_handle("VOLANT_ROULIS"), get_param_handle("VOLANT_TANGAGE"), get_param_handle("PALONNIER")
local entree = {roulis = 0, tangage = 0, roulis_clavier = 0, tangage_clavier = 0}
local pente, inclinaison, somme, depart = nil, 0, 0, 0
local en_vol = false

local function borner(v, a, b) return v < a and a or v > b and b or v end
local function utile(v) if math.abs(v) < NEUTRE then return 0 end return (v > 0 and v - NEUTRE or v + NEUTRE) / (1 - NEUTRE) end

local NOMS = {VOL_ROULIS = "roulis", VOL_TANGAGE = "tangage", VOL_ROULIS_CLAVIER = "roulis_clavier", VOL_TANGAGE_CLAVIER = "tangage_clavier"}
local ORDRES = {}
function sur_ordre(id, v) if ORDRES[id] then entree[ORDRES[id]] = borner(v, -1, 1) end end

function sur_temps(dt)
	local ur, ut = borner(utile(entree.roulis) + entree.roulis_clavier, -1, 1), borner(utile(entree.tangage) + entree.tangage_clavier, -1, 1)
	roulis:set(ur) tangage:set(ut) lacet:set((capteurs.getRudderPosition() or 0) / 100)
	local v = capteurs.getTrueAirSpeed()
	local sol = capteurs.getWOW_LeftMainLandingGear() > 0 or capteurs.getWOW_RightMainLandingGear() > 0 or v < 40
	if sol then                                                      -- au sol : le manche agit directement
		en_vol, pente, somme = false, nil, 0
		dispatch_action(nil, TANGAGE, ut * 0.35) dispatch_action(nil, ROULIS, ur * 0.4)
		return
	end
	local g = deg(math.asin(borner(capteurs.getVerticalVelocity() / v, -1, 1)))
	local phi = deg(capteurs.getRoll())
	if not en_vol then en_vol, pente, inclinaison = true, g, math.abs(phi) < 3 and 0 or phi end

	-- roulis : le manche demande une vitesse d'inclinaison ; lâché, l'inclinaison est tenue (ailes à plat sous 3°)
	if ur ~= 0 then inclinaison = borner(borner(inclinaison + ur * ROULIS_MAX * dt, phi - 8, phi + 8), -INCLINAISON_MAX, INCLINAISON_MAX)
	elseif math.abs(inclinaison) < 3 then inclinaison = 0
	else inclinaison = borner(inclinaison, -TENUE_MAX, TENUE_MAX) end
	dispatch_action(nil, ROULIS, borner((ur * ROULIS_MAX + borner(inclinaison - phi, -12, 12)) / 55, -0.4, 0.4))

	-- tangage : le manche demande un facteur de charge ; lâché, la pente de la trajectoire est tenue
	local base = math.cos(rad(g)) / math.max(0.5, math.cos(rad(phi)))
	local voulu
	if ut ~= 0 then pente = g voulu = base + ut * (ut > 0 and TIRER or POUSSER)
	else voulu = base + v * rad(borner((pente - g) * 0.4, -1.5, 1.5)) / 9.81 end
	local gain = 0.1 * borner((150 / v) ^ 2, 0.3, 4)                 -- manche nécessaire pour 1 g à cette vitesse
	somme = borner(somme + (voulu - capteurs.getVerticalAcceleration()) * gain * 0.8 * dt, -0.35, 0.35)
	dispatch_action(nil, TANGAGE, borner((voulu - 1) * gain + somme, -0.5, 0.5))
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
for nom, axe in pairs(NOMS) do                                       -- device_commands n'existe qu'une fois commun.lua chargé
	ORDRES[device_commands[nom]] = axe
	GetSelf():listen_command(device_commands[nom])
end

-- Mission commencée en l'air : 60 % de gaz, tant que la manette n'a pas bougé.
local initialiser = post_initialize
function post_initialize()
	initialiser()
	if LockOn_Options.init_conditions and LockOn_Options.init_conditions.birth_place == "AIR_HOT" then dispatch_action(nil, GAZ, -0.2) end
end
