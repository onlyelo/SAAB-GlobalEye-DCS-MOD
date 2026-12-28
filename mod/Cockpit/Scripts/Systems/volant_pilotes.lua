-- Qui tient le volant, et les petits gestes des deux pilotes : règles de Luke (28/12/2026).
--   Décollage et approche : les deux pilotes ont les deux mains sur le volant. Le reste du temps, le copilote a les mains sur les genoux.
--   Commandant : pilote automatique coupé, il garde toujours au moins une main sur le volant (il peut se gratter de l'autre) ; pilote automatique en marche, il peut lâcher une main ou les deux.
--   Les pieds vont avec les mains : sur le palonnier quand les deux mains tiennent le volant, posés à plat devant le siège sinon.
--   Dès qu'on manoeuvre ou que le pilote automatique se coupe, tout revient sur le volant très vite.
--   local volant = dofile(LockOn_Options.script_path.."Systems/volant_pilotes.lua")
--   local r = volant.pas(dt, t, lire, texte, plus)     à chaque pas, t = heure de la mission ; lire("S_RA") rend un nombre, texte("S_FMA_LAT") un texte
--     plus (facultatif) = {casque = function(p) ... end, pilote = 0}     sans_geste(p) : vrai pour interdire les petits gestes à cette place ; casque(p) : geste du casque en cours à la place p (0 = G, 1 = D) ; pilote : place de celui qui tient le manche
--   r[0] (G) et r[1] (D) : main_repos_gauche, main_repos_droite (0 = volant, 1 = cuisse), suivi_roulis_*, suivi_tangage_* (-1 à 1), pause_tete, pause_menton (0 à 1),
--     pied_gauche, pied_droit (0 = au plancher, 1 = sur la pédale), palonnier (-1 à 1), frein_gauche, frein_droit (0 à 1)
--   volant.phase : "SOL", "DECOLLAGE", "VOL", "APPROCHE"
-- Noms des actions de Blender, sans numéro d'argument. Aucun nouvel échange réseau si les paramètres lus sont déjà partagés entre joueurs.
local M = {phase = "SOL"}
local DUREE, VITE, DECALAGE = 1.5, 0.45, 0.35 -- un geste tranquille (s) ; reprise du volant quand on manoeuvre ; la seconde main part un peu après la première
local MANOEUVRE, CALME = 0.06, 6         -- manche (-1 à 1) au-delà duquel on manoeuvre ; secondes sans y toucher avant de relâcher
local HAUT, BAS = 1500, 2500             -- pieds : fin du décollage ; plafond de l'approche à vue
local ROULE, LENT = 40, 40               -- noeuds au sol : course au décollage ; fin de l'atterrissage
local TOUR = 40                          -- toutes les 40 s, pilote automatique en marche, le commandant peut changer ses mains de place
local PAUSE = {ecart = 75, aller = 1.3, tenue = 2.4, retour = 1.1} -- un petit geste toutes les 75 s environ par pilote
local MAINS, GESTES = {"gauche", "droite"}, {"pause_tete", "pause_menton"}
local MAIN_PAUSE = {[0] = "droite", [1] = "droite"} -- main qui fait le petit geste ; G part du volant, D de sa cuisse
local PIED = {gauche = {0.15, "S_PEDALE_FREIN_G"}, droit = {0.4, "S_PEDALE_FREIN_D"}} -- départ après les mains (s), pédale de frein
local PIED_DUREE = 1.1                   -- s : la cuisse a fini de bouger avant que la main s'y pose
local CASQUE_MAIN = {[0] = "gauche", [1] = "droite"} -- main qui va chercher le casque ; elle part du volant, sans le suivre
M.pret_casque = {}                                                             -- pret_casque[p] : cette main est prête à partir
local mains, gestes, calme, auto_avant = {}, {}, 99, false
for p = 0, 1 do mains[p] = {gauche = {x = 0, v = 0, a = 0}, droite = {x = 0, v = 0, a = 0}} gestes[p] = {x = 0, l = 1} end
local pieds = {}
for p = 0, 1 do pieds[p] = {gauche = {x = 0, v = 0, a = 0}, droit = {x = 0, v = 0, a = 0}} end
M.MAIN_PAUSE = MAIN_PAUSE

local function hasard(a, b) local x = math.sin(a * 12.9898 + b * 78.233 + 4.1) * 43758.5453 return x - math.floor(x) end
local function doux(x) return x * x * (3 - 2 * x) end

-- Phase du vol. APPROCHE : LOC ou GS pris ou armé, remise de gaz, ou approche à vue (train sorti, volets, près du sol).
local function phase(lire, texte)
	local sol, ra, v = lire("S_SOL_VOL") > 0.5, lire("S_RA"), lire("S_SOL")
	local ver, ph = texte("S_FMA_VER"), M.phase
	local radio = texte("S_FMA_LAT") == "LOC" or ver == "GS" or ver == "GA" or texte("S_FMA_LAT_ARME") == "LOC" or texte("S_FMA_VER_ARME") == "GS"
	if sol then
		if ph == "APPROCHE" then return v < LENT and "SOL" or ph end          -- jusqu'à la fin du freinage
		if ph == "VOL" then return "APPROCHE" end                             -- posé sans approche reconnue
		if v > ROULE or ver == "TO" then return "DECOLLAGE" end
		return v < LENT - 10 and "SOL" or ph
	end
	if ph == "SOL" then ph = "DECOLLAGE" end
	if ph == "DECOLLAGE" then return ra > HAUT and "VOL" or ph end
	local train = math.min(lire("S_TRAIN1"), lire("S_TRAIN2"), lire("S_TRAIN3")) > 0.9
	if radio or train and ra < BAS and lire("S_VOLETS") > 10 then return "APPROCHE" end
	if ph == "APPROCHE" and ra < HAUT then return ph end                      -- près du sol, on ne lâche pas
	return "VOL"
end

function M.pas(dt, t, lire, texte, plus)
	M.phase = phase(lire, texte)
	local roulis, tangage, auto = lire("VOLANT_ROULIS"), lire("VOLANT_TANGAGE"), lire("PA_ENGAGE") > 0.5
	local pilote = plus and plus.pilote or 0                                  -- 0 : le commandant ; 1 : le copilote, si c'est un joueur et qu'il tient le manche
	if math.abs(lire("MANCHE_R")) > MANOEUVRE or math.abs(lire("MANCHE_T")) > MANOEUVRE or math.abs(lire("MANCHE_L")) > MANOEUVRE or auto_avant and not auto then calme = 0 else calme = calme + dt end
	auto_avant = auto
	local tient = calme < CALME or M.phase == "DECOLLAGE" or M.phase == "APPROCHE"
	local sortie = {}
	for p = 0, 1 do
		local g, occupe = gestes[p], plus and plus.casque and plus.casque(p)
		local commande = p == pilote
		-- où vont les mains
		local veut = {gauche = 0, droite = 0}
		if M.phase == "VOL" or M.phase == "SOL" then
			if not commande then veut.gauche, veut.droite = 1, 1
			elseif auto and not tient then
				local h = hasard(math.floor(t / TOUR), 7)
				if h < 0.35 then veut.droite = 1 elseif h < 0.6 then veut.gauche, veut.droite = 1, 1 end
			end
		end
		local pedales = veut.gauche + veut.droite == 0 and 1 or 0                -- un petit geste ou le casque ne fait pas bouger les pieds
		-- petit geste : la main part du volant (G) ou de la cuisse (D), l'autre ne bouge pas
		local base, m = p, MAIN_PAUSE[p]
		local presse = tient and (commande or M.phase ~= "VOL")
		local sans = plus and plus.sans_geste and plus.sans_geste(p)              -- petits gestes interdits à cette place
		local pret = not sans and mains[p][m].x == base and veut[m] == base and not occupe and not presse
		if g.nom then
			g.t = g.t + dt
			if presse or occupe or sans then g.vite = true end
			if g.vite then g.x = math.max(0, g.x - dt / VITE)
			elseif g.t < PAUSE.aller then g.x = g.t / PAUSE.aller
			elseif g.t < PAUSE.aller + PAUSE.tenue then g.x = 1
			else g.x = math.max(0, g.x - dt / PAUSE.retour) end
			if g.x <= 0 and g.t > dt then g.nom = nil end
		else
			local n = math.floor((t + p * 31) / PAUSE.ecart)
			local depart = n * PAUSE.ecart - p * 31 + hasard(n, p + 3) * (PAUSE.ecart - 10)
			if pret and t >= depart and t < depart + 1 and g.fait ~= n then g.nom, g.t, g.x, g.vite, g.fait = GESTES[hasard(n, p + 5) < 0.5 and 1 or 2], 0, 0, false, n end
		end
		local r = {pause_tete = 0, pause_menton = 0}
		if g.nom then
			local v = doux(g.x)
			if g.x == 1 then v = 1 - 0.09 * (1 - math.cos(2 * math.pi * 2.5 * (g.t - PAUSE.aller))) end -- le frottement, entre 0,82 et 1
			r[g.nom] = v
			veut[m] = base                                                     -- la main du geste revient d'abord d'où elle est partie
			if p == 1 and presse then veut[m] = 0 end
		end
		if occupe then veut[CASQUE_MAIN[p]] = 0 end
		g.l = occupe and math.max(0, g.l - dt / 0.4) or math.min(1, g.l + dt / 0.4)
		for i, c in ipairs(MAINS) do
			local e = mains[p][c]
			if veut[c] ~= e.v then e.v, e.a = veut[c], veut[c] == 1 and (i - 1) * DECALAGE + p * 0.5 or 0 end -- lâcher : pas tous ensemble ; reprendre : tout de suite
			if e.v == 1 and occupe then e.a = math.max(e.a, dt) end
			if e.a > 0 then e.a = e.a - dt
			elseif e.v > e.x then e.x = math.min(e.v, e.x + dt / DUREE)
			else e.x = math.max(e.v, e.x - dt / (calme < 1 and commande and VITE or DUREE * 0.7)) end
			local x, k = doux(e.x), 1
			if c == m then                                                    -- la main levée ne suit plus le volant ; celle du copilote redescend par la cuisse, sinon elle traverse son visage
				local haut = r.pause_tete + r.pause_menton
				k = math.max(0, math.min(1, (0.6 - haut) / 0.35))
				if p == 1 then x = math.max(x, math.min(1, haut / 0.75)) end
			end
			if c == CASQUE_MAIN[p] then k = k * doux(g.l) end
			r["main_repos_"..c], r["suivi_roulis_"..c], r["suivi_tangage_"..c] = x, roulis * (1 - x) * k, tangage * (1 - x) * k
		end
		local moyen = 0
		for c, q in pairs(PIED) do
			local e = pieds[p][c]
			if e.v ~= pedales then e.v, e.a = pedales, pedales == 1 and calme >= 1 and q[1] or 0 end
			if e.a > 0 then e.a = e.a - dt
			elseif e.v > e.x then e.x = math.min(1, e.x + dt / (calme < 1 and commande and VITE or PIED_DUREE))
			else e.x = math.max(e.v, e.x - dt / PIED_DUREE) end
			r["pied_"..c], r["frein_"..c] = e.x, e.x * lire(q[2])                -- la montée et la descente du pied sont dans l'animation
			moyen = moyen + e.x / 2
		end
		r.palonnier = moyen * lire("PALONNIER")
		M.pret_casque[p] = occupe and g.l == 0 and not g.nom and mains[p][CASQUE_MAIN[p]].x == 0
		sortie[p] = r
	end
	return sortie
end
return M
