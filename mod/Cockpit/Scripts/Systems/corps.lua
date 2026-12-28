-- Corps des deux pilotes et des opérateurs des postes arrière 1, 2 et 5 dans le poste (appelé par Systems/commandes_vol.lua, à chaque place, sur chaque PC).
-- Le joueur voit son propre corps, sans tête ni casque ; à une de ces places occupée par un autre joueur, le personnage entier (MB_PILOTE_G, _D, _A1, _A2 et _A5, Systems/reseau.lua).
-- Mains, bras et buste suivent le volant par les arguments du volant. Quand le joueur se penche ou tourne la tête, son corps suit :
-- la vue vient de GlobalEyePasserelle.lua (GET1, port 10321). Sans ce fichier, la tête reste droite.
-- Son buste se tient 10 cm derrière ses yeux (recul ; 4 cm au poste arrière) : plus près, on verrait l'intérieur du col en baissant la tête.
-- La touche du jeu « Show Pilot Body » (Maj droite + P) cache ou montre son corps.
local PORT, RETARD, SILENCE = 10321, 0.12, 1
local MOUVEMENTS = {"LACET", "TANGAGE", "COTE", "AVANT"}
-- Par place : nom, œil (mod/Views.lua : vers l'avant, vers la gauche), cap du siège (degrés, à gauche), course du modèle à 1 (degrés puis mètres ; ARRIERE à -1), recul du buste.
local PLACES = {
	[0] = {nom = "G", oeil = {11.10, 0.53}, cap = 0, LACET = 80, TANGAGE = 40, COTE = 0.126, AVANT = 0.105, ARRIERE = 0.105, recul = 0.105},
	[1] = {nom = "D", oeil = {11.10, -0.53}, cap = 0, LACET = 80, TANGAGE = 40, COTE = 0.126, AVANT = 0.105, ARRIERE = 0.105, recul = 0.105},
	[2] = {nom = "A1", oeil = {4.22, 0.03}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- face à la gauche de l'avion : se pencher vers l'écran, c'est aller à gauche ; sa gauche est vers la queue
	[3] = {nom = "A2", oeil = {3.17, 0.03}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- même poste, 1,05 m plus en arrière
	[6] = {nom = "A5", oeil = {0.02, 0.08}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- homme n° 3, plus penché vers l'écran
}
local TOUR_FUMEE, fumee = 7, get_param_handle("MB_FUMEE") -- secondes par tour de fumée du cigare, au poste 5 (le début et la fin se raccordent)
local places = {}
for p, d in pairs(PLACES) do
	local c = d.nom
	local l = {d = d, voisin = get_param_handle("MB_PILOTE_"..c), corps = get_param_handle("MB_CORPS_"..c), x = {}, sortie = {}, recu = {}}
	for _, m in ipairs(MOUVEMENTS) do l.x[m], l.sortie[m] = 0, get_param_handle("MB_TETE_"..c.."_"..m) l.recu[m] = get_param_handle("TETE_"..c.."_"..m) end
	places[p] = l
end
-- Tête des autres joueurs : chacun donne la sienne (MB_REGARD_*), Systems/reseau.lua la partage (TETE_<place>_*, environ cinq fois par seconde) ; elle est lissée ici.
local RETARD_AUTRES, regard = 0.25, {}
for _, m in ipairs(MOUVEMENTS) do regard[m] = get_param_handle("MB_REGARD_"..m) end
local prise, vue, age, montre, touche = nil, {}, 99, true, nil
do
	local s = dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
	local u = s and s.udp()
	if u then u:settimeout(0) if u:setsockname("127.0.0.1", PORT) then prise = u else u:close() end end
end
function lire_vue(m)
	local a, b, c, d = tostring(m):match("^GET1|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|%-?[%d%.]+$")
	a, b, c, d = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if a and b and c and d then vue, age = {LACET = a, TANGAGE = b, COTE = c, AVANT = d}, 0 end
end
-- la tête du joueur, vue de son siège
local function mouvement(d, m)
	if m == "LACET" then return (vue.LACET - d.cap + 180) % 360 - 180 end
	if m == "TANGAGE" then return vue.TANGAGE end
	local avant, gauche = vue.AVANT - d.oeil[1], vue.COTE - d.oeil[2]
	if d.cap == 90 then avant, gauche = gauche, -avant end
	return m == "AVANT" and avant or gauche
end
function bouger_corps(dt)
	age = age + dt
	if prise then for _ = 1, 10 do local m = prise:receive() if not m then break end lire_vue(m) end end
	local b = get_cockpit_draw_argument_value and get_cockpit_draw_argument_value(7915) or 0
	if touche and math.abs(b - touche) > 0.5 then montre = not montre end
	touche = b
	local ici = get_player_crew_index()
	fumee:set((fumee:get() + dt / TOUR_FUMEE) % 1)
	for p, l in pairs(places) do
		l.corps:set((l.voisin:get() > 0.5 or p == ici and montre) and 1 or 0)
		for _, m in ipairs(MOUVEMENTS) do
			local v = 0
			if p == ici then
				if age < SILENCE then v = mouvement(l.d, m) end
				if m == "AVANT" then v = v - l.d.recul end
				v = math.max(-1, math.min(1, v / (m == "AVANT" and v < 0 and l.d.ARRIERE or l.d[m])))
				regard[m]:set(math.floor(v * 50 + 0.5) / 50) -- pas de 2 % : une tête immobile n'envoie rien
			elseif l.voisin:get() > 0.5 then v = math.max(-1, math.min(1, tonumber(l.recu[m]:get()) or 0)) end
			l.x[m] = l.x[m] + (v - l.x[m]) * (1 - math.exp(-dt / (p == ici and RETARD or RETARD_AUTRES)))
			l.sortie[m]:set(l.x[m])
		end
	end
end
local pas_commun = update
function update() pas_commun() bouger_corps(0.02) end
