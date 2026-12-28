-- Vie de l'équipage : clignements, regard, petits mouvements de tête et parole des sept personnages.
-- Fonction pure : le même temps, la même place et le même tirage donnent toujours les mêmes valeurs. Rien à mémoriser, rien à envoyer par le réseau :
-- avec l'heure de la mission (get_absolute_model_time) et le même tirage, tous les PC voient la même chose.
--   local vie = dofile(LockOn_Options.script_path.."Systems/vie_equipage.lua")
--   local v = vie.valeurs(t, p, joueur, tirage)     t en secondes ; p = 0 à 6 (G, D, A1 à A5, comme PLACES dans corps.lua) ; joueur = true si la place est tenue par quelqu'un ; tirage facultatif
--   v.clignement 0 (ouvert) à 1 (fermé) ; v.regard_lacet -1 (sa droite) à 1 (sa gauche) ; v.regard_tangage -1 (bas) à 1 (haut)
--   v.tete_lacet, v.tete_tangage, v.tete_gauche_droite, v.tete_avant_arriere : -1 à 1, absents (nil) pour un joueur, sa tête reste à lui
--   local b = vie.parole(t, p, parle, tirage, niveau, joueur)     à appeler à chaque pas pour les sept, qu'ils parlent ou non (voir plus bas) ; puis vie.ajouter(v, b) met la bouche dans v
-- Les noms sont ceux des actions de Blender, sans numéro d'argument. Pour le mod : vie.poser(v, "A1", get_param_handle) écrit MB_CLIGNEMENT_A1, MB_REGARD_YEUX_A1_LACET, MB_BOUCHE_A1, MB_BOUCHE_FORME_A1...
-- (MB_REGARD_* tout court existe déjà : c'est la tête du joueur) et rend les quatre valeurs de tête, à mettre dans v de bouger_corps quand le siège est vide.
-- Chacun son tour : le temps est coupé en tours de 4,5 s, chaque tour en 7 créneaux de 0,64 s, un par personnage, tirés au sort. Personne ne bouge hors de son créneau.
local V = {}
local TOUR, PLACES = 4.5, 7
local CRENEAU = TOUR / PLACES
local FERME, TIENT, OUVRE = 0.05, 0.02, 0.08 -- un clignement : 0,15 s
local DOUBLE, ECART = 0.18, 0.12             -- part des clignements doublés, pause entre les deux (s)
local FLOU = 0.2                             -- départ du clignement dans le créneau, tiré entre 0 et FLOU (s) : au-delà, deux clignements pourraient être à moins de 3 s ou à plus de 6 s
local SACCADE, TETE = 0.12, 0.60             -- durée d'un coup d'œil, d'un mouvement de tête (s) ; TETE < CRENEAU
local CALME = 6                              -- tous les 6 tours au plus, on choisit un nouveau point à regarder
local COURSE_TETE = {LACET = 80, TANGAGE = 40} -- degrés à 1, comme corps.lua
local COURSE_YEUX = {LACET = 25, TANGAGE = 15}
local CALOTTE = {[6] = 10}                   -- A5 : ses yeux ne tournent que de 10 degrés de côté dans le modèle
-- Ce que chacun regarde : lacet (sa gauche +), tangage (haut +), en degrés, et poids du tirage.
local AVANT = {{0, 0, 4}, {4, -14, 3}, {-3, -9, 2}, {0, -20, 1}}
local VUES = {
	[0] = {{32, -3, 1.2}, {-28, -16, 1.2}, {-42, -2, 0.5}}, -- commandant : sa fenêtre à gauche, le pupitre central, le copilote
	[1] = {{-32, -3, 1.2}, {28, -16, 1.2}, {42, -2, 0.5}},
}
for p = 0, 1 do for i, r in ipairs(AVANT) do table.insert(VUES[p], i, r) end end
for p = 2, 6 do VUES[p] = {{0, -3, 4}, {13, -4, 2.5}, {-13, -4, 2.5}, {3, -20, 1.8}, {-6, 6, 0.7}, {p > 2 and -38 or 20, -4, 0.35}, {p < 6 and 38 or -20, -4, 0.35}} end -- écrans, clavier, voisins (sa gauche est vers la queue)

-- hasard sans mémoire : 0 à 1, à partir de trois nombres
local function hasard(a, b, c)
	local x = math.sin(a * 12.9898 + b * 78.233 + c * 37.719 + 4.1) * 43758.5453
	x = x - math.floor(x)
	x = math.sin(x * 917.31 + b * 3.7 + c) * 24634.6345
	return x - math.floor(x)
end
local function doux(x) if x <= 0 then return 0 elseif x >= 1 then return 1 end return x * x * (3 - 2 * x) end
local function borne(x) return x < -1 and -1 or x > 1 and 1 or x end

-- Rang du personnage dans le tour n : son rang de base, parfois échangé avec un voisin. Il ne bouge donc que d'un cran : jamais plus de 6 s ni moins de 3 s entre deux clignements.
local function rang(p, n, tirage)
	local r = (p * 3 + math.floor(tirage)) % PLACES
	local pair = n % 2
	local a = r - (r - pair) % 2 -- première place de la paire
	if a < 0 or a + 1 >= PLACES then return r end
	if hasard(n, a, tirage + 0.5) < 0.5 then return r == a and a + 1 or a end
	return r
end
-- début du créneau du personnage p au tour n
function V.debut(p, n, tirage) return n * TOUR + rang(p, n, tirage or 0) * CRENEAU end
V.CRENEAU, V.TOUR = CRENEAU, TOUR

-- Point regardé après le tour n : cap, hauteur, et position du buste ; il change une fois sur deux environ.
local function change(p, n, tirage) return n % CALME == p % CALME or hasard(n, p, tirage + 11) < 0.45 end
local function attention(p, n, tirage)
	while not change(p, n, tirage) do n = n - 1 end
	local vues, total = VUES[p], 0
	for _, r in ipairs(vues) do total = total + r[3] end
	local x, r = hasard(n, p, tirage + 23) * total, vues[1]
	for _, q in ipairs(vues) do r = q x = x - q[3] if x < 0 then break end end
	return {
		lacet = r[1] + (hasard(n, p, tirage + 31) - 0.5) * 6, tangage = r[2] + (hasard(n, p, tirage + 37) - 0.5) * 4,
		cote = (hasard(n, p, tirage + 41) - 0.5) * 0.24, avant = (hasard(n, p, tirage + 43) - 0.5) * 0.24}
end
-- Ce que la tête prend du chemin : rien pour un petit écart (les yeux suffisent), presque tout au-delà.
local function part(x) local a = math.abs(x) return (x < 0 and -1 or 1) * math.max(0, a - 7) * 0.8 end
-- Petit coup d'œil autour du point regardé, nouveau à chaque tour.
local function ecart(p, n, tirage) return (hasard(n, p, tirage + 53) - 0.5) * 9, (hasard(n, p, tirage + 59) - 0.5) * 5 end

local function paupiere(x) -- x : secondes depuis le début du clignement
	if x <= 0 then return 0 elseif x < FERME then return doux(x / FERME) elseif x < FERME + TIENT then return 1 end
	return 1 - doux((x - FERME - TIENT) / OUVRE)
end

-- Gestes des autres animations, à brancher ici : une fonction (t, p, joueur, tirage, V) qui rend une table {nom = valeur}, ajoutée au résultat.
-- Pour ne pas bouger en même temps qu'un autre, un geste court se joue dans le créneau du personnage : V.debut(p, n, tirage), long de V.CRENEAU.
-- Un geste long (main qui quitte le clavier) prend plusieurs tours : le commencer dans le créneau, et n'en donner qu'à un personnage à la fois.
V.GESTES = {respiration = false, mains_repos = false, frappe = false, souris = false}

function V.valeurs(t, p, joueur, tirage)
	tirage = tirage or 0
	local n = math.floor(t / TOUR)
	if t < V.debut(p, n, tirage) then n = n - 1 end -- dernier créneau commencé
	local x = t - V.debut(p, n, tirage)
	local r = {}
	-- clignement, à un moment tiré au sort dans le créneau
	local duree = FERME + TIENT + OUVRE
	local double = hasard(n, p, tirage + 71) < DOUBLE
	local depart = hasard(n, p, tirage + 73) * FLOU
	local c = paupiere(x - depart)
	if double then c = math.max(c, paupiere(x - depart - duree - ECART)) end
	-- regard : les yeux partent d'abord, la tête suit, et les yeux se recentrent pendant qu'elle tourne
	local a, b = attention(p, n - 1, tirage), attention(p, n, tirage)
	local ea, eha = ecart(p, n - 1, tirage)
	local eb, ehb = ecart(p, n, tirage)
	local s, h = doux(x / SACCADE), doux(x / TETE)
	local tl, tt = part(a.lacet) + (part(b.lacet) - part(a.lacet)) * h, part(a.tangage) + (part(b.tangage) - part(a.tangage)) * h
	local k = 1
	if joueur then k, tl, tt = 0.4, 0, 0 end -- sa tête est à lui : ses yeux restent près du centre
	local course = CALOTTE[p] or COURSE_YEUX.LACET
	local yl, yt = borne(((a.lacet + ea) * k - tl) / course), borne(((a.tangage + eha) * k - tt) / COURSE_YEUX.TANGAGE)
	yl, yt = yl + (borne(((b.lacet + eb) * k - tl) / course) - yl) * s, yt + (borne(((b.tangage + ehb) * k - tt) / COURSE_YEUX.TANGAGE) - yt) * s
	-- Yeux levés, la paupière part de plus haut : le regard redescend le temps du clignement. Yeux baissés, elle est déjà descendue : elle a moins de chemin.
	if yt > 0 then yt = yt * (1 - c) else c = c * (1 + 0.1 * yt) end
	r.clignement, r.regard_lacet, r.regard_tangage = c, yl, yt
	if not joueur then
		r.tete_lacet, r.tete_tangage = borne(tl / COURSE_TETE.LACET), borne(tt / COURSE_TETE.TANGAGE)
		r.tete_gauche_droite, r.tete_avant_arriere = a.cote + (b.cote - a.cote) * h, a.avant + (b.avant - a.avant) * h
	end
	for _, g in pairs(V.GESTES) do if g then for nom, v in pairs(g(t, p, joueur, tirage, V) or {}) do r[nom] = v end end end
	return r
end

-- PAROLE. La bouche bouge tant que parle est vrai. b.bouche_ouverture 0 (fermée) à 1 ; b.bouche_forme -1 (« ou ») à 1 (« i »), 0 = neutre.
--   parle : vrai ou faux (le fondu de 0,1 s est fait ici, seule chose mémorisée, par place), ou un nombre de 0 à 1 si le mod fait le fondu lui-même
--   niveau : facultatif, volume de la voix de 0 à 1 s'il est connu : il remplace les syllabes inventées ; la forme des lèvres reste tirée au sort
--   joueur : vrai si la place est tenue par quelqu'un : la bouche seule, ni hochement ni clignement en plus
-- Le texte inventé ne dépend que de l'heure, de la place et du tirage : tous les PC montrent les mêmes syllabes.
local PHRASE = 2.8                           -- une phrase toutes les 2,8 s en moyenne, souffle compris
local FONDU = 0.1
local HOCHE, TOURNE = 1.4, 0.9               -- hochement de tête en parlant, degrés
-- voyelles : ouverture, forme, poids du tirage (a, è, é, i, e, o, on, ou)
local VOYELLES = {{0.95, 0.05, 3}, {0.70, 0.35, 2}, {0.50, 0.60, 2.5}, {0.34, 1.00, 2}, {0.45, -0.25, 2}, {0.62, -0.60, 1.5}, {0.50, -0.80, 1.2}, {0.34, -1.00, 1.5}}
local TOTAL = 0 for _, q in ipairs(VOYELLES) do TOTAL = TOTAL + q[3] end
local phrases, fondu = {}, {}
local function debut_phrase(k, p, tirage) return (k + 0.30 * (hasard(k, p, tirage + 101) - 0.5)) * PHRASE + p * 0.37 end
-- Phrase k : liste de points {heure, ouverture, forme} ; entre deux points, on glisse en douceur.
local function phrase(k, p, tirage)
	local a, b = debut_phrase(k, p, tirage), debut_phrase(k + 1, p, tirage)
	local souffle = 0.22 + 0.22 * hasard(k, p, tirage + 103)
	local f, cadence = b - souffle, 4.3 + 1.5 * hasard(k, p, tirage + 107)
	local n = math.floor((f - a) * cadence + 0.5)
	local poids, somme, mots, reste = {}, 0, {}, 0
	for j = 1, n do
		poids[j] = 0.75 + 0.5 * hasard(k * 64 + j, p, tirage + 109) somme = somme + poids[j]
		if reste == 0 then reste = 1 + math.floor(hasard(k * 64 + j, p, tirage + 113) * 3.99) mots[j] = true end -- mots de 1 à 4 syllabes
		reste = reste - 1
	end
	local L, x = {{a, 0.03, 0}}, a
	for j = 1, n do
		local d, r, q = (f - a) * poids[j] / somme, hasard(k * 64 + j, p, tirage + 127) * TOTAL, VOYELLES[1]
		for _, y in ipairs(VOYELLES) do q = y r = r - y[3] if r < 0 then break end end
		local force = (mots[j] and 1 or 0.80) * (0.72 + 0.28 * hasard(k * 64 + j, p, tirage + 131)) * (1 - 0.18 * j / n) -- le début des mots porte, la fin de phrase baisse
		local o = q[1] * force
		if j > 1 then -- consonne avant la syllabe : m, b, p ferment tout à fait ; un mot sur deux commence lèvres presque closes
			local m = hasard(k * 64 + j, p, tirage + 137)
			local c = m < 0.24 and 0 or (mots[j] and 0.05 or 0.16) + 0.12 * m
			L[#L + 1] = {x, math.min(c, o * 0.7), 0.5 * (L[#L][3] + q[2] * 0.75)}
		end
		L[#L + 1] = {x + d * 0.45, o, q[2] * (0.60 + 0.25 * force)}
		x = x + d
	end
	L[#L + 1] = {f + 0.03, 0.02, 0}
	L[#L + 1] = {f + souffle * 0.55, 0.10, 0}  -- il reprend son souffle
	L[#L + 1] = {b, 0.03, 0}
	return {k = k, tirage = tirage, a = a, b = b, f = f, L = L, i = 1}
end
local function texte(t, p, tirage)
	local h = phrases[p]
	if not h or h.tirage ~= tirage or t < h.a or t >= h.b then
		local k = math.floor((t - p * 0.37) / PHRASE)
		if t < debut_phrase(k, p, tirage) then k = k - 1 elseif t >= debut_phrase(k + 1, p, tirage) then k = k + 1 end
		h = phrase(k, p, tirage) phrases[p] = h -- gardée pour ne pas la refaire à chaque pas ; elle ne dépend que de k, p et du tirage
	end
	local L, i = h.L, h.i
	if L[i][1] > t then i = 1 end
	while L[i + 1] and L[i + 1][1] <= t do i = i + 1 end
	h.i = i
	local u, w = L[i], L[i + 1] or L[i]
	local s = w[1] > u[1] and doux((t - u[1]) / (w[1] - u[1])) or 1
	return u[2] + (w[2] - u[2]) * s, u[3] + (w[3] - u[3]) * s, h
end
function V.parole(t, p, parle, tirage, niveau, joueur)
	tirage = tirage or 0
	local n
	if type(parle) == "number" then n = math.max(0, math.min(1, parle))
	else
		local e = fondu[p]
		if not e or t < e.t or t - e.t > 1 then e = {t = t, n = 0} fondu[p] = e end -- premier appel, retour en arrière ou longue coupure : on repart bouche fermée
		e.n = math.max(0, math.min(1, e.n + (parle and 1 or -1) * (t - e.t) / FONDU)) e.t = t n = e.n
	end
	if n <= 0 then return {bouche_ouverture = 0, bouche_forme = 0} end
	n = doux(n)
	local o, f, h = texte(t, p, tirage)
	if niveau then
		niveau = math.max(0, math.min(1, niveau))
		o = niveau ^ 0.7 * (1 - 0.25 * math.abs(f)) f = f * math.min(1, niveau * 3)
	end
	local r = {bouche_ouverture = o * n, bouche_forme = borne(f) * n}
	if not joueur then
		-- hochement lent qui appuie les mots, et un clignement en fin de phrase une fois sur trois
		local a, q = hasard(h.k, p, tirage + 149), 0.7 + 0.5 * hasard(h.k, p, tirage + 151)
		local e = doux((t - h.a) / 0.3) * doux((h.b - t) / 0.3) * n
		r.tete_tangage = -HOCHE / COURSE_TETE.TANGAGE * e * (0.45 + 0.55 * math.sin(6.2832 * ((t - h.a) * q + a)))
		r.tete_lacet = TOURNE / COURSE_TETE.LACET * e * math.sin(6.2832 * ((t - h.a) * q * 0.45 + a * 3.1))
		r.clignement = hasard(h.k, p, tirage + 157) < 0.35 and n >= 1 and paupiere(t - h.f - 0.04) or 0
	end
	return r
end
-- Met la parole b dans les valeurs v : la bouche, le hochement ajouté à la tête, le clignement en plus.
function V.ajouter(v, b)
	v.bouche_ouverture, v.bouche_forme = b.bouche_ouverture, b.bouche_forme
	if v.tete_lacet and b.tete_lacet then v.tete_lacet, v.tete_tangage = borne(v.tete_lacet + b.tete_lacet), borne(v.tete_tangage + b.tete_tangage) end
	local c = b.clignement or 0
	if c > v.clignement then v.clignement = c if v.regard_tangage > 0 then v.regard_tangage = v.regard_tangage * (1 - c) end end
	return v
end

-- Écrit clignement, regard et bouche dans les paramètres du mod ; rend la tête dans l'ordre de MOUVEMENTS (LACET, TANGAGE, COTE, AVANT), ou nil pour un joueur.
function V.poser(v, nom, param)
	param("MB_CLIGNEMENT_"..nom):set(v.clignement)
	param("MB_REGARD_YEUX_"..nom.."_LACET"):set(v.regard_lacet)
	param("MB_REGARD_YEUX_"..nom.."_TANGAGE"):set(v.regard_tangage)
	if v.bouche_ouverture then param("MB_BOUCHE_"..nom):set(v.bouche_ouverture) param("MB_BOUCHE_FORME_"..nom):set(v.bouche_forme) end
	if v.tete_lacet then return {LACET = v.tete_lacet, TANGAGE = v.tete_tangage, COTE = v.tete_gauche_droite, AVANT = v.tete_avant_arriere} end
end
return V
