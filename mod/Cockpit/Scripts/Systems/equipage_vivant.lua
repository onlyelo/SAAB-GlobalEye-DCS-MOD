-- Équipage vivant : une seule fonction rend, à chaque pas, la valeur de tous les mouvements des sept personnages. Aucun accès au jeu ici.
--   EQUIPAGE_CHEMIN = LockOn_Options.script_path.."Systems/"     dossier de vie_equipage.lua et volant_pilotes.lua (c'est aussi la valeur prise si rien n'est donné)
--   local vivant = dofile(EQUIPAGE_CHEMIN.."equipage_vivant.lua")
--   local r = vivant.pas(dt, t, etat)     à chaque pas, t = heure de la mission en secondes (la même sur tous les PC)
--     etat = {places = {[0] = {assis =, ici =, porte =, parle =}, ... [6]}, lire = function(nom) ... end, texte = function(nom) ... end, pilote = 0}
--       demande (facultatif) : "cafe", "cigare" ou "ecrire" pendant un seul pas, quand un joueur clique sur l'objet
--       assis : un joueur tient la place ; ici : c'est le joueur de ce PC ; porte : casque voulu sur la tête (CDE_CASQUE_*) ; parle : 0 ou 1 ; pochette (facultatif) : sa planchette est prise, ni café, ni cigare, ni pause, ni écriture
--       lire("S_RA") rend un nombre, texte("S_FMA_LAT") un texte (volant_pilotes.lua) ; pilote : 0 ou 1, qui tient le manche
--   r[p][nom] : valeur de l'action <nom>, noms de actions.json (0 au repos)
--   r[p].tete : 0 à 1, facteur des quatre mouvements de tête d'un joueur (0 pendant un geste qui touche la tête) ; r[p].tete_lacet, tete_tangage, tete_gauche_droite, tete_avant_arriere : la tête d'une place vide, facteur compris, nil si assis
--   r[p].casque_pose, casque_main, casque_porte : 0 ou 1, un seul à la fois ; r[p].cigare_pose : 0 quand Bernard a son cigare en main ; r[p].bouffee : 1 quand sa fumée soufflée se voit
-- Entre deux PC : tout dépend de l'heure et de la place, sauf ce que déclenche un joueur (casque, radio, volant), déjà partagé par le mod.
local E = {}
local C = EQUIPAGE_CHEMIN or LockOn_Options.script_path.."Systems/"
local vie, volant = dofile(C.."vie_equipage.lua"), dofile(C.."volant_pilotes.lua")
E.vie, E.volant = vie, volant
-- Casque : durée du geste (s) et valeurs où il passe de l'accroche à la main, puis de la main à la tête. Place absente : pas de geste, il change d'endroit d'un coup.
E.CASQUE = {[0] = {4, 0.30, 0.80}, [1] = {4, 0.31, 0.82}}
for p = 2, 6 do E.CASQUE[p] = {4, 0.28, 0.78} end
E.PETITS_GESTES = true                       -- pilotes : pause_tete et pause_menton
-- Gestes des opérateurs, un seul à la fois : {nom, poids du tirage}. Un tirage toutes les PERIODE secondes.
local PERIODE = 50
E.GESTES = {[2] = {{"ecrire", 4}, {"pause", 4}, {"clavier", 5}, {false, 1}}, [3] = {{"ecrire", 4}, {"pause", 4}, {"clavier", 5}, {false, 1}}, [4] = {{"cafe", 4}, {"pause", 2}, {"clavier", 3}, {false, 1}},
	[5] = {{"cafe", 4}, {"pause", 2}, {"clavier", 3}, {false, 1}}, [6] = {{"cigare", 5}, {"pause", 2}, {"clavier", 3}}}
