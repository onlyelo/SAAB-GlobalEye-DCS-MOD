-- Système COMMANDES_VOL : le modèle de vol calcule tout ; ici, les volants, colonnes et palonniers suivent ce qu'il a compris du manche.
SYSTEME = "COMMANDES_VOL"
PAS_TEMPS = 0.02 -- plus souvent que les autres systèmes : le volant est sous les yeux, son mouvement doit être fluide
-- L'animation est adoucie (le pilotage, lui, ne passe pas par ici) : zone morte au neutre, courbe douce autour du centre, course réduite et un peu d'inertie.
-- Course du modèle à 1 : 70° pour le volant, 9° pour la colonne. Volant : 1 le tourne à gauche dans le modèle (mesuré dans Blender), d'où le signe moins.
local MORTE, DOUCEUR = 0.03, 0.55            -- zone morte ; part de la courbe en cube (0 : tout droit, 1 : presque rien autour du centre)
local COMMANDES = {
	{vers = "VOLANT_ROULIS", de = "MANCHE_R", course = -0.70, retard = 0.16},
	{vers = "VOLANT_TANGAGE", de = "MANCHE_T", course = 0.80, retard = 0.16},
	{vers = "PALONNIER", de = "MANCHE_L", course = 1, retard = 0.10},
}
for _, c in ipairs(COMMANDES) do c.sortie, c.entree, c.x = get_param_handle(c.vers), get_param_handle(c.de), 0 end
local function adoucir(v)
	local u = math.max(0, math.min(1, math.abs(v)) - MORTE) / (1 - MORTE)
	return (v < 0 and -1 or 1) * ((1 - DOUCEUR) * u + DOUCEUR * u ^ 3)
end
local roue, vu = get_param_handle("ROUE_AVANT"), get_param_handle("S_ROUE")
-- Volant, colonne et palonnier : calculés à toutes les places, d'après le manche partagé. Chez un équipier il arrive environ cinq fois par seconde : un peu plus d'inertie.
local invite_vol = get_param_handle("INVITE")
function animer_commandes(dt)
	local plus = invite_vol:get() > 0.5 and 0.12 or 0
	for _, c in ipairs(COMMANDES) do
		c.x = c.x + (adoucir(c.entree:get()) * c.course - c.x) * (1 - math.exp(-dt / (c.retard + plus)))
		c.sortie:set(c.x)
	end
end
function sur_temps(dt)
	roue:set(math.max(-1, math.min(1, vu:get() / 65)))
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
dofile(LockOn_Options.script_path.."Systems/corps.lua")
local pas_corps = update
function update() pas_corps() animer_commandes(0.02) end
