-- Corps des deux pilotes et des cinq opérateurs des postes arrière dans le poste (appelé par Systems/commandes_vol.lua, à chaque place, sur chaque PC).
-- Le joueur voit son propre corps, sans tête ni casque ; à une de ces places occupée par un autre joueur, le personnage entier (MB_PILOTE_G, _D, _A1 à _A5, Systems/reseau.lua).
-- Mains, bras et buste suivent le volant par les arguments du volant. Quand le joueur se penche ou tourne la tête, son corps suit :
-- la vue vient de GlobalEyePasserelle.lua (GET1, port 10321). Sans ce fichier, la tête reste droite.
-- Son buste se tient 10 cm derrière ses yeux (recul ; 4 cm au poste arrière) : plus près, on verrait l'intérieur du col en baissant la tête.
-- Casque : chacun clique sur le sien (CDE_CASQUE_*). Porté, il se voit sur la tête des autres (MB_PORTE_*) et son fil relie la poitrine à la prise (MB_FIL_*).
-- Le fil suit la tête et le buste par les mêmes arguments que le corps ; ce qui pend se balance en plus (MB_BALLANT_*, formes : scripts/edm/fils.py).
-- Vie à bord : equipage_vivant.lua (PILOTE-3D) donne à chaque pas visages, mains, casque mis ou reposé, frappe, pause, café, cigare, carnet (MB_VIE_<place>_<ACTION>, cockpit/equipage_actions.json).
-- Tout y dépend de l'heure de la mission et des valeurs déjà partagées : chaque PC montre la même chose. Un personnage caché ne fait rien (sa tasse reste posée).
-- La touche du jeu « Show Pilot Body » (Maj droite + P) cache ou montre son corps.
-- TEMPORAIRE (demande de Luke, 28/12/2026) : true = les sept personnages visibles, siège occupé ou non, pour les vérifier. Remettre false avant de publier : seuls les sièges occupés montrent alors leur personnage.
EQUIPAGE_TOUJOURS_VISIBLE = false
local PORT, RETARD, SILENCE = 10321, 0.12, 1
local MOUVEMENTS = {"LACET", "TANGAGE", "COTE", "AVANT"}
-- Par place : nom, œil (mod/Views.lua : vers l'avant, vers la gauche), cap du siège (degrés, à gauche), course du modèle à 1 (degrés puis mètres ; ARRIERE à -1), recul du buste.
local PLACES = {
	[0] = {nom = "G", oeil = {11.10, 0.53}, cap = 0, LACET = 80, TANGAGE = 40, COTE = 0.126, AVANT = 0.105, ARRIERE = 0.105, recul = 0.105},
	[1] = {nom = "D", oeil = {11.10, -0.53}, cap = 0, LACET = 80, TANGAGE = 40, COTE = 0.126, AVANT = 0.105, ARRIERE = 0.105, recul = 0.105},
	[2] = {nom = "A1", oeil = {4.22, 0.03}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- face à la gauche de l'avion : se pencher vers l'écran, c'est aller à gauche ; sa gauche est vers la queue
	[3] = {nom = "A2", oeil = {3.17, 0.03}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- même poste, 1,05 m plus en arrière
	[4] = {nom = "A3", oeil = {2.12, 0.10}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- homme n° 5
	[5] = {nom = "A4", oeil = {1.07, 0.06}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- homme n° 4
	[6] = {nom = "A5", oeil = {0.02, 0.08}, cap = 90, LACET = 80, TANGAGE = 40, COTE = 0.07, AVANT = 0.08, ARRIERE = 0.04, recul = 0.04}, -- homme n° 3, plus penché vers l'écran
}
EQUIPAGE_CHEMIN = LockOn_Options.script_path.."Systems/"
local vivant = dofile(EQUIPAGE_CHEMIN.."equipage_vivant.lua")
local TOUS = "clignement bouche_ouverture bouche_forme regard_lacet regard_tangage respiration casque_mettre "
local ACTIONS = {pilote = TOUS.."main_repos_gauche main_repos_droite suivi_tangage_gauche suivi_tangage_droite suivi_roulis_gauche suivi_roulis_droite pause_tete pause_menton pied_gauche pied_droit palonnier frein_gauche frein_droit",
	arriere = TOUS.."frappe souris clic pause clavier frappe_droite", [2] = " ecrire ecrire_boucle", [3] = " ecrire ecrire_boucle", [4] = " cafe", [5] = " cafe", [6] = " cigare"}
local AUTOMATIQUE = {LACET = "tete_lacet", TANGAGE = "tete_tangage", COTE = "tete_gauche_droite", AVANT = "tete_avant_arriere"} -- tête d'une place vide
local valeurs = {}
local function valeur(nom) local h = valeurs[nom] if not h then h = get_param_handle(nom) valeurs[nom] = h end return h:get() end
local etat = {places = {}, lire = function(nom) return tonumber(valeur(nom)) or 0 end, texte = function(nom) return tostring(valeur(nom) or "") end}
local cigare = {pose = get_param_handle("MB_CIGARE_POSE"), main = get_param_handle("MB_CIGARE_MAIN"), bouffee = get_param_handle("MB_CIGARE_BOUFFEE"), fumee = get_param_handle("MB_VIE_A5_FUMEE_MAIN")}
local TOUR_FUMEE, fumee = 7, get_param_handle("MB_FUMEE") -- secondes par tour de fumée du cigare, au poste 5 (le début et la fin se raccordent)
-- Tasses et cigares : un clic change CDE_<objet>, partagée entre les joueurs ; chaque changement demande le geste, sur tous les PC.
local CLICS = {{4, "cafe", "CAFE_OP3"}, {5, "cafe", "CAFE_OP4"}, {6, "cigare", "CIGARE_OP5"}, {6, "cigare", "BOITE_CIGARES_OP5"}}
for _, c in ipairs(CLICS) do c.h = get_param_handle("CDE_"..c[3]) end
local function demandes()
	for p = 4, 6 do etat.places[p].demande = nil end
	for _, c in ipairs(CLICS) do
		local v = (tonumber(c.h:get()) or 0) > 0.5
		if c.v ~= nil and c.v ~= v then
			etat.places[c[1]].demande = c[2]
			if c[2] == "cafe" and etat.places[c[1]].porte then print_message_to_user("Opérateur "..(c[1] - 1).." : casque sur la tête, il ne peut pas boire. Clique sur son casque pour le reposer.", 6) end
		end
		c.v = v
	end
end
local places = {}
for p, d in pairs(PLACES) do
	local c = d.nom
	local l = {d = d, voisin = get_param_handle("MB_PILOTE_"..c), vu = get_param_handle("MB_VU_"..c), corps = get_param_handle("MB_CORPS_"..c), x = {}, sortie = {}, recu = {}}
	for _, m in ipairs(MOUVEMENTS) do l.x[m], l.sortie[m] = 0, get_param_handle("MB_TETE_"..c.."_"..m) l.recu[m] = get_param_handle("TETE_"..c.."_"..m) end
	l.casque, l.porte, l.fil = get_param_handle("CDE_CASQUE_"..c:gsub("^A", "OP")), get_param_handle("MB_PORTE_"..c), get_param_handle("MB_FIL_"..c)
	l.ballant = {{h = get_param_handle("MB_BALLANT_"..c.."_C")}, {h = get_param_handle("MB_BALLANT_"..c.."_A")}} -- de côté, en avant (pour le siège de l'arrière, « de côté » est la longueur de l'avion)
	l.vie, l.parle = {}, get_param_handle("TETE_"..c.."_PARLE")
	for nom in (ACTIONS[p < 2 and "pilote" or "arriere"]..(ACTIONS[p] or "")):gmatch("%S+") do l.vie[nom] = get_param_handle("MB_VIE_"..c.."_"..nom:upper()) end
	etat.places[p] = {}
	places[p] = l
end
-- Tête des autres joueurs : chacun donne la sienne (MB_REGARD_*), Systems/reseau.lua la partage (TETE_<place>_*, environ cinq fois par seconde) ; elle est lissée ici.
local RETARD_AUTRES, regard = 0.25, {}
for _, m in ipairs(MOUVEMENTS) do regard[m] = get_param_handle("MB_REGARD_"..m) end
local je_parle = get_param_handle("MB_REGARD_PARLE")
-- Le milieu du fil est une petite masse tirée par la poitrine à travers un ressort : elle part en retard, dépasse, puis se calme en deux ou trois secondes.
local PULSATION, AMORTI, COURSE, acceleration = 2 * math.pi * 1.1, 0.16, 0.045, get_param_handle("S_ACC") -- battements (rad/s), amortissement, balancement du modèle à 1 (m)
local function balancer(b, ancre, pousse, dt)
	if not b.p or math.abs(ancre - b.p) > 0.5 then b.p, b.v, b.a = ancre, 0, ancre end
	local va = (ancre - b.a) / dt
	b.a = ancre
	b.v = b.v + (PULSATION * PULSATION * (ancre - b.p) - 2 * AMORTI * PULSATION * (b.v - va) + pousse) * dt
	b.p = b.p + b.v * dt
	local x = (b.p - ancre) / COURSE
	b.h:set(x / math.sqrt(1 + x * x)) -- jamais au-delà de la place libre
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
		local h = etat.places[p]
		h.ici, h.assis, h.porte = p == ici, p == ici or l.voisin:get() > 0.5, l.casque:get() > 0.5
		h.pochette = p > 1 and etat.lire("CDE_PLANCHETTE_OP"..(p - 1)) > 0.25 -- planchette sortie : ni écriture, ni café, ni pause
		h.parle = tonumber((h.ici and je_parle or l.parle):get()) or 0
	end
	for p, l in pairs(places) do -- au journal : de quoi comparer deux PC
		local x = etat.places[p].porte
		if l.casque_vu ~= nil and l.casque_vu ~= x and log and log.write then log.write("GLOBALEYE", log.INFO, string.format("casque %s : %s, vu depuis la place %d", l.d.nom, x and "mis" or "reposé", ici)) end
		l.casque_vu = x
	end
	demandes()
	etat.pilote = etat.places[1].assis and (not etat.places[0].assis or valeur("QUI_PILOTE") > 0.5) and 1 or 0 -- copilote seul à l'avant, ou commandes passées : c'est lui qui tient le volant
	local vie = vivant.pas(dt, get_absolute_model_time(), etat)
	for p, l in pairs(places) do
		local vu = p ~= ici and (EQUIPAGE_TOUJOURS_VISIBLE or l.voisin:get() > 0.5) -- personnage entier, avec sa tête
		l.vu:set(vu and 1 or 0)
		local visible, r = vu or p == ici and montre, vie[p]
		l.corps:set(visible and 1 or 0)
		for nom, h in pairs(l.vie) do h:set(visible and r[nom] or 0) end
		if not visible then l.vie.casque_mettre:set(etat.places[p].porte and 1 or 0) end -- personne pour faire le geste : le casque change de place d'un coup
		if p == 6 then
			cigare.pose:set(visible and r.cigare_pose or 0) cigare.main:set(visible and 1 - r.cigare_pose or 0) cigare.bouffee:set(visible and r.bouffee or 0)
			cigare.fumee:set(fumee:get())
		end
		for _, m in ipairs(MOUVEMENTS) do
			local v = 0
			if p == ici then
				if age < SILENCE then v = mouvement(l.d, m) end
				if m == "AVANT" then v = v - l.d.recul end
				v = math.max(-1, math.min(1, v / (m == "AVANT" and v < 0 and l.d.ARRIERE or l.d[m])))
				regard[m]:set(math.floor(v * 50 + 0.5) / 50) -- pas de 2 % : une tête immobile n'envoie rien
				if m ~= "AVANT" then v = v * r.tete end -- son buste, lui, reste derrière ses yeux pendant un geste
			elseif l.voisin:get() > 0.5 then v = math.max(-1, math.min(1, tonumber(l.recu[m]:get()) or 0)) * r.tete
			elseif vu then v = r[AUTOMATIQUE[m]] or 0 end
			l.x[m] = l.x[m] + (v - l.x[m]) * (1 - math.exp(-dt / (p == ici and RETARD or RETARD_AUTRES)))
			l.sortie[m]:set(l.x[m])
		end
		local porte, gauche = r.casque_porte == 1, l.x.COTE * l.d.COTE + l.x.LACET * 0.02
		local avant = l.x.AVANT * (l.x.AVANT < 0 and l.d.ARRIERE or l.d.AVANT)
		l.porte:set(porte and vu and 1 or 0)
		l.fil:set(porte and l.corps:get() > 0.5 and 1 or 0)
		local g = -math.max(-0.6, math.min(0.6, tonumber(acceleration:get()) or 0)) * 9.81 * 0.25 -- freinage et poussée, le long de l'avion
		if l.d.cap == 90 then balancer(l.ballant[1], -gauche, g, dt) balancer(l.ballant[2], avant, 0, dt)
		else balancer(l.ballant[1], gauche, 0, dt) balancer(l.ballant[2], avant, g, dt) end
	end
end
local pas_commun = update
local vue = dofile(EQUIPAGE_CHEMIN.."vue.lua") -- vue trouble sous les G et sans oxygène
function update() pas_commun() bouger_corps(0.02) vue(0.02, get_player_crew_index()) end