-- aller, tenue, retour (s) ; cycle : 0 et 1 sont le repos, un seul passage de 0 à 1 ; tete : la tête se met au neutre ; souris : la main droite doit d'abord être au repos ; vite : retour quand on est interrompu
-- boucle : mouvement joué une fois pendant la tenue (les lignes d'écriture) ; il finit à 0 ou à 1, même pose, avant le retour. L'aller et le retour sont alors à vitesse constante : la douceur est déjà dans l'action.
local DUREES = {pause = {1.1, 2.2, 1.1, tete = true, vite = 0.7}, cafe = {3.4, 1.8, 3.2, tete = true, vite = 1.6}, cigare = {20, 0, 6, tete = true, cycle = true}, clavier = {0.9, 9, 0.9, vite = 0.5}, ecrire = {4.6, 14.5, 4.6, tete = true, vite = 2.5, boucle = true}}
E.DUREES = DUREES
local ATTENTE = 12                           -- geste demandé d'un clic (h.demande = "cafe", "cigare" ou "ecrire", un seul pas) : on attend au plus ce temps que la place soit libre
local etats = {}

local function hasard(a, b, c) local x = math.sin(a * 12.9898 + b * 78.233 + c * 37.719 + 2.3) * 43758.5453 return x - math.floor(x) end
local function doux(x) return x * x * (3 - 2 * x) end
local function vers(x, but, pas) if x < but then return math.min(but, x + pas) end return math.max(but, x - pas) end

-- casque : les autres gestes s'arrêtent, puis le bras part ; rend vrai tant que le geste demande la place
local function casque(s, p, porte, dt, libre)
	local d, but = E.CASQUE[p], porte and 1 or 0
	if not s.c or not d then s.c = but end                                   -- début de mission : déjà à sa place
	local occupe = s.c ~= but or s.c > 0 and s.c < 1
	if occupe and (libre or s.c > 0 and s.c < 1) then s.c = vers(s.c, but, dt / d[1]) end
	return occupe
end

-- le geste en cours à une place arrière : choix, aller, tenue, retour
local function geste(s, p, t, dt, h, occupe, parle)
	-- demandé d'un clic : il passe avant le tirage, et le joueur assis là le voit aussi ; ni casque porté pour le café, ni radio
	if h.demande and s.g == h.demande and not s.fin then s.voulu = true          -- déjà en train de le faire
	elseif h.demande then s.demande, s.reste = h.demande, ATTENTE end
	if s.demande then
		s.reste = s.reste - dt
		if s.reste <= 0 or s.demande == "cafe" and h.porte or s.demande == "ecrire" and h.pochette then s.demande = nil
		elseif s.g then s.fin, s.vite = true, true                              -- le geste en cours finit vite
		elseif not occupe and not parle then s.g, s.t, s.x, s.fin, s.voulu, s.demande = s.demande, 0, 0, false, true, nil end
	end
	local n = math.floor((t + p * 17) / PERIODE)
	if not s.g and not s.demande and s.n ~= n then
		local depart = n * PERIODE - p * 17 + hasard(n, p, 1) * (PERIODE - 25)
		if t >= depart then
			s.n = n
			local L, somme = E.GESTES[p], 0
			for _, g in ipairs(L) do somme = somme + g[2] end
			local x = hasard(n, p, 2) * somme
			local nom
			for _, g in ipairs(L) do x = x - g[2] if x < 0 then nom = g[1] break end end
			local tete = nom and DUREES[nom].tete
			if nom and t < depart + 2 and not occupe and not (tete and (h.ici or parle or h.pochette)) and not (nom == "cafe" and h.porte) then s.g, s.t, s.x, s.fin, s.voulu = nom, 0, 0, false, nil end
		end
	end
	if not s.g then return end
	local d = DUREES[s.g]
	if occupe or d.tete and parle or s.g == "cafe" and h.porte or s.g == "ecrire" and h.pochette or d.tete and not s.voulu and (h.ici or h.pochette) then s.fin, s.vite = true, true end
	if s.t == 0 and s.x == 0 and (s.lib > 0 or s.f > 0) and not s.fin then return end -- la main finit d'abord ce qu'elle fait
	s.t = s.t + dt
	if d.cycle then                                                          -- cigare : interrompu, il finit vite par le bout le plus proche
		s.sens = s.fin and (s.sens or (s.x < 0.5 and -1 or 1)) or nil
		s.x = s.x + (s.fin and s.sens * dt / d[3] or dt / d[1])
		if s.x <= 0 or s.x >= 1 then s.g, s.x, s.vite, s.sens = nil, 0, nil, nil end
		return
	end
	if d.boucle and s.x == 1 and (s.b or 0) < 1 then                         -- écriture : interrompue, la pointe rejoint le bout le plus proche en 1 s au plus
		local b = s.b or 0
		s.sens = s.fin and (s.sens or (b < 0.5 and -1 or 1)) or nil
		s.b = b + (s.fin and s.sens * dt / 2 or dt / d[2])
		if s.b > 0 and s.b < 1 then return end
		s.b, s.sens, s.fin = 1, nil, true
	end
	if s.fin or s.t > d[1] + d[2] then
		s.fin = true
		if s.d == 0 then s.x = s.x - dt / (s.vite and d.vite or d[3]) end    -- la frappe de la main droite finit son tour
		if s.x <= 0 then s.g, s.x, s.vite, s.b = nil, 0, nil, nil end
	else s.x = math.min(1, s.x + dt / d[1]) end
end

function E.pas(dt, t, etat)
	local r, tirage = {}, etat.tirage or 0
	-- les deux pilotes : volant, cuisses, petits gestes
	local plus = {pilote = etat.pilote or 0, casque = function(p) return etats[p] and etats[p].occupe end, sans_geste = function(p) return not E.PETITS_GESTES or etat.places[p].ici end}
	local pilotes = volant.pas(dt, t, etat.lire, etat.texte, plus)
	E.phase = volant.phase
	for p = 0, 6 do
		local h, s = etat.places[p], etats[p]
		if not s then s = {x = 0, lib = 0, f = 0, d = 0, cl = 0, tete = 1} etats[p] = s end
		local parle = h.parle == true or (tonumber(h.parle) or 0) > 0.5
		local v = vie.ajouter(vie.valeurs(t, p, h.assis, tirage), vie.parole(t, p, parle, tirage, nil, h.assis))
		s.occupe = casque(s, p, h.porte, dt, s.tete == 0 and (p > 1 or volant.pret_casque[p]) and s.x == 0 and s.lib == 0 and s.f == 0 and s.d == 0)
		local libre = 1
		if p < 2 then
			for nom, x in pairs(pilotes[p]) do v[nom] = x end
			libre = 1 - doux(math.min(1, 2 * (v.pause_tete + v.pause_menton)))
			v.respiration = math.sin(6.2832 * (t / 4.4 + p * 0.37))
		else
			geste(s, p, t, dt, h, s.occupe, parle)
			local g = s.g
			local x = g and (DUREES[g].cycle or DUREES[g].boucle) and s.x or doux(s.x)
			-- main gauche au clavier : des rafales de neuf touches (1,5 s) ; à deux mains, presque sans arrêt
			local deux = g == "clavier"
			local k = math.floor(t / 4.3 + p * 0.31)
			local tape = not s.occupe and (not g or deux) and hasard(k, p, 3) < (deux and 0.9 or 0.6) and t / 4.3 + p * 0.31 - k < (hasard(k, p, 4) < 0.5 and 0.33 or 0.68)
			if s.f > 0 or tape then s.f = s.f + dt / 1.5 if s.f >= 1 then s.f = tape and s.f - 1 or 0 end end
			local tape2 = deux and s.x == 1 and not s.fin and s.t < DUREES.clavier[1] + DUREES.clavier[2] - 1.2 and hasard(k, p, 5) < 0.95
			if s.d > 0 or tape2 then s.d = s.d + dt / 1.72 if s.d >= 1 then s.d = tape2 and s.d - 1 or 0 end end
			-- souris : un déplacement, un arrêt, parfois un clic ; elle revient au centre avant que la main la quitte
			if s.cl == 0 then s.lib = vers(s.lib, (g or s.occupe) and 0 or 1, dt / 0.5) end
			local m = math.floor(t / 2.7 + p * 0.43)
			local u, a, b = (t / 2.7 + p * 0.43 - m) * 2.7, 2 * hasard(m - 1, p, 6) - 1, 2 * hasard(m, p, 6) - 1
			local dure = 0.25 + 0.35 * math.abs(b - a)
			v.souris = (a + (b - a) * doux(math.min(1, u / dure))) * doux(s.lib)
			u = (u - dure - 0.12) / 0.3
			if s.cl > 0 then s.cl = s.cl + dt / 0.3 if s.cl >= 1 then s.cl = 0 end   -- un clic commencé se termine
			elseif s.lib == 1 and not g and not s.occupe and u > 0 and u < 0.2 and s.m ~= m and hasard(m, p, 7) < 0.6 then s.cl, s.m = dt / 0.3, m end
			v.clic = s.cl
			v.frappe, v.frappe_droite = s.f, s.d
			v.pause, v.clavier, v.cafe, v.cigare, v.ecrire = 0, 0, 0, 0, 0
			v.ecrire_boucle = s.b and s.b < 1 and s.b or 0                    -- 0 et 1 : même pose
			if g then v[g] = x if DUREES[g].tete then local y = DUREES[g].cycle and 5 * math.min(x, 1 - x) or 2 * x libre = 1 - doux(math.min(1, y)) end end
			v.respiration = 0.5 - 0.5 * math.cos(6.2832 * (t / 4.2 + p * 0.37))
			v.cigare_pose = v.cigare > 0.18 and v.cigare < 0.85 and 0 or 1
			v.bouffee = v.cigare > 0.53 and v.cigare < 0.76 and 1 or 0
		end
		s.tete = vers(s.tete, s.occupe and 0 or 1, dt / 0.5)
		v.tete = libre * doux(s.tete)
		for _, nom in ipairs({"tete_lacet", "tete_tangage", "tete_gauche_droite", "tete_avant_arriere"}) do if v[nom] then v[nom] = v[nom] * v.tete end end
		local d = E.CASQUE[p]
		v.casque_mettre = s.c
		v.casque_pose = (d and s.c <= d[2] or not d and s.c == 0) and 1 or 0
		v.casque_porte = (d and s.c >= d[3] or not d and s.c == 1) and 1 or 0
		v.casque_main = 1 - v.casque_pose - v.casque_porte
		r[p] = v
	end
	return r
end
return E
