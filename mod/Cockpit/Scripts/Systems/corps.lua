-- Corps des deux pilotes dans le poste (appelé par Systems/commandes_vol.lua, à chaque place, sur chaque PC).
-- Le joueur voit son propre corps, sans tête ni casque ; à une place avant occupée par un autre joueur, le personnage entier (MB_PILOTE_G et _D, Systems/reseau.lua).
-- Mains, bras et buste suivent le volant par les arguments du volant. Quand le joueur se penche ou tourne la tête, son corps suit :
-- la vue vient de GlobalEyePasserelle.lua (GET1, port 10321). Sans ce fichier, la tête reste droite.
-- Son buste se tient 10 cm derrière ses yeux (RECUL) : plus près, on verrait l'intérieur du col en baissant la tête.
-- La touche du jeu « Show Pilot Body » (Maj droite + P) cache ou montre son corps.
local PORT, OEIL, RETARD, SILENCE = 10321, {avant = 11.10, cote = 0.53}, 0.12, 1
local MOUVEMENTS = {"LACET", "TANGAGE", "COTE", "AVANT"}
local COURSE = {LACET = 80, TANGAGE = 40, COTE = 0.126, AVANT = 0.105} -- course du modèle à 1 : degrés, puis mètres
local RECUL = 0.105
local places = {}
for p, c in pairs({[0] = "G", [1] = "D"}) do
	local l = {voisin = get_param_handle("MB_PILOTE_"..c), corps = get_param_handle("MB_CORPS_"..c), x = {}, sortie = {}}
	for _, m in ipairs(MOUVEMENTS) do l.x[m], l.sortie[m] = 0, get_param_handle("MB_TETE_"..c.."_"..m) end
	places[p] = l
end
local prise, vue, age, montre, touche = nil, {}, 99, true, nil
do
	local s = dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
	local u = s and s.udp()
	if u then u:settimeout(0) if u:setsockname("127.0.0.1", PORT) then prise = u else u:close() end end
end
function lire_vue(m)
	local a, b, c, d = tostring(m):match("^GET1|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|%-?[%d%.]+$")
	a, b, c, d = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if a and b and c and d then vue, age = {LACET = a, TANGAGE = b, COTE = c, AVANT = d - OEIL.avant}, 0 end
end
function bouger_corps(dt)
	age = age + dt
	if prise then for _ = 1, 10 do local m = prise:receive() if not m then break end lire_vue(m) end end
	local b = get_cockpit_draw_argument_value and get_cockpit_draw_argument_value(7915) or 0
	if touche and math.abs(b - touche) > 0.5 then montre = not montre end
	touche = b
	local ici = get_player_crew_index()
	for p, l in pairs(places) do
		l.corps:set((l.voisin:get() > 0.5 or p == ici and montre) and 1 or 0)
		for _, m in ipairs(MOUVEMENTS) do
			local v = 0
			if p == ici then
				if age < SILENCE then
					v = vue[m] or 0
					if m == "COTE" then v = v - (p == 0 and OEIL.cote or -OEIL.cote) end
				end
				if m == "AVANT" then v = v - RECUL end
				v = math.max(-1, math.min(1, v / COURSE[m]))
			end
			l.x[m] = l.x[m] + (v - l.x[m]) * (1 - math.exp(-dt / RETARD))
			l.sortie[m]:set(l.x[m])
		end
	end
end
local pas_commun = update
function update() pas_commun() bouger_corps(0.02) end
