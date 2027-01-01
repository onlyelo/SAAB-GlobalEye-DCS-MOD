-- Système OPERATEURS : les 5 postes de la cabine (touches exclusives, pages d'écran, chrono, lampes, essai voyants, audio, pistes, tourelle).
-- Lit les capteurs et leur envoie ses ordres selon docs/CONTRAT_CAPTEURS.md.
-- Paramètres, pour chaque poste i :
--   PAGE_OPi (1 à 5, 0 = éteint), CHRONO_OPi (secondes), APPEL_OPi, LUM_OPi_<molette> (0 à 1).
--   OPSi_* : choix de l'opérateur, partagés entre joueurs (PORTEE en NM, SEL n° de piste, EMET n° d'émetteur, MENU, ACTION, RADIO, EMIS, MSG).
--   OPSi_CUR (1 : curseur montré), OPSi_CX, OPSi_CY : curseur de la carte, en pixels depuis le centre (x à droite, y vers le bas).
--   EOPi_* : tout ce que dessine l'écran, en pixels ; calculé à chaque place, jamais partagé.
--   OPSi_SOL (1 : page SURFACE sur l'écran du radar du sol, OPSi_CX et CY comptent alors depuis le centre de cet écran).
--   Écran du radar : SOL_PATCH = 0, éventail RBM, GMT ou HRM (ORD_SOL_MODE) ; 1, image carrée d'une zone.
--   OPSi_FOND (carte derrière : 0, 1, 2), OPSi_SURF (page SURF : 1 MIX, 2 SEA, 3 GROUND). Écran du radar du sol : ORD_SOL_AXE, ORD_SOL_ORI, ORD_SOL_FRZ, communs aux postes.
--   MRQk (1 : point marqué), MRQk_X, MRQk_Z : sa place dans la grille du jeu (x nord, z est, mètres).
--   ALERTE_OP : poste qui a lancé l'alerte générale (0 = aucun).
SYSTEME = "OPERATEURS"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_operateur.lua")
dofile(LockOn_Options.script_path.."camera_boule.lua")
dofile(LockOn_Options.script_path.."reglages_capteurs.lua") -- TOURELLE : champs et cran de zoom de la caméra
CARTE_SITES = dofile(LockOn_Options.script_path.."Systems/carte_sites.lua")
local dessiner_sol = dofile(LockOn_Options.script_path.."Systems/radar_sol.lua")
local moi = GetSelf()
local chrono, marche, appel, essai = {0, 0, 0, 0, 0}, {}, {}, {}
local page, liste, groupes = {1, 2, 3, 4, 5}, {}, {}
local MOLETTES = {"AUD_ECLAIR", "LUM_ECRAN", "RAD_LUM", "INT_LUM", "HAUT_LUM"}
local H = setmetatable({}, {__index = function(t, nom) local p = get_param_handle(nom) rawset(t, nom, p) return p end})
local function h(nom) return H[nom] end
local function lire_param(nom) return tonumber(H[nom]:get()) or 0 end
-- N'écrit que ce qui change : les cinq écrans coûtent alors peu.
local mis = {}
-- Un texte tout en chiffres deviendrait un nombre dans le jeu, et %s le ferait planter : un tiret le garde en texte. Filet de sécurité : poser plutôt un nombre, avec le format %.0f.
local function mettre(nom, v) if mis[nom] ~= v then mis[nom] = v H[nom]:set(type(v) == "string" and tonumber(v) and v.." -" or v) end end
-- Un texte vide ou fait de chiffres deviendrait un nombre et ferait planter le jeu (%s).
local function texte(v, n)
	local s = type(v) == "string" and v:gsub("[;|%c]", " "):sub(1, n or 11) or "UNK"
	if not s:find("%S") then s = "UNK" elseif tonumber(s) then s = "T-"..s end
	return s
end
local function borner(v, a, b) return math.max(a, math.min(b, v)) end
local function tourner(v, n, maxi) return (v - 1 + n) % maxi + 1 end
local function cap360(a) a = math.floor(a % 360 + 0.5) return a == 0 and 360 or a end
local ID_NOM = {"UNKNOWN", "FRIEND", "HOSTILE", "NEUTRAL"}
-- noms du jeu sans leur suffixe : « FA-18C_hornet » devient « FA-18C », « Kub 1S91 #2 » devient « Kub 1S91 »
local function court(n) n = texte(n):gsub("(%w)_.*$", "%1"):gsub("%s*[#*].*$", "") return texte(n) end

-- ---------------------------------------------------------------- pistes et émetteurs reçus des capteurs
local pistes, emetteurs, cap_vrai, ecart = {}, {}, 0, 0
local CHAMPS = {"NUM", "IDENT", "CAT", "X", "Y", "ALT", "VIT", "RTE", "AGE", "SRC", "IFF", "M12", "M3"}
-- Les capteurs ne parlent que cinq fois par seconde : entre deux, on tient compte du chemin fait par l'avion (mètres, est et nord vrais) et de son cap.
local capteurs = get_base_data and get_base_data()
local fait_e, fait_n = 0, 0
local function ici() if capteurs then local x, _, z = capteurs.getSelfCoordinates() return x, z end return lire_param("PST_MX"), lire_param("PST_MZ") end
local function vers_vrai(dx, dz) local a = math.rad(lire_param("PST_CONV")) return dz * math.cos(a) + dx * math.sin(a), dx * math.cos(a) - dz * math.sin(a) end -- écart dans la grille du jeu : est et nord vrais
local function deriver()
	local x, z = ici()
	local mx, mz = lire_param("PST_MX"), lire_param("PST_MZ")
	if mx == 0 and mz == 0 then fait_e, fait_n = 0, 0 else fait_e, fait_n = vers_vrai(x - mx, z - mz) end
	if capteurs and lire_param("PST_CAP") ~= 0 then
		cap_vrai = (360 - math.deg(capteurs.getHeading()) + lire_param("PST_CONV")) % 360
		ecart = (math.deg(lire_param("NAV_CAP")) - cap_vrai + 180) % 360 - 180
	end
	for _, p in ipairs(pistes) do
		p.X, p.Y = p.X0 - fait_e, p.Y0 - fait_n
		p.dist = math.sqrt(p.X * p.X + p.Y * p.Y) / 1852
		p.rel = (math.deg(math.atan2(p.X, p.Y)) - cap_vrai + 180) % 360 - 180
	end
end
local function sol_e() return lire_param("SOL_DE") - fait_e end -- centre de l'image carrée, vu de l'avion
local function sol_n() return lire_param("SOL_DN") - fait_n end
local function recevoir()
	ecart = lire_param("NAV_ECART_MAG")
	cap_vrai = math.deg(lire_param("NAV_CAP")) - ecart
	-- cap publié avec les pistes, plus juste : même instant et nord vrai (sinon, nord de la grille du jeu)
	local c = lire_param("PST_CAP")
	if c ~= 0 then ecart = (math.deg(lire_param("NAV_CAP")) - c + 180) % 360 - 180 cap_vrai = c end
	pistes, emetteurs = {}, {}
	for k = 1, 32 do
		local id = lire_param("PST"..k.."_ID")
		if id >= 1 then
			local p = {id = borner(math.floor(id), 1, 4), nom = court(H["PST"..k.."_NOM"]:get())}
			for _, c in ipairs(CHAMPS) do p[c] = lire_param("PST"..k.."_"..c) end
			if p.IDENT == 1 then p.nom = p.nom:sub(1, 10):gsub("%s+%w?$", "").."?" end -- supposé d'après son radar, pas encore vu
			p.X0, p.Y0 = p.X, p.Y
			pistes[#pistes + 1] = p
		end
	end
	if CLIC then CLIC.nommer(pistes) end
	deriver()
	table.sort(pistes, function(a, b) if a.dist ~= b.dist then return a.dist < b.dist end return a.NUM < b.NUM end)
	for k = 1, 12 do
		local e = lire_param("ESM"..k.."_ETAT")
		if e >= 1 then emetteurs[#emetteurs + 1] = {k = k, etat = borner(math.floor(e), 1, 3), rel = lire_param("ESM"..k.."_REL"), nom = court(H["ESM"..k.."_NOM"]:get()), force = borner(lire_param("ESM"..k.."_FORCE"), 0, 1), dist = lire_param("ESM"..k.."_DIST"), ami = lire_param("ESM"..k.."_AMI") > 0.5} end
	end
	CARTE_SITES.recevoir(lire_param, function(n) return court(H[n]:get()) end, vers_vrai, ici())
end
-- pistes montrées par une page : 1 air, 2 mer et sol, 4 toutes, 5 celles reçues par la Liaison 16
local function montree(p, pg)
	if pg == 1 then return p.CAT == 1 elseif pg == 2 then return p.CAT >= 2 elseif pg == 5 then return math.floor(p.SRC / 8) % 2 == 1 end
	return true
end
-- page SURF, choix du poste : 1 MIX (tout), 2 SEA (navires), 3 GROUND (véhicules)
local SURF = {"MIX", "SEA", "GROUND"}
local function de_surface(p, pg, i) local s = pg == 2 and i and i < 6 and lire_param("OPS"..i.."_SURF") or 1 return s < 2 or p.CAT == s end
-- page 1 : SURV aux postes arrière, toutes les pistes sauf les sortes cachées par le poste ; pilotes (i absent ou 6) : les pistes aériennes
local function de_page(pg, i)
	local l = {}
	for _, p in ipairs(pistes) do
		local oui if pg == 1 and i and i < 6 then oui = not SURV.cachee(i, p) else oui = montree(p, pg) and de_surface(p, pg, i) end
		if oui then l[#l + 1] = p end
	end
	return l
end
local function trouver(num) for _, p in ipairs(pistes) do if p.NUM == num then return p end end end

-- ---------------------------------------------------------------- choix des opérateurs (place 1 seulement)
local msg_t, pan, zoomer, axes = {}, {}, {}, {} -- axes : manette d'un poste, azimut, site, zoom
local placer -- place d'une piste à l'écran, plus bas
local sol_t = {} -- image radar demandée : temps restant et numéro de la réponse attendue
local neuve, curseur_t, verrou_t = {}, {}, {} -- piste choisie depuis le dernier suivi ; temps restant du curseur ; réponse attendue de la tourelle
local function dire(i, t) h("OPS"..i.."_MSG"):set(t) msg_t[i] = 6 end
local function monter(nom, n) h(nom):set(lire_param(nom) + (n or 1)) end
local function piste_choisie(i)
	local s = page[i] == 3 and CARTE_SITES.de(lire_param("OPS"..i.."_EMET")) -- page ESM : le site de l'émetteur choisi, une fois situé
	if s and s.piste > 0 then h("OPS"..i.."_SEL"):set(s.piste) elseif s then dire(i, "NO FIX YET - BEARING ONLY") return end
	local p = trouver(lire_param("OPS"..i.."_SEL"))
	if not p then dire(i, "SELECT A TRACK FIRST") end
	return p
end
local taille_sol_i, ouvrir_radar, a_la_main, mener_camera
local suivi_t = 0
local function portee(i, n)
	if page[i] == 2 and lire_param("OPS"..i.."_SOL") > 0.5 then
		if lire_param("SOL_PATCH") > 0.5 then return taille_sol_i(i, -n) end
		local r = borner(lire_param("ORD_SOL_P") + n, 1, #RADAR_IMAGE.portees)
		h("ORD_SOL_FRZ"):set(0) h("ORD_SOL_P"):set(r) return dire(i, "RADAR RANGE "..RADAR_IMAGE.portees[r].." NM")
	end
	local k = 1
	for q, v in ipairs(OP.portees) do if v == lire_param("OPS"..i.."_PORTEE") then k = q end end
	h("OPS"..i.."_PORTEE"):set(OP.portees[borner(k + n, 1, #OP.portees)])
end
local function piste_suivante(i, n)
	recevoir()
	local esm = page[i] == 3
	local l, cle, champ = esm and emetteurs or de_page(page[i], i), esm and "k" or "NUM", esm and "OPS"..i.."_EMET" or "OPS"..i.."_SEL"
	if #l == 0 then h(champ):set(0) return dire(i, esm and "NO EMITTER" or "NO TRACK") end
	local rang
	for q, p in ipairs(l) do if p[cle] == lire_param(champ) then rang = q end end
	h(champ):set(l[rang and tourner(rang, n, #l) or 1][cle])
	if not esm then neuve[i] = true end
end
local function classer(id) return function(i)
	local p = piste_choisie(i)
	if not p then return end
	h("ORD_ID_PISTE"):set(p.NUM) h("ORD_ID"):set(id) monter("ORD_ID_N")
	dire(i, "TRK "..p.NUM.." SET "..ID_NOM[id])
end end
local function interroger(i)
	local p = piste_choisie(i)
	if not p then return end
	h("ORD_IFF_PISTE"):set(p.NUM) monter("ORD_IFF")
	dire(i, lire_param("CDE_RADAR_MISSION") < 0.5 and "MAIN RADAR OFF - NO IFF" or "IFF SENT TO TRK "..p.NUM)
end
-- Une caméra pour cinq postes. ORD_CAM : le poste qui l'a (0 : personne) ; OPSi_ATT : rang dans l'attente (0 : ne la demande pas) ; OPSi_VUE : son image à côté du radar, permise à tous.
-- Touche CAM : libre, je la prends ; à moi, je la rends (au premier qui attend) ; prise, je la demande (voyant orange), puis deux appuis rapprochés la prennent de force.
-- Un ordre à la caméra la prend aussi si elle est libre, et ne fait rien si elle est à un autre.
local revenir = {} -- postes quittés avec la caméra
local armee = {} -- temps restant pour le deuxième appui
local suivie = {} -- dernière désignation du radar envoyée à la caméra
local function repere_curseur(i) return lire_param("OPS"..i.."_CX").."/"..lire_param("OPS"..i.."_CY") end
local function point_garde(i) suivie[i] = {c = lire_param("OPS"..i.."_CUR") > 0.5 and repere_curseur(i) or nil, s = lire_param("OPS"..i.."_SEL")} end -- rien de neuf à envoyer : la caméra garde son point
local function quitter(i)
	pan[i] = nil
	if lire_param("ORD_TUR_SUIVI") == i then h("ORD_TUR_SUIVI"):set(0) end
	h("ORD_TUR_MAIN"):set(0) h("ORD_CAM"):set(0)
	h("ORD_LAS_TIR"):set(0) h("ORD_LAS_ARME"):set(0) -- la caméra change de main : laser coupé et en sécurité
end
local function donner(i)
	if lire_param("ORD_CAM") > 0 then quitter(lire_param("ORD_CAM")) end
	h("ORD_CAM"):set(i) h("OPS"..i.."_ATT"):set(0) armee[i] = nil
	point_garde(i)
	if lire_param("OPS"..i.."_VUE") > 0.5 then h("ORD_TUR_SUIVI"):set(i) end
	dire(i, "CAMERA IS YOURS")
end
local function rendre(i)
	quitter(i)
	local k, rang = nil, 1e9
	for q = 1, 5 do local r = lire_param("OPS"..q.."_ATT") if r > 0 and r < rang then k, rang = q, r end end
	if k then donner(k) end
	dire(i, k and "CAMERA GIVEN TO STATION "..k or "CAMERA RELEASED")
end
local function demander(i)
	local n = lire_param("ORD_CAM")
	revenir = {}
	if n == i then return rendre(i) end
	if n == 0 then return donner(i) end
	if lire_param("OPS"..i.."_ATT") == 0 then
		local r = 0 for q = 1, 5 do r = math.max(r, lire_param("OPS"..q.."_ATT")) end
		h("OPS"..i.."_ATT"):set(r + 1) armee[i] = nil
		dire(n, "STATION "..i.." WANTS THE CAMERA") return dire(i, "STATION "..n.." ASKED")
	end
	if not armee[i] then armee[i] = 3 return dire(i, "PRESS AGAIN TO FORCE") end
	donner(i) dire(n, "CAMERA TAKEN BY STATION "..i)
end
-- place quittée : la caméra passe au premier qui attend, sinon elle est libre et garde son point ; revenu, bouger le curseur suffit pour la reprendre
local function partir(i)
	h("OPS"..i.."_ATT"):set(0)
	if lire_param("ORD_CAM") ~= i then return end
	rendre(i) revenir[i] = true
end
local function permis(i)
	local n = lire_param("ORD_CAM")
	if n == i then return true end
	if n == 0 then donner(i) return true end
	dire(i, "STATION "..n.." HAS THE CAMERA")
end
local function reserve(f) return function(i, tenu) if permis(i) then return f(i, tenu) end end end
local function asservir(i)
	if not permis(i) then return end
	local p = piste_choisie(i)
	neuve[i] = nil
	if p then h("ORD_TUR_PISTE"):set(p.NUM) dire(i, "TURRET SLAVED TO TRK "..p.NUM) end
end
local function lacher(i) if not permis(i) then return end h("ORD_TUR_PISTE"):set(0) dire(i, "TURRET MANUAL") end
local function sur_carte(i) return page[i] ~= 4 end
local function image_sol(i, pg) return (pg or page[i]) == 2 and lire_param("OPS"..i.."_SOL") > 0.5 end
local function eventail(i, pg) return image_sol(i, pg) and lire_param("SOL_PATCH") < 0.5 end
local function axe_eventail() return RADAR_IMAGE.axes[borner(lire_param("ORD_SOL_AXE"), 1, #RADAR_IMAGE.axes)] end
local function portee_eventail() return RADAR_IMAGE.portees[borner(lire_param("ORD_SOL_P"), 1, #RADAR_IMAGE.portees)] * 1852 end
-- place (mètres, depuis l'avion) et cap vrai qu'avait l'avion quand l'éventail montré a été fait (Systems/radar_sol.lua) : le curseur et les pistes collent à l'image
local function geler() return lire_param("ORD_SOL_FRZ") > 0.5 end
local function pose()
	if lire_param("EOP_SOLPOSE") < 0.5 then return 0, 0, cap_vrai end
	local x, z = ici()
	local e, n = vers_vrai(lire_param("EOP_SOLPX") - x, lire_param("EOP_SOLPZ") - z)
	return e, n, lire_param("EOP_SOLPCAP") + lire_param("PST_CONV")
end
local function tour_fan() return RADAR_IMAGE.tour_eventail(lire_param("ORD_SOL_AXE"), lire_param("ORD_SOL_ORI")) end
local function haut_image() return lire_param("SOL_AXE") - RADAR_IMAGE.tour_image(lire_param("SOL_COTE"), lire_param("ORD_SOL_ORI")) end -- direction du haut de l'image, nord vrai
-- carte des pistes d'un poste : place de l'avion (pixels depuis le centre), longueur de la portée, où pointe son nez (degrés depuis le haut) ; carte des postes arrière : aussi ses bords (Systems/carte_surv.lua)
local function vue_poste(i, pg)
	if SURV.active(i, pg) then return SURV.vue(i) end
	return 0, 0, OP.r, 0
end
-- éventail : distance (mètres) et gisement depuis le nez, en pixels ; rien si c'est hors de l'éventail, sauf si tout est demandé
local function sur_eventail(d, rel, tout)
	local a, r = (rel - axe_eventail() + 180) % 360 - 180, d / portee_eventail() * RADAR_IMAGE.rayon
	local x, y = r * math.sin(math.rad(a)), RADAR_IMAGE.pied - r * math.cos(math.rad(a))
	if not tout and (math.abs(a) > RADAR_IMAGE.demi[1] or r > RADAR_IMAGE.rayon) then return end
	x, y = RADAR_IMAGE.sur_ecran(x, y, tour_fan())
	if tout or math.abs(x) < OP.sol_l and math.abs(y) < OP.sol then return x, y end
end
local function point_eventail(e, n, tout) local fe, fn, c = pose() e, n = e - fe, n - fn return sur_eventail(math.sqrt(e * e + n * n), math.deg(math.atan2(e, n)) - c, tout) end
-- point de l'écran (pixels depuis le centre) en mètres vers l'est et le nord vrais depuis l'avion, et l'inverse pour l'image du sol
local function vers_monde(i, x, y)
	if eventail(i) then
		local fe, fn, c = pose()
		x, y = RADAR_IMAGE.depuis_ecran(x, y, tour_fan())
		local dy = RADAR_IMAGE.pied - y
		local d, a = math.sqrt(x * x + dy * dy) / RADAR_IMAGE.rayon * portee_eventail(), math.atan2(x, dy) + math.rad(axe_eventail() + c)
		return fe + d * math.sin(a), fn + d * math.cos(a)
	elseif image_sol(i) then
		local k, a = lire_param("SOL_L") / (2 * OP.sol), math.rad(haut_image())
		return sol_e() + (x * math.cos(a) - y * math.sin(a)) * k, sol_n() + (-x * math.sin(a) - y * math.cos(a)) * k
	end
	local ax, ay, r, nez = vue_poste(i)
	x, y = x - ax, y - ay
	local d, a = math.sqrt(x * x + y * y) / r * math.max(1, lire_param("OPS"..i.."_PORTEE")) * 1852, math.atan2(x, -y) + math.rad(cap_vrai - nez)
	return d * math.sin(a), d * math.cos(a)
end
local function vers_image(e, n)
	local k, a = 2 * OP.sol / math.max(1, lire_param("SOL_L")), math.rad(haut_image())
	e, n = e - sol_e(), n - sol_n()
	return (e * math.cos(a) - n * math.sin(a)) * k, -(e * math.sin(a) + n * math.cos(a)) * k
end
local function curseur(i) return sur_carte(i) and lire_param("OPS"..i.."_CUR") > 0.5 end
local function sous_curseur(i) -- piste touchée par le curseur
	local x, y, por = lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"), math.max(1, lire_param("OPS"..i.."_PORTEE"))
	local choix, mieux = nil, OP.touche
	for _, p in ipairs(de_page(page[i], i)) do
		local a, b = placer(p, page[i], por, nil, i)
		local d = a and math.sqrt((a - x) ^ 2 + (b - y) ^ 2)
		if d and d < mieux then choix, mieux = p, d end
	end
	return choix
end
-- points marqués : place vue de l'avion (mètres, est et nord vrais), et l'inverse
local function grille() local x, z = ici() return x, z, math.cos(math.rad(lire_param("PST_CONV"))), math.sin(math.rad(lire_param("PST_CONV"))) end
local function marque(k)
	if lire_param("MRQ"..k) < 0.5 then return end
	local x, z, c, s = grille()
	local dn, de = lire_param("MRQ"..k.."_X") - x, lire_param("MRQ"..k.."_Z") - z
	return de * c + dn * s, dn * c - de * s
end
local function en_piste(e, n) return {X = e, Y = n, CAT = 3, dist = math.sqrt(e * e + n * n) / 1852, rel = (math.deg(math.atan2(e, n)) - cap_vrai + 180) % 360 - 180} end
local function sous_marque(i) -- point marqué touché par le curseur
	local mieux, choix = 16, nil
	for k = 1, OP.marques do
		local e, n = marque(k)
		local x, y if e then x, y = placer(en_piste(e, n), page[i], math.max(1, lire_param("OPS"..i.."_PORTEE")), nil, i) end
		local d = x and math.sqrt((x - lire_param("OPS"..i.."_CX")) ^ 2 + (y - lire_param("OPS"..i.."_CY")) ^ 2)
		if d and d < mieux then mieux, choix = d, k end
	end
	return choix
end
local function point_curseur(i) -- le point marqué touché, sinon le point exact du curseur
	local k = sous_marque(i)
	if k then local e, n = marque(k) return e, n, k end
	return vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"))
end
local function degres(v, pos, neg, n) local m = math.floor(math.abs(v) * 6000 + 0.5) return string.format("%s%0"..n.."d %05.2f", v < 0 and neg or pos, math.floor(m / 6000), m % 6000 / 100) end
-- B : marque le point du curseur, sinon la piste choisie ; page tourelle : le point du sol sous la croix. Curseur sur une marque : elle s'efface.
local function point_voulu(i) -- grille du jeu, et la marque touchée ; rien : la raison est dite
	recevoir()
	local gx, gz, k
	if page[i] == 4 then
		if lire_param("TUR_VU") < 0.5 then return dire(i, "NO GROUND POINT") end
		gx, gz = lire_param("TUR_GX"), lire_param("TUR_GZ")
	else
		local e, n
		if curseur(i) then e, n, k = point_curseur(i)
		else local p = trouver(lire_param("OPS"..i.."_SEL")) if p then e, n = p.X, p.Y end end
		if not e then return dire(i, "PUT CURSOR ON POINT") end
		local x, z, c, s = grille()
		gx, gz = x + n * c + e * s, z + e * c - n * s
	end
	return gx, gz, k
end
local function lat_lon(gx, gz) local g = lo_to_geo_coords and lo_to_geo_coords(gx, gz) return g and "  "..degres(g.lat, "N", "S", 2).."  "..degres(g.lon, "E", "W", 3) or " SET" end
-- bullseye posé par un poste, pour tout l'équipage (BULL_ON, BULL_X, BULL_Z, partagés) : il remplace celui de la mission jusqu'à MISSION BULLSEYE
BULLSEYE = {
	poser = function(i)
		local gx, gz = point_voulu(i)
		if not gx then return end
		h("BULL_X"):set(math.floor(gx + 0.5)) h("BULL_Z"):set(math.floor(gz + 0.5)) h("BULL_ON"):set(1) dire(i, "BULLSEYE"..lat_lon(gx, gz))
	end,
	mission = function(i) h("BULL_ON"):set(0) dire(i, lire_param("EOP_BULL_ON") > 0.5 and "MISSION BULLSEYE" or "NO MISSION BULLSEYE") end,
}
local function marquer(i)
	local gx, gz, touchee = point_voulu(i)
	if not gx then return end
	if touchee then h("MRQ"..touchee):set(0) return dire(i, "MARK "..touchee.." DELETED") end
	for k = 1, OP.marques do if lire_param("MRQ"..k) < 0.5 then
		h("MRQ"..k.."_X"):set(math.floor(gx + 0.5)) h("MRQ"..k.."_Z"):set(math.floor(gz + 0.5)) h("MRQ"..k):set(1)
		return dire(i, "MARK "..k..lat_lon(gx, gz))
	end end
	dire(i, OP.marques.." MARKS MAX - DELETE ONE")
end
local function effacer_marques(i) for k = 1, OP.marques do h("MRQ"..k):set(0) end dire(i, "MARKS CLEARED") end
local function vers_curseur(i) -- rien sous le curseur : la caméra va sur ce point du sol
	local e, n, k = point_curseur(i)
	h("ORD_TUR_PX"):set(e) h("ORD_TUR_PY"):set(n)
	h("ORD_TUR_PISTE"):set(0) monter("ORD_TUR_POINT") dire(i, k and "TURRET TO MARK "..k or "TURRET TO CURSOR")
end
-- F. Carte : la piste sous le curseur, sinon le point, sinon la piste choisie. Page tourelle : la piste que l'on vient de choisir, sinon lâcher, sinon ce qui est sous la croix.
local function asservir_ou_lacher(i)
	if not permis(i) then return end
	recevoir()
	local suivi = trouver(lire_param("ORD_TUR_PISTE"))
	if curseur(i) and not a_la_main(i) then
		local p = sous_curseur(i)
		if not p then return vers_curseur(i) end
		h("OPS"..i.."_SEL"):set(p.NUM)
	end
	local p = trouver(lire_param("OPS"..i.."_SEL"))
	if (page[i] == 4 or a_la_main(i)) and not (p and neuve[i]) then
		if suivi then return lacher(i) end
		monter("ORD_TUR_VERROU") verrou_t[i] = 0.6
	elseif p and suivi and p.NUM == suivi.NUM then neuve[i] = nil lacher(i)
	else asservir(i) end
end
-- P, écran du radar : la caméra va voir ce que l'on y désigne (point du curseur ou piste), et son image paraît à côté. ORD_TUR_SUIVI : le poste qui la mène ; ORD_TUR_LARGE : largeur de sol voulue (mètres), 0 = zoom à la main.
-- Espace : prendre la caméra en main. ORD_TUR_MAIN = 1 : les touches du curseur la bougent, et c'est le curseur du radar qui va où elle regarde ; Espace encore : le curseur reste là et reprend la main.
function a_la_main(i) return lire_param("ORD_TUR_SUIVI") == i and lire_param("ORD_TUR_MAIN") > 0.5 and sur_carte(i) end
local function camera_radar(i)
	if page[i] == 4 then return dire(i, "CAMERA IS FULL SIZE") end
	if lire_param("OPS"..i.."_VUE") > 0.5 then
		h("OPS"..i.."_VUE"):set(0)
		if lire_param("ORD_TUR_SUIVI") == i then h("ORD_TUR_SUIVI"):set(0) h("ORD_TUR_MAIN"):set(0) end
		return dire(i, "CAMERA PICTURE OFF")
	end
	h("OPS"..i.."_VUE"):set(1)
	if not permis(i) then return dire(i, "VIEW ONLY - STATION "..lire_param("ORD_CAM").." HAS IT") end
	suivie[i] = nil
	h("ORD_TUR_MAIN"):set(0) h("ORD_TUR_SUIVI"):set(i) if lire_param("ORD_TUR_LARGE") == 0 then h("ORD_TUR_LARGE"):set(OP.champs_camera[2]) end
	dire(i, lire_param("CDE_OPTRONIQUE_MISSION") > 0.5 and (image_sol(i) and "CAMERA FOLLOWS RADAR" or "CAMERA FOLLOWS CURSOR") or "EO TURRET IS OFF")
end
local function prendre_camera(i)
	if page[i] == 4 then return dire(i, "CAMERA IS ALREADY BY HAND") end
	pan[i] = nil
	if a_la_main(i) then
		h("ORD_TUR_MAIN"):set(0) point_garde(i)
		return dire(i, image_sol(i) and "RADAR CURSOR" or "MAP CURSOR")
	end
	if lire_param("CDE_OPTRONIQUE_MISSION") < 0.5 then return dire(i, "EO TURRET IS OFF") end
	if not permis(i) then return end
	if lire_param("OPS"..i.."_VUE") < 0.5 then camera_radar(i) mener_camera(i) end
	h("ORD_TUR_SUIVI"):set(i)
	h("ORD_TUR_LARGE"):set(0) h("ORD_TUR_MAIN"):set(1)
	local m = lire_param("OPS"..i.."_MENU") if m == 1 or m >= 4 then moi:performClickableAction(device_commands["OP"..i.."_RAD_DATA"], 1, true) end -- le menu cacherait l'image
	dire(i, "CAMERA BY HAND")
end
local function curseur_camera(i) -- le curseur du radar là où regarde la caméra ; la piste qu'elle suit devient la piste choisie
	local n = lire_param("TUR_PISTE")
	if n > 0 and n == lire_param("ORD_TUR_PISTE") and not neuve[i] and trouver(n) then h("OPS"..i.."_SEL"):set(n) end
	local x, y
	if lire_param("TUR_VU") > 0.5 then
		local x0, z0 = ici()
		local e, v = vers_vrai(lire_param("TUR_GX") - x0, lire_param("TUR_GZ") - z0)
		x, y = placer(en_piste(e, v), page[i], 1, nil, i)
	end
	h("OPS"..i.."_CUR"):set(x and 1 or 0)
	if x then h("OPS"..i.."_CX"):set(x) h("OPS"..i.."_CY"):set(y) curseur_t[i] = 20 end
end
local function champ_camera(i)
	if lire_param("OPS"..i.."_VUE") < 0.5 or not sur_carte(i) then return dire(i, "CAMERA PICTURE FIRST") end
	if not permis(i) then return end
	local k = 0 for q, l in ipairs(OP.champs_camera) do if l == lire_param("ORD_TUR_LARGE") then k = q end end
	k = tourner(math.max(k, 1), k > 0 and 1 or 0, #OP.champs_camera)
	h("ORD_TUR_LARGE"):set(OP.champs_camera[k]) dire(i, "CAMERA WIDTH "..OP.champs_camera[k].." M")
end
function mener_camera(i) -- cinq fois par seconde ; n'envoie que ce qui a changé : le point reste tenu au sol quand la carte défile
	if lire_param("ORD_TUR_SUIVI") ~= i or not sur_carte(i) then return end
	if a_la_main(i) then -- T en main : elle y va, puis reste en main
		local s = lire_param("OPS"..i.."_SEL")
		if neuve[i] and trouver(s) then neuve[i] = nil h("ORD_TUR_PISTE"):set(s) end
		return
	end
	local s = lire_param("OPS"..i.."_SEL")
	local c = curseur(i) and lire_param("OPS"..i.."_CX").."/"..lire_param("OPS"..i.."_CY") or nil
	local v = suivie[i] or {}
	if c and c ~= v.c then
		local p = sous_curseur(i)
		if p then h("ORD_TUR_PISTE"):set(p.NUM)
		else local e, n = point_curseur(i) h("ORD_TUR_PX"):set(e) h("ORD_TUR_PY"):set(n) h("ORD_TUR_PISTE"):set(0) monter("ORD_TUR_POINT") end
	elseif s ~= v.s and trouver(s) then h("ORD_TUR_PISTE"):set(s) end
	suivie[i] = {c = c or v.c, s = s}
end
-- zoom : continu tant que la touche est tenue, doux au début ; un cran pour la molette ; boutons de l'écran et menu (tenu = "palier") : champ suivant de CAMERA_BOULE.champs, envoyé en crans, fractions comprises
local function zoom(n) return reserve(function(i, tenu)
	h("ORD_TUR_LARGE"):set(0)
	if tenu == "palier" then
		local champ, but = math.max(TOURELLE.champ_min, lire_param("TUR_CHAMP")), nil
		for _, c in ipairs(CAMERA_BOULE.champs) do if n > 0 and c < champ * 0.97 then but = math.max(but or 0, c) elseif n < 0 and c > champ * 1.03 then but = math.min(but or c, c) end end
		if but then monter("ORD_TUR_ZOOM", math.log(champ / but) / math.log(TOURELLE.cran)) end
		return dire(i, but and "FIELD OF VIEW "..but or n > 0 and "MAXIMUM ZOOM" or "WIDEST FIELD")
	end
	if tenu then zoomer[i] = {sens = n, depuis = 0} else monter("ORD_TUR_ZOOM", n) dire(i, n > 0 and "ZOOM IN" or "ZOOM OUT") end
end) end
local function pointer(az, site) return reserve(function(i, tenu) h("ORD_TUR_PISTE"):set(0) local q = tenu and pan[i] pan[i] = {az = az, site = site, t = tenu and 30 or 0.2, depuis = q and not q.curseur and q.depuis or 0, lent = tenu == "lent", fixe = not tenu and 0.5 or nil} end) end -- tenu : jusqu'au relâché de la touche
local function diriger(az, site) -- touches de direction : le curseur sur une carte, sinon la caméra
	local camera = pointer(az, site)
	return function(i, tenu)
		if not sur_carte(i) or a_la_main(i) then return camera(i, tenu) end
		if lire_param("OPS"..i.."_CUR") < 0.5 then -- il paraît sur la piste choisie, sinon là où il était
			recevoir()
			local p = trouver(lire_param("OPS"..i.."_SEL"))
			local x, y
			if p and montree(p, page[i]) then x, y = placer(p, page[i], math.max(1, lire_param("OPS"..i.."_PORTEE")), nil, i) end
			if x then h("OPS"..i.."_CX"):set(x) h("OPS"..i.."_CY"):set(y) end
			h("OPS"..i.."_CUR"):set(1)
		end
		pan[i] = {curseur = true, az = az, site = site, t = tenu and 30 or 0.4, depuis = pan[i] and pan[i].depuis or 0}
	end
end
-- radar du sol. R : carte des pistes ou écran du radar, comme on l'avait laissé. C : mode RBM, GMT, HRM. X : côté regardé. V : image fine autour du curseur, sinon de la piste choisie ; V sur l'image prend le cadre montré. A et E : portée, ou zoom direct sur l'image. U et Y : taille du prochain cadre. C ramène l'éventail.
local function taille_possible(rang, d) -- la taille permise à cette distance (mètres) la plus proche de celle voulue
	for n = 0, #RADAR_IMAGE.bornes do for _, q in ipairs({rang + n, rang - n}) do
		local b = RADAR_IMAGE.bornes[q]
		if b and d >= b[1] * 1852 and d <= b[2] * 1852 then return q end
	end end
	return rang
end
-- change de vue en gardant le curseur sur le même point du sol, s'il est encore à l'écran
local function changer_vue(i, faire)
	recevoir()
	local e, n
	if curseur(i) then e, n = vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY")) end
	faire()
	if not e then return end
	local x, y = placer(en_piste(e, n), page[i], math.max(1, lire_param("OPS"..i.."_PORTEE")), nil, i)
	if x then h("OPS"..i.."_CX"):set(x) h("OPS"..i.."_CY"):set(y) else h("OPS"..i.."_CUR"):set(0) end
end
local NOMS_MODES = {"REAL BEAM MAP", "GROUND MOVING TARGETS", "HIGH RESOLUTION MAP"}
local function annoncer_mode(i) dire(i, lire_param("SOL_MARCHE") > 0.5 and (lire_param("SOL_PATCH") > 0.5 and "HRM IMAGE" or NOMS_MODES[lire_param("ORD_SOL_MODE")]) or "SURF RADAR OFF") end
local function demander_sol(i, e, n)
	h("ORD_SOL_PX"):set(e) h("ORD_SOL_PY"):set(n) monter("ORD_SOL")
	sol_t[i] = {t = 1.2, rep = lire_param("SOL_REP")} dire(i, "RADAR MAPPING")
end
-- taille du prochain cadre (ORD_SOL_L) : sur l'image, celle d'après ; ailleurs, celle de l'image
local function prochaine_taille(i) if lire_param("SOL_L") > 0 then h("ORD_SOL_L"):set(borner(RADAR_IMAGE.rang(lire_param("SOL_L")) + (image_sol(i) and lire_param("SOL_PATCH") > 0.5 and 1 or 0), 1, #RADAR_IMAGE.largeurs)) end end
local function image_ou_carte(i)
	if page[i] ~= 2 then return end
	changer_vue(i, function() h("OPS"..i.."_SOL"):set(image_sol(i) and 0 or 1) end)
	if lire_param("SOL_PATCH") > 0.5 then prochaine_taille(i) end
	if image_sol(i) then annoncer_mode(i) end
end
ouvrir_radar = image_ou_carte
local function degeler() h("ORD_SOL_FRZ"):set(0) end -- tout nouveau réglage du radar relance l'image
local function mode_sol(i)
	if page[i] ~= 2 then return end
	degeler()
	local suivant = eventail(i)
	changer_vue(i, function() h("OPS"..i.."_SOL"):set(1) h("SOL_PATCH"):set(0) end)
	if not suivant and lire_param("SOL_N") > 0 then prochaine_taille(i) end
	if suivant then h("ORD_SOL_MODE"):set(tourner(lire_param("ORD_SOL_MODE"), 1, #RADAR_IMAGE.modes)) end
	annoncer_mode(i)
end
local function image_zone(i)
	if not sur_carte(i) then return end
	recevoir()
	if image_sol(i) and not eventail(i) then -- sur l'image : prendre le cadre montré
		if curseur(i) then return demander_sol(i, vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"))) end
		return demander_sol(i, sol_e(), sol_n())
	end
	local p, e, n = trouver(lire_param("OPS"..i.."_SEL"))
	if curseur(i) then e, n = point_curseur(i) elseif p then e, n = p.X, p.Y end
	if e then
		h("ORD_SOL_L"):set(taille_possible(lire_param("ORD_SOL_L"), math.sqrt(e * e + n * n)))
		demander_sol(i, e, n)
	elseif page[i] == 2 and lire_param("SOL_N") > 0 then h("OPS"..i.."_SOL"):set(1) h("SOL_PATCH"):set(1) prochaine_taille(i) dire(i, "LAST IMAGE")
	else dire(i, "PUT CURSOR ON AREA") end
end
-- X. Écran du radar : devant, gauche, droite. Cartes : l'avion revient au centre.
local function cote_sol(i)
	if not sur_carte(i) then return end
	if not image_sol(i) then return SURV.moi(i) end
	if not eventail(i) then return end
	degeler()
	changer_vue(i, function() h("ORD_SOL_AXE"):set(tourner(lire_param("ORD_SOL_AXE"), 1, #RADAR_IMAGE.axes)) end)
	dire(i, "LOOK "..RADAR_IMAGE.noms_axes[lire_param("ORD_SOL_AXE")])
end
-- Z. Écran du radar : nez de l'avion en haut (avion au bord), ou côté regardé en haut (avion en bas). Cartes : centrées sur le curseur, sinon sur la piste choisie.
local function orienter(i)
	if not sur_carte(i) then return end
	if not image_sol(i) then return SURV.point(i) end
	local o = 3 - lire_param("ORD_SOL_ORI")
	changer_vue(i, function() h("ORD_SOL_ORI"):set(o) end)
	dire(i, o == 1 and "NOSE UP" or "SIDE UP")
end
-- G : l'écran du radar garde ce qu'il montre, ou repart
local function geler_sol(i)
	if not image_sol(i) then return dire(i, "NO RADAR SCREEN") end
	local g = geler() and 0 or 1
	h("ORD_SOL_FRZ"):set(g) dire(i, g == 1 and "RADAR FROZEN" or "RADAR LIVE")
end
local function fond(i)
	if not sur_carte(i) then return end
	local f = (lire_param("OPS"..i.."_FOND") + 1) % 3
	h("OPS"..i.."_FOND"):set(f) dire(i, "MAP BACKGROUND "..OP.noms_fonds[f])
end
local function largeur_sol(i) -- balayage étroit, donc plus vif, autour du curseur
	if not eventail(i) then return end
	degeler() recevoir()
	local n, az = tourner(lire_param("ORD_SOL_W"), 1, #RADAR_IMAGE.demi), 0
	if curseur(i) then
		local e, v = vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"))
		az = (math.deg(math.atan2(e, v)) - cap_vrai - axe_eventail() + 180) % 360 - 180 -- dégelé : compté de l'avion
	end
	h("ORD_SOL_AZ"):set(math.floor(az + 0.5)) h("ORD_SOL_W"):set(n) dire(i, "SCAN "..RADAR_IMAGE.noms_demi[n])
end
local function taille_sol(i, n)
	recevoir()
	local base = sol_t[i] and lire_param("ORD_SOL_L") or RADAR_IMAGE.rang(lire_param("SOL_L")) -- demande en route : on part d'elle
	local voulu = borner(base + n, 1, #RADAR_IMAGE.largeurs)
	if voulu == base then return dire(i, n > 0 and "SMALLEST SIZE" or "LARGEST SIZE") end
	h("ORD_SOL_L"):set(voulu)
	if curseur(i) then demander_sol(i, vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"))) else demander_sol(i, sol_e(), sol_n()) end
end
-- U et Y : taille du prochain cadre, sans rien prendre ni toucher à la portée ; V le prend
local function taille_directe(n) return function(i)
	if page[i] ~= 2 then return end
	recevoir()
	local rang, e, v = borner(lire_param("ORD_SOL_L"), 1, #RADAR_IMAGE.largeurs), nil, nil
	if curseur(i) then e, v = vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY")) elseif image_sol(i) and not eventail(i) then e, v = sol_e(), sol_n() else local p = trouver(lire_param("OPS"..i.."_SEL")) if p then e, v = p.X, p.Y end end
	local voulu
	if e then -- on part de la taille montrée par le cadre, et on saute celles que la distance interdit
		local d = math.sqrt(e * e + v * v)
		rang = taille_possible(rang, d)
		voulu = borner(rang + n, 1, #RADAR_IMAGE.largeurs)
		if voulu == rang or taille_possible(voulu, d) ~= voulu then return dire(i, n > 0 and "SMALLEST SIZE AT THIS RANGE" or "LARGEST SIZE AT THIS RANGE") end
	else voulu = borner(rang + n, 1, #RADAR_IMAGE.largeurs) end
	h("ORD_SOL_L"):set(voulu)
	local l = RADAR_IMAGE.largeurs[voulu]
	dire(i, string.format(l < 1 and "IMAGE SIZE %.2f NM" or "IMAGE SIZE %.1f NM", l))
end end
local function mode_radar(i)
	local m = tourner(borner(lire_param("ORD_RADAR_MODE"), 1, 3), 1, 3)
	h("ORD_RADAR_MODE"):set(m)
	dire(i, "RADAR MODE "..({"AIR", "SURF", "MIXED"})[m])
end
-- J, ou un nouvel appui sur la touche SURF : tout, navires, véhicules
local function choisir_surface(i)
	if page[i] ~= 2 then return dire(i, "SURFACE PAGE ONLY") end
	local s = tourner(borner(lire_param("OPS"..i.."_SURF"), 1, 3), 1, 3)
	h("OPS"..i.."_SURF"):set(s) dire(i, "SURFACE TRACKS "..SURF[s])
end
-- image de la boule : voie, contraste (1 à 6), luminosité (-3 à 3). Les deux vont par demi-crans (molettes CAM BRT et CAM CONT de chaque pupitre) ou par crans entiers (touches, menu).
local IMAGE = {voies = {}, depuis = 0} -- une seule table : Lua refuse plus de 200 variables par fichier. voies : lumière et contraste laissés à chaque voie : on les retrouve en y revenant
function IMAGE.regler(lum, contraste) h("TUR_LUM"):set(lum) h("TUR_CONTRASTE"):set(contraste) end
local function mettre_voie(i, n)
	local avant = math.max(1, lire_param("TUR_VOIE"))
	if avant ~= n then IMAGE.voies[avant] = {lire_param("TUR_LUM"), lire_param("TUR_CONTRASTE")} IMAGE.regler(IMAGE.voies[n][1], IMAGE.voies[n][2]) end
	h("TUR_VOIE"):set(n) dire(i, "SENSOR "..CAMERA_BOULE.voies[n])
end
-- voie suivante : TV, blanc chaud, noir chaud ; TV seule si le PC de l'opérateur n'a pas l'infrarouge (ordres directs 72 et 22, Systems/touches.lua ; menu MENU : celui-ci)
local function voie_parmi(nb) return function(i)
	if page[i] == 2 then return image_ou_carte(i) end
	if not permis(i) then return end
	if nb == 1 and lire_param("TUR_VOIE") < 1.5 then return dire(i, "NO INFRARED") end
	local n = math.max(1, lire_param("TUR_VOIE")) mettre_voie(i, n >= nb and 1 or n + 1)
end end
local voie_1, voie_3 = voie_parmi(1), voie_parmi(3)
local function voie(i) return (lire_param("MB_CAM_IR") > 0.5 and voie_3 or voie_1)(i) end
taille_sol_i = taille_sol
local function incruster(i) if permis(i) then local n = 1 - lire_param("TUR_PIP") h("TUR_PIP"):set(n) dire(i, n > 0.5 and "SECOND PICTURE" or "SECOND PICTURE OFF") end end
local function echanger(i) -- blanc chaud contre noir chaud, avec les mêmes réglages
	if not permis(i) then return end
	local n = lire_param("TUR_VOIE")
	if n < 1.5 then return dire(i, "IR ONLY") end
	IMAGE.voies[5 - n] = {lire_param("TUR_LUM"), lire_param("TUR_CONTRASTE")} mettre_voie(i, 5 - n)
end
local function contraste(n) return reserve(function(i) local c = borner(lire_param("TUR_CONTRASTE") + n, 1, #CAMERA_BOULE.pentes) h("TUR_CONTRASTE"):set(c) dire(i, "CONTRAST "..c) end) end
local function luminosite(n) return reserve(function(i) local l = borner(lire_param("TUR_LUM") + n, -3, 3) h("TUR_LUM"):set(l) dire(i, "BRIGHTNESS "..(l == 0 and "AUTO" or l)) end) end
-- molettes du pupitre : une position = un réglage, en demi-crans. Une seule caméra, donc les dix molettes montrent toujours le réglage en cours (IMAGE.aligner).
IMAGE.molettes = {
	CAM_LUM = {nom = "TUR_LUM", dit = "BRIGHTNESS ", cran = function(v) return math.floor((v * 6 - 3) * 2 + 0.5) / 2 end, place = function(n) return (n + 3) / 6 end},
	CAM_CTR = {nom = "TUR_CONTRASTE", dit = "CONTRAST ", cran = function(v) return 1 + math.floor(v * 10 + 0.5) / 2 end, place = function(n) return (n - 1) / 5 end},
}
function IMAGE.tourner(i, m, v)
	local n = m.cran(v)
	if IMAGE.depuis < 1 or n == lire_param(m.nom) or not permis(i) then return end -- positions données au départ, ou molette remise en place
	h(m.nom):set(n) dire(i, m.dit..(n == 0 and "AUTO" or n))
end
function IMAGE.aligner(dt)
	IMAGE.depuis = IMAGE.depuis + dt
	if IMAGE.depuis < 1 then return end
	for i = 1, 5 do for suf, m in pairs(IMAGE.molettes) do
		local nom, n = "OP"..i.."_"..suf, lire_param(m.nom)
		if m.cran(lire(nom)) ~= n then geste(nom, m.place(n)) end
	end end
end
-- Laser de la boule : ORD_LAS_ARME (sécurité), ORD_LAS_TIR (demandé), ORD_LAS_CODE. Il éclaire ce que vise la caméra ; Systems/mission.lua dit ce qui se passe vraiment (LAS_ETAT).
local function armer_laser(i)
	if not permis(i) then return end
	local a = lire_param("ORD_LAS_ARME") > 0.5
	if not a and lire_param("CDE_OPTRONIQUE_MISSION") < 0.5 then return dire(i, "EO TURRET IS OFF") end
	h("ORD_LAS_TIR"):set(0) h("ORD_LAS_ARME"):set(a and 0 or 1)
	dire(i, a and "LASER SAFE" or "LASER ARMED - CODE "..lire_param("ORD_LAS_CODE"))
end
local function tirer_laser(i)
	if not permis(i) then return end
	if lire_param("ORD_LAS_TIR") > 0.5 then h("ORD_LAS_TIR"):set(0) return dire(i, "LASER OFF") end
	if lire_param("ORD_LAS_ARME") < 0.5 then return dire(i, "LASER IS SAFE - ARM IT FIRST") end
	h("ORD_LAS_TIR"):set(1) dire(i, "LASER ON - CODE "..lire_param("ORD_LAS_CODE"))
end
local function code_valide(n) return tostring(n):match("^1[1-7][1-8][1-8]$") ~= nil end
local function mettre_code(i, n)
	if not permis(i) then return end
	h("ORD_LAS_CODE"):set(n) dire(i, "LASER CODE "..n)
end
local function code_laser(pas) return function(i)
	local n = lire_param("ORD_LAS_CODE")
	repeat n = n + pas if n > 1788 then n = 1111 elseif n < 1111 then n = 1788 end until code_valide(n)
	mettre_code(i, n)
end end
-- la caméra sur un point du monde (grille du jeu)
local function viser_point(i, gx, gz, texte)
	if not permis(i) then return end
	if lire_param("CDE_OPTRONIQUE_MISSION") < 0.5 then return dire(i, "EO TURRET IS OFF") end
	local x, z, c, s = grille()
	local dn, de = gx - x, gz - z
	h("ORD_TUR_PX"):set(de * c + dn * s) h("ORD_TUR_PY"):set(dn * c - de * s) h("ORD_TUR_PISTE"):set(0) monter("ORD_TUR_POINT")
	point_garde(i) dire(i, texte)
end
local vise_route, vise_marque = {}, {}
local function viser_route(i) -- point suivant de la route du FMS, en partant de celui que vise l'avion
	local n = lire_param("EOP_RTE_N")
	if n < 1 then return dire(i, "NO ROUTE") end
	vise_route[i] = vise_route[i] and tourner(math.min(vise_route[i], n), 1, n) or borner(lire_param("NAV_ACTIF"), 1, n)
	local k = vise_route[i]
	viser_point(i, lire_param("EOP_RTE"..k.."_X"), lire_param("EOP_RTE"..k.."_Z"), "CAMERA TO "..tostring(h("EOP_RTE"..k.."_NOM"):get()))
end
local function viser_marque(i)
	local k = vise_marque[i] or 0
	for _ = 1, OP.marques do
		k = tourner(math.max(k, 1), vise_marque[i] and 1 or 0, OP.marques) vise_marque[i] = k
		if lire_param("MRQ"..k) > 0.5 then return viser_point(i, lire_param("MRQ"..k.."_X"), lire_param("MRQ"..k.."_Z"), "CAMERA TO MARK "..k) end
	end
	dire(i, "NO MARK - PUT ONE WITH MARK")
end
-- Saisie au poste : 4 chiffres = code laser ; 13 chiffres = coordonnées, degrés minutes centièmes (ddmmcc dddmmcc). L'hémisphère est celui qui tombe le plus près de l'avion.
local saisie = {}
local function montrer_saisie(i)
	if lire_param("OPS"..i.."_MENU") == 5 then return CLIC.ecrire_nom(i) end -- volet NAME ouvert : les chiffres du clavier écrivent le nom
	local s = saisie[i] or ""
	if s == "" then return dire(i, "ENTRY CLEARED") end
	if #s <= 4 then return dire(i, "ENTRY "..s..("_"):rep(4 - #s)) end
	s = s..("_"):rep(13 - #s)
	dire(i, "ENTRY "..s:sub(1, 2).." "..s:sub(3, 4).."."..s:sub(5, 6).."  "..s:sub(7, 9).." "..s:sub(10, 11).."."..s:sub(12, 13)) msg_t[i] = 30
end
local function chiffre(c) return function(i) saisie[i] = ((saisie[i] or "")..c):sub(1, 13) montrer_saisie(i) end end
local function effacer_saisie(i) saisie[i] = (saisie[i] or ""):sub(1, -2) montrer_saisie(i) end
local function valider_saisie(i)
	if lire_param("OPS"..i.."_MENU") == 5 then return CLIC.garder_nom(i) end
	local s = saisie[i] or ""
	if #s == 4 then
		if not code_valide(s) then return dire(i, "BAD CODE - 1111 TO 1788, NO 0 OR 9") end
		saisie[i] = nil return mettre_code(i, tonumber(s))
	elseif #s ~= 13 then return dire(i, "4 DIGITS: CODE - 13 DIGITS: LAT LONG") end
	local d1, m1, d2, m2 = tonumber(s:sub(1, 2)), tonumber(s:sub(3, 6)) / 100, tonumber(s:sub(7, 9)), tonumber(s:sub(10, 13)) / 100
	if d1 > 89 or m1 >= 60 or d2 > 179 or m2 >= 60 then return dire(i, "FORMAT ERROR") end
	local x, z = ici()
	local g = lo_to_geo_coords(x, z)
	local lat, lon = d1 + m1 / 60, d2 + m2 / 60
	if math.abs(-lat - g.lat) < math.abs(lat - g.lat) then lat = -lat end
	if math.abs(-lon - g.lon) < math.abs(lon - g.lon) then lon = -lon end
	local p = geo_to_lo_coords(lat, lon)
	if not p or math.sqrt((p.x - x) ^ 2 + (p.z - z) ^ 2) > OP.saisie_max * 1852 then return dire(i, "POINT TOO FAR - CHECK ENTRY") end
	saisie[i] = nil
	for k = 1, OP.marques do if lire_param("MRQ"..k) < 0.5 then
		h("MRQ"..k.."_X"):set(math.floor(p.x + 0.5)) h("MRQ"..k.."_Z"):set(math.floor(p.z + 0.5)) h("MRQ"..k):set(1)
		vise_marque[i] = k
		return viser_point(i, p.x, p.z, "CAMERA TO MARK "..k)
	end end
	viser_point(i, p.x, p.z, "CAMERA TO POINT - 9 MARKS MAX")
end
-- toutes les pistes d'un secteur : autour du curseur s'il est montré, sinon de la piste choisie, sinon du côté regardé, sinon partout
local iff_poste, iff_rep = nil, nil -- poste qui attend le compte rendu
local function interroger_secteur(i)
	local az, demi, p = cap_vrai, 180, trouver(lire_param("OPS"..i.."_SEL"))
	if lire_param("OPS"..i.."_CUR") > 0.5 and page[i] ~= 4 then
		local e, n = vers_monde(i, lire_param("OPS"..i.."_CX"), lire_param("OPS"..i.."_CY"))
		az, demi = math.deg(math.atan2(e, n)), OP.secteur_iff
	elseif p then az, demi = p.rel + cap_vrai, OP.secteur_iff end
	iff_poste, iff_rep = i, lire_param("IFF_S_REP")
	h("ORD_IFF_AZ"):set(az % 360) h("ORD_IFF_DEMI"):set(demi) monter("ORD_IFF_SECT")
	dire(i, demi == 180 and "IFF SENT ALL AROUND" or string.format("IFF SECTOR %03d +/-%d", cap360(az + ecart), demi))
end
local function iff_automatique(i)
	h("ORD_IFF_COUPE"):set(1 - lire_param("ORD_IFF_COUPE"))
	dire(i, lire_param("ORD_IFF_COUPE") > 0.5 and "IFF ON REQUEST ONLY" or "IFF AUTOMATIC")
end
-- contre-mesures : le poste 3 seul (Systems/contre_mesures.lua)
local MODES_CM = {[0] = "OFF", "MANUAL", "SEMI-AUTO", "AUTOMATIC"}
local function contre_mesure(k) return function(i)
	if i ~= OP.poste_cm then return dire(i, "COUNTERMEASURES: STATION "..OP.poste_cm) end
	if lire_param("CM_ETAT") < 0.5 and k ~= 4 and k ~= 5 then return dire(i, "SELF PROTECTION OFF") end
	if k <= 3 and lire_param("CM_ETAT") == 1 then return dire(i, "NO RELEASE ON GROUND") end
	if k <= 3 and lire_param("CM_ETAT") == 6 then return dire(i, "COUNTERMEASURES MODE IS OFF") end
	h("NB_CM_DEMANDE"):set(k)
	dire(i, k == 4 and "COUNTERMEASURES "..MODES_CM[(lire_param("CM_MODE") + 1) % 4] or k == 6 and (lire_param("CM_BROUILLEUR") > 0.5 and "JAMMER OFF" or "JAMMER ON") or ({"PROGRAM RELEASED", "ONE FLARE", "ONE CHAFF", [5] = "NEXT PROGRAM"})[k])
end end
-- menu ACTIONS : ce que fait chaque nom de OP.categories (Ecrans/boutons_operateur.lua)
local ACTIONS = {
	["INTERROGATE IFF"] = interroger, ["SET FRIEND"] = classer(2), ["SET HOSTILE"] = classer(3), ["SET NEUTRAL"] = classer(4), ["SET UNKNOWN"] = classer(1), ["NAME TRACK"] = function(i) CLIC.ouvrir_nom(i) end,
	["IFF SECTOR"] = interroger_secteur, ["IFF AUTO ON / OFF"] = iff_automatique, ["MARK / UNMARK"] = marquer, ["CLEAR ALL MARKS"] = effacer_marques, ["SET BULLSEYE"] = function(i) BULLSEYE.poser(i) end, ["MISSION BULLSEYE"] = function(i) BULLSEYE.mission(i) end,
	["RADAR MODE"] = mode_radar, ["RADAR SCREEN"] = image_ou_carte, ["RADAR MAP MODE"] = mode_sol, ["RADAR IMAGE"] = image_zone, ["RADAR SCAN WIDTH"] = largeur_sol, ["RADAR FREEZE"] = geler_sol, ["IMAGE SIZE SMALLER"] = taille_directe(1), ["IMAGE SIZE LARGER"] = taille_directe(-1),
	["CENTER ON US"] = cote_sol, ["CENTER ON TRACK"] = orienter, ["SURF MIX / SEA / GND"] = choisir_surface, ["MAP BACKGROUND"] = fond,
	["SLAVE TURRET"] = asservir, ["RELEASE TURRET"] = lacher, ["ZOOM IN"] = function(i) zoom(1)(i, "palier") end, ["ZOOM OUT"] = function(i) zoom(-1)(i, "palier") end, ["TURRET LEFT"] = pointer(-1, 0), ["TURRET RIGHT"] = pointer(1, 0), ["TURRET UP"] = pointer(0, 1), ["TURRET DOWN"] = pointer(0, -1),
	["NEXT SENSOR"] = voie, ["TAKE / GIVE CAMERA"] = demander, ["CAMERA TO WAYPOINT"] = viser_route, ["CAMERA TO MARK"] = viser_marque,
	["CONTRAST UP"] = contraste(1), ["CONTRAST DOWN"] = contraste(-1), ["BRIGHTNESS UP"] = luminosite(1), ["BRIGHTNESS DOWN"] = luminosite(-1), ["PICTURE IN PICTURE"] = incruster, ["SWAP PICTURES"] = echanger,
	["CAMERA ON RADAR"] = camera_radar, ["CAMERA WIDTH"] = champ_camera, ["CAMERA BY HAND"] = prendre_camera,
	["LASER ARM / SAFE"] = armer_laser, ["LASER FIRE / STOP"] = tirer_laser, ["LASER CODE UP"] = code_laser(1), ["LASER CODE DOWN"] = code_laser(-1),
	["CM: RELEASE / CONF"] = contre_mesure(1), ["CM: ONE FLARE"] = contre_mesure(2), ["CM: ONE CHAFF"] = contre_mesure(3), ["CM: NEXT MODE"] = contre_mesure(4), ["CM: NEXT PROGRAM"] = contre_mesure(5), ["CM: JAMMER ON / OFF"] = contre_mesure(6)}
for n, nom in ipairs(OP.actions) do ACTIONS[n] = ACTIONS[nom] end
-- C et V : radar du sol à la page SURFACE, caméra à la page de la tourelle
local function selon(carte, camera) return function(i) if not sur_carte(i) then camera(i) elseif page[i] == 2 then carte(i) end end end
-- ordres directs du clavier et des manettes (Systems/touches.lua) : numéro x 0,01 sur l'appui de la molette CANAL
local function portee_ou_zoom(n) local loupe = zoom(-n) return function(i) if a_la_main(i) then loupe(i) else portee(i, n) end end end -- caméra en main : A et E la zooment
local DIRECTS = {portee_ou_zoom(1), portee_ou_zoom(-1), function(i) piste_suivante(i, 1) end, function(i) piste_suivante(i, -1) end,
	interroger, classer(2), classer(3), classer(4), classer(1), asservir_ou_lacher, zoom(1), zoom(-1), diriger(-1, 0), diriger(1, 0), diriger(0, 1), diriger(0, -1), mode_radar,
	diriger(-1, 1), diriger(1, 1), diriger(-1, -1), diriger(1, -1), voie_1, contraste(1), contraste(-1), luminosite(1), luminosite(-1), selon(mode_sol, incruster), function(i) return (sur_carte(i) and image_zone or echanger)(i) end, cote_sol, orienter, marquer, geler_sol, fond, camera_radar, champ_camera, prendre_camera, demander, partir, armer_laser, tirer_laser,
	chiffre("0"), chiffre("1"), chiffre("2"), chiffre("3"), chiffre("4"), chiffre("5"), chiffre("6"), chiffre("7"), chiffre("8"), chiffre("9"), effacer_saisie, valider_saisie, viser_route, viser_marque}
-- 55 à 62 : mêmes directions, vitesse lente et constante
for _, d in ipairs({{-1, 0}, {1, 0}, {0, 1}, {0, -1}, {-1, 1}, {1, 1}, {-1, -1}, {1, -1}}) do local f = diriger(d[1], d[2]) DIRECTS[#DIRECTS + 1] = function(i) return f(i, "lent") end end
DIRECTS[63], DIRECTS[64] = taille_directe(1), taille_directe(-1) -- U, Y : zone fine plus petite, plus grande
DIRECTS[65] = choisir_surface
for k = 1, 6 do DIRECTS[65 + k] = contre_mesure(k) end
DIRECTS[72] = voie_3
SURV = dofile(LockOn_Options.script_path.."Systems/carte_surv.lua")({OP = OP, h = h, mettre = mettre, lire_param = lire_param, texte = texte, dire = dire, page = page, ici = ici, cap = function() return cap_vrai end, ecart = function() return ecart end, cap360 = cap360, recevoir = recevoir, trouver = trouver, de_page = de_page, changer_vue = changer_vue, vers_monde = vers_monde,
	placer = function(...) return placer(...) end, altitude = function(p) return ALTITUDE(p) end, places = function(i) return CLIC.sites[i] or {} end, couper = function(...) return DESSINS.couper(...) end, referencer = function(i) CLIC.mesurer(i) end})
for k, f in ipairs(SURV.ORDRES) do DIRECTS[72 + k] = f end -- 73 à 94 : carte des postes arrière
DIRECTS[95] = function(i) iff_poste, iff_rep = i, lire_param("IFF_S_REP") h("ORD_IFF_AZ"):set(cap_vrai % 360) h("ORD_IFF_DEMI"):set(180) monter("ORD_IFF_SECT") dire(i, "IFF SENT ALL AROUND") end

local function menu(i) return lire_param("OPS"..i.."_MENU") end -- 1 RADIO, 2 portée, 3 LIST, 4 ACTIONS, 5 NAME, 6 STATION
local function molette(i, n)
	local m, pg = menu(i), page[i]
	if m == 1 then h("OPS"..i.."_RADIO"):set(tourner(lire_param("OPS"..i.."_RADIO"), n, #OP.radios))
	elseif m == 2 and pg == 4 then zoom(n)(i)
	elseif m == 2 then portee(i, n)
	elseif m == 4 then h("OPS"..i.."_ACTION"):set(tourner(lire_param("OPS"..i.."_ACTION"), n, #ACTIONS))
	else piste_suivante(i, n) end
end
local function piste_sur_emetteur(i) -- la piste la plus proche du gisement de l'émetteur choisi
	recevoir()
	local mieux, choix = 10, nil
	local s = CARTE_SITES.de(lire_param("OPS"..i.."_EMET"))
	if s then local p = s.piste > 0 and trouver(s.piste) if p then h("OPS"..i.."_SEL"):set(p.NUM) dire(i, "TRK "..p.NUM.." SELECTED") else dire(i, "NO FIX YET - BEARING ONLY") end return end
	for _, e in ipairs(emetteurs) do if e.k == lire_param("OPS"..i.."_EMET") then
		for _, p in ipairs(pistes) do local d = math.abs((p.rel - e.rel + 180) % 360 - 180) if d < mieux then mieux, choix = d, p end end
	end end
	if choix then h("OPS"..i.."_SEL"):set(choix.NUM) dire(i, "TRK "..choix.NUM.." SELECTED") else dire(i, "NO TRACK ON BEARING") end
end
local function appuyer(i)
	local m, pg = menu(i), page[i]
	if m == 1 then local r = lire_param("OPS"..i.."_RADIO") h("OPS"..i.."_EMIS"):set(r) dire(i, "TRANSMIT ON "..OP.radios[r][2])
	elseif m == 2 and pg == 4 then asservir_ou_lacher(i)
	elseif m == 2 then h("OPS"..i.."_PORTEE"):set(OP.portee_depart)
	elseif m == 4 then ACTIONS[lire_param("OPS"..i.."_ACTION")](i)
	elseif pg == 3 then piste_sur_emetteur(i)
	else interroger(i) end
end

-- manette d'un poste, reçue par le même bouton : -(axe x 0,1 + (position + 1) x 0,045), axe 1 azimut, 2 site, 3 zoom
function manette(i, v)
	local k = math.floor(v / 0.1 + 1e-6)
	local a = (v - k * 0.1) / 0.045 - 1
	a = math.abs(a) < 0.05 and 0 or (math.abs(a) - 0.05) / 0.95 * (a > 0 and 1 or -1)
	axes[i] = axes[i] or {0, 0, 0}
	if axes[i][k] then axes[i][k] = a * math.abs(a) end -- fin autour du centre
end

-- écran et clavier cliquables, BRAA, bullseye, interception (Systems/ecran_clic.lua)
CLIC = dofile(LockOn_Options.script_path.."Systems/ecran_clic.lua")({OP = OP, h = h, lire = function(n) return lire(n) end, lire_param = lire_param, geste = function(n, v) return geste(n, v) end, dire = dire, mettre = mettre, texte = texte, borner = borner, cap360 = cap360, msg_t = msg_t, curseur_t = curseur_t, neuve = neuve, pan = pan,
	page = page, saisie = saisie, directs = DIRECTS, actions = ACTIONS, piste_sur_emetteur = piste_sur_emetteur, recevoir = recevoir, trouver = trouver, de_page = de_page, placer = function(...) return placer(...) end, image_sol = image_sol, eventail = eventail, vers_monde = vers_monde, vers_vrai = vers_vrai, ici = ici, portee = portee, diriger = diriger, pointer = pointer,
	montrer_saisie = montrer_saisie, effacer_saisie = effacer_saisie, valider_saisie = valider_saisie, altitude = function(p) return ALTITUDE(p) end, ecart = function() return ecart end, emetteurs = function() return emetteurs end})
CLIC.depart()
DESSINS = dofile(LockOn_Options.script_path.."Systems/dessins.lua")({h = h, mettre = mettre, lire_param = lire_param, texte = texte})
DESSINS.depart()
POINTS_CAMERA = dofile(LockOn_Options.script_path.."Systems/points_camera.lua")({OP = OP, h = h, mettre = mettre, lire_param = lire_param, texte = texte, vers_vrai = vers_vrai, ici = ici, en_piste = en_piste, placer = function(...) return placer(...) end})

function sur_commande(nom, v)
	local i, suf = tonumber(nom:sub(3, 3)), nom:sub(5)
	local c = liste[nom]
	if c.groupe then
		-- Une seule touche enfoncée par groupe, et toujours une.
		local autre = false
		for _, o in ipairs(groupes[c.groupe]) do
			if o.nom ~= nom and lire(o.nom) > 0.5 then
				if v > 0.5 then moi:performClickableAction(o.id, 0, true) else autre = true end
			end
		end
		if v > 0.5 then
			if c.page then page[i] = c.page end
			for k, m in ipairs({"RAD_COM", "RAD_NAV", "RAD_DATA", "RAD_MENU"}) do if suf == m then h("OPS"..i.."_MENU"):set(k) end end
		elseif not autre then moi:performClickableAction(c.id, 1, true) if c.page == 2 and page[i] == 2 then choisir_surface(i) end end
	elseif suf == "APPEL" and v > 0.5 then
		appel[i] = not appel[i]
		voyant(nom, appel[i])
		h("APPEL_OP"..i):set(appel[i] and 1 or 0)
	elseif suf == "AUD_ALERTE" then
		-- alerte générale : l'appel vers l'avant allume le voyant et sonne chez les pilotes (Systems/radio.lua)
		appel[i] = v > 0.5
		voyant("OP"..i.."_APPEL", appel[i])
		h("APPEL_OP"..i):set(appel[i] and 1 or 0)
		h("ALERTE_OP"):set(0)
		for k = 1, 5 do if lire("OP"..k.."_AUD_ALERTE") > 0.5 then h("ALERTE_OP"):set(k) end end
		if v > 0.5 then h("ALERTE_OP"):set(i) end
	elseif suf == "CAMERA" then if v > 0.5 then demander(i) end
	elseif IMAGE.molettes[suf] then IMAGE.tourner(i, IMAGE.molettes[suf], v)
	elseif suf == "LASER" then if v > 0.5 then armer_laser(i) end
	elseif suf == "RAD_CANAL" then molette(i, v)
	elseif suf == "RAD_CANAL_APPUI" then
		if v > 0.99 then appuyer(i)
		elseif v > 0.005 then local f = DIRECTS[math.floor(v / 0.01 + 0.5)] if f then f(i, true) end
		elseif v < -0.5 then CLIC.recevoir(i, math.floor((-v - 0.5) / 0.0002 + 0.5)) -- écran et clavier cliquables
		elseif v < -0.05 then manette(i, -v)
		else
			-- 0 : tout relâché ; -0,01 : le zoom ; -0,02 : la direction
			if v > -0.005 or v < -0.015 then if pan[i] and pan[i].t > 0.4 then if pan[i].curseur then pan[i].t = math.max(0.001, pan[i].t - 29.9) elseif pan[i].depuis > 0 then pan[i] = nil else pan[i].t = 0.01 end end end -- un appui bref bouge quand même un peu
			if v > -0.015 and zoomer[i] then if zoomer[i].depuis > 0 then zoomer[i] = nil else zoomer[i].fini = true end end
		end
	elseif suf == "CHRONO" and v > 0.5 then marche[i] = not marche[i]
	elseif suf == "CHRONO_RAZ" and v > 0.5 then chrono[i] = 0
	elseif suf == "AUD_ESSAI" then essai[i] = v > 0.5 end
end

function sur_temps(dt)
	IMAGE.aligner(dt)
	IMAGE.forcer = IMAGE.forcer or dofile(LockOn_Options.script_path.."Systems/ecran_force.lua")(function() return page[OP.poste_cm] end, function(n) page[OP.poste_cm] = n end, 3) -- menace : page ESM du poste 3
	IMAGE.forcer()
	local heure = (get_absolute_model_time() / 3600) % 24
	local jour = heure > 6.5 and heure < 20
	local courant = math.max(lire_param("ALIM_BARRE_1"), lire_param("ALIM_BARRE_2")) > 0.5
	if iff_poste and lire_param("IFF_S_REP") ~= iff_rep then
		local n = lire_param("IFF_S_N")
		dire(iff_poste, n < 0 and "MAIN RADAR OFF - NO IFF" or string.format("IFF: %d ASKED, %d MODE 4 VALID", n, lire_param("IFF_S_AMIS")))
		iff_poste = nil
	end
	h("LUM_CABINE"):set(courant and (jour and 1 or 0.12) or 0) -- plafonnier de la salle de mission, baissé la nuit
	local az, site = 0, 0
	for i = 1, 5 do
		local p = "OP"..i.."_"
		if marche[i] then chrono[i] = chrono[i] + dt end
		h("CHRONO_OP"..i):set(math.floor(chrono[i]))
		h("RETRO_OP"..i):set(lire(p.."AUD_ECLAIR") * (courant and 1 or 0)) -- inscriptions de la console
		local alim = lire(p.."ALIM") > 0.5
		h("PAGE_OP"..i):set(alim and page[i] or 0)
		h("ALIM_OP"..i):set(alim and courant and 1 or 0)
		if not (alim and courant) and lire_param("ORD_CAM") == i and lire_param("ORD_LAS_ARME") > 0.5 then h("ORD_LAS_TIR"):set(0) h("ORD_LAS_ARME"):set(0) end -- poste éteint : laser en sécurité
		-- éclat des écrans du poste : 0,85 (réglage d'origine) et plus = plein éclat
		for e, m in pairs({ECRAN_OP_ = "LUM_ECRAN", AFF_OP_RADIO_ = "RAD_LUM", AFF_OP_INTER_ = "INT_LUM"}) do h("VOILE_"..e..i):set(math.max(0, 1 - lire(p..m) / 0.8) * 0.94) end
		for _, m in ipairs(MOLETTES) do
			local n = lire(p..m)
			if m == "HAUT_LUM" then n = lire(p.."AUD_LAMPE") > 0.5 and n or 0 end
			if not courant or m == "LUM_ECRAN" and not alim then n = 0 end -- plus de courant : tout s'éteint, lampes de table comprises
			h("LUM_"..p..m):set(n)
		end
		if msg_t[i] then msg_t[i] = msg_t[i] - dt if msg_t[i] <= 0 then msg_t[i] = nil h("OPS"..i.."_MSG"):set("---") mettre("EOP"..i.."_DIT", 0) end end
		if curseur_t[i] then curseur_t[i] = curseur_t[i] - dt if curseur_t[i] <= 0 then curseur_t[i] = nil h("OPS"..i.."_CUR"):set(0) end end
		if sol_t[i] then
			local q = sol_t[i] q.t = q.t - dt
			if lire_param("SOL_REP") ~= q.rep then
				sol_t[i] = nil
				local e = lire_param("SOL_ETAT")
				if e == 1 then
					page[i] = 2 -- demandée depuis SURV ou LINK 16 : l'image est sur la page SURFACE
					h("OPS"..i.."_SOL"):set(1) h("SOL_PATCH"):set(1) h("OPS"..i.."_CX"):set(0) h("OPS"..i.."_CY"):set(0) end
				if e == 1 or image_sol(i) and not eventail(i) then h("ORD_SOL_L"):set(borner(RADAR_IMAGE.rang(lire_param("SOL_L")) + 1, 1, #RADAR_IMAGE.largeurs)) end -- le cadre montre la taille d'après
				dire(i, ({[1] = string.format("RADAR MAPPING %.0f S", RADAR_IMAGE.duree(RADAR_IMAGE.rang(lire_param("SOL_L")), math.sqrt(sol_e() ^ 2 + sol_n() ^ 2))), [-1] = "SURF RADAR OFF", [-2] = "TOO CLOSE TO TRACK LINE", [-3] = "AREA TOO FAR", [-4] = "AREA TOO CLOSE"})[e] or "NO MAP")
			elseif q.t <= 0 then sol_t[i] = nil dire(i, "SURF RADAR OFF") end
		end
		if verrou_t[i] then
			verrou_t[i] = verrou_t[i] - dt
			if verrou_t[i] <= 0 then
				verrou_t[i] = nil
				local n = lire_param("TUR_PISTE")
				if n > 0 then h("OPS"..i.."_SEL"):set(n) end
				dire(i, n > 0 and "LOCKED ON TRK "..n or lire_param("TUR_MODE") == 4 and "GROUND POINT HELD" or "NOTHING UNDER CROSS")
			end
		end
		if axes[i] and sur_carte(i) and not a_la_main(i) then CLIC.manette(i, axes[i], dt) end -- manette : curseur du radar et portée
		if pan[i] and pan[i].curseur and lire_param("OPS"..i.."_CUR") < 0.5 then pan[i] = nil end -- curseur rangé en route : la carte ne glisse plus
		if pan[i] and pan[i].curseur then
			local q = pan[i]
			q.depuis, q.t = q.depuis + dt, q.t - dt
			local pas = math.min(420, 90 + 260 * q.depuis) * dt -- part doucement, puis accélère
			local x, y = lire_param("OPS"..i.."_CX") + q.az * pas, lire_param("OPS"..i.."_CY") - q.site * pas
			local r = math.sqrt(x * x + y * y)
			local cadre = select(5, vue_poste(i))
			if eventail(i) then
				local a = tour_fan() -- jamais derrière la pointe de l'éventail
				x, y = RADAR_IMAGE.depuis_ecran(borner(x, -OP.sol_l, OP.sol_l), borner(y, -OP.sol, OP.sol), a)
				x, y = RADAR_IMAGE.sur_ecran(x, math.min(y, RADAR_IMAGE.pied - 15), a)
			elseif image_sol(i) then x, y = borner(x, -OP.sol, OP.sol), borner(y, -OP.sol, OP.sol)
			elseif cadre then -- poussé contre le bord : la carte glisse dessous
				local bx, by = borner(x, 12 - cadre[1], cadre[3] - 12), borner(y, 12 - cadre[2], cadre[2] - 12)
				if bx ~= x or by ~= y then SURV.glisser(i, x - bx, y - by) end
				x, y = bx, by
			elseif r > OP.r then x, y = x * OP.r / r, y * OP.r / r end
			h("OPS"..i.."_CX"):set(x) h("OPS"..i.."_CY"):set(y)
			curseur_t[i] = 20
			if revenir[i] and lire_param("ORD_CAM") == 0 and lire_param("OPS"..i.."_VUE") > 0.5 then donner(i) end
			local s = sous_curseur(i)
			if s and s.NUM ~= lire_param("OPS"..i.."_SEL") then h("OPS"..i.."_SEL"):set(s.NUM) neuve[i] = true end -- toucher une piste la choisit
			if q.t <= 0 or not sur_carte(i) then pan[i] = nil end
		elseif pan[i] then
			-- part très doucement, à pleine vitesse après 1,4 s : un appui bref déplace l'image de moins d'un centième
			local q = pan[i]
			local k = q.fixe or q.lent and OP.camera_douce or OP.camera_douce + (1 - OP.camera_douce) * math.min(1, q.depuis / 1.4) ^ 2
			q.depuis = q.depuis + dt
			az, site = az + q.az * k, site + q.site * k
			pan[i].t = pan[i].t - dt
			if pan[i].t <= 0 then pan[i] = nil end
		end
	end
	-- manettes et zoom tenu : seulement pour celui qui a la caméra
	local fort = 0
	for i = 1, 5 do
		local a, z = axes[i], zoomer[i]
		if a and (a[1] ~= 0 or a[2] ~= 0 or a[3] ~= 0) and (page[i] == 4 or a_la_main(i)) and lire_param("ORD_CAM") == 0 then donner(i) end
		if lire_param("ORD_CAM") ~= i then zoomer[i] = nil
		else
			if a and (page[i] == 4 or a_la_main(i)) then
				if a[1] ~= 0 or a[2] ~= 0 then az, site = az + a[1], site + a[2] h("ORD_TUR_PISTE"):set(0) end
				if a[3] ~= 0 then fort = fort + a[3] h("ORD_TUR_LARGE"):set(0) end
			end
			if z then
				z.depuis = z.depuis + dt
				fort = fort + z.sens * math.min(1, 0.25 + z.depuis)
				if z.fini then zoomer[i] = nil end
			end
		end
	end
	mettre("ORD_TUR_ZOOMER", borner(fort, -1, 1))
	suivi_t = suivi_t - dt
	if suivi_t <= 0 then suivi_t = 0.2 local i = lire_param("ORD_TUR_SUIVI") if i >= 1 and i <= 5 then mener_camera(i) end end
	for i = 1, 5 do if a_la_main(i) then curseur_camera(i) end end
	-- touches CAM : vert, je l'ai ; orange, je l'attends (clignote vite entre les deux appuis) ; les deux, on me la demande
	local n, demandee, battre = lire_param("ORD_CAM"), false, heure * 3600 % 1 < 0.5
	for i = 1, 5 do if lire_param("OPS"..i.."_ATT") > 0 then demandee = true end end
	for i = 1, 5 do
		if armee[i] then armee[i] = armee[i] - dt if armee[i] <= 0 then armee[i] = nil end end
		voyant("OP"..i.."_CAMERA", n == i or essai[i])
		local orange = essai[i] or lire_param("CDE_ESSAI_LAMPES") > 0.5 or lire_param("OPS"..i.."_ATT") > 0 and (not armee[i] or heure * 3600 % 0.3 < 0.15) or n == i and demandee and battre
		voyant("OP"..i.."_LASER", n == i and lire_param("LAS_ETAT") >= 2.5 and lire_param("LAS_ETAT") <= 3.5 or essai[i]) -- vert : il éclaire
		h("LAMPE_OP"..i.."_LASER_ATT"):set((essai[i] or lire_param("CDE_ESSAI_LAMPES") > 0.5 or n == i and lire_param("ORD_LAS_ARME") > 0.5) and lire_param("COURANT") > 0.5 and 1 or 0) -- orange : armé
		h("LAMPE_OP"..i.."_CAMERA_ATT"):set(orange and lire_param("COURANT") > 0.5 and 1 or 0)
	end
	mettre("ORD_TUR_AZ", borner(az, -1, 1)) mettre("ORD_TUR_SITE", borner(site, -1, 1))
	for nom, c in pairs(liste) do
		if c.lampe and essai[tonumber(nom:sub(3, 3))] then h("LAMPE_"..nom):set(1) end
	end
end

-- ---------------------------------------------------------------- écrans : calculés à chaque place, un poste à la fois (cadence : voir update, à la fin)
local SOURCES = {{1, "MAIN"}, {2, "BELLY"}, {4, "ESM"}, {8, "L16"}, {16, "EO"}}
local function source(s)
	local t = {}
	for _, q in ipairs(SOURCES) do if math.floor(s / q[1]) % 2 == 1 then t[#t + 1] = q[2] end end
	return #t > 0 and table.concat(t, "+") or "---"
end
local function altitude(p) if p.CAT == 2 then return "SEA" elseif p.CAT == 3 then return "GND" end return p.ALT >= 10000 and string.format("FL%03d", math.floor(p.ALT / 100 + 0.5)) or string.format("%d FT", math.floor(p.ALT / 100 + 0.5) * 100) end
local AIDES = {"RADIO    PUSH: TRANSMIT ON IT", "RANGE    PUSH: 160 NM", "TRACK    PUSH: INTERROGATE IFF", "ACTION    PUSH: EXECUTE"}
ALTITUDE = altitude
local function aide(m, pg)
	if pg == 3 and m == 3 then return "EMITTER    PUSH: SELECT ITS TRACK" end
	if pg == 4 and m == 2 then return "ZOOM    PUSH: SLAVE / RELEASE" end
	return AIDES[m] or AIDES[3]
end
local function pose_image(x, y, avant) -- un point de l'image, compté depuis le centre de la carte, comme les autres pages
	if avant then return x, y end
	local r = math.pi * lire_param("MB_ROULIS_VU") -- l'image du miroir penche avec l'avion (boule.lua)
	return x * math.cos(r) - y * math.sin(r) + OP.image.x - OP.cx, x * math.sin(r) + y * math.cos(r) + OP.image.y - OP.cy
end
-- place d'une piste à l'écran, en pixels depuis le centre (x à droite, y vers le bas) ; rien si elle est hors champ
function placer(p, pg, por, avant, poste)
	if poste and eventail(poste, pg) then return point_eventail(p.X, p.Y) end
	if poste and image_sol(poste, pg) then
		local x, y = vers_image(p.X, p.Y)
		if math.abs(x) < OP.sol and math.abs(y) < OP.sol then return x, y end
		return
	end
	if pg == 4 then
		-- ce que montre vraiment l'image (Systems/boule.lua), pour que les repères ne s'en écartent pas
		local boule = lire_param("MB_CHAMP") > 0
		if p.NUM and p.NUM == lire_param("TUR_PISTE") and lire_param("TUR_MODE") == 3 and lire_param("MB_CALE") > 0.5 then return pose_image(0, 0, avant) end
		local champ = math.max(0.5, lire_param(boule and "MB_CHAMP" or "TUR_CHAMP")) / 2
		local d = math.max(p.dist * 1852, 1)
		local site = math.deg(math.atan2((p.ALT - lire_param("NAV_ALT")) / 3.28084, d)) -- le monde du jeu est plat, comme pour la visée (capteurs_tourelle.lua)
		-- même perspective que l'image : tangentes autour de l'axe de visée (valeurs fines, pas celles affichées)
		local g, s, v = math.rad(p.rel - lire_param(boule and "MB_VUE_AZ" or "TUR_AZ_FIN")), math.rad(site), math.rad(lire_param(boule and "MB_VUE_SITE" or "TUR_SITE_FIN"))
		local devant = math.cos(s) * math.cos(g) * math.cos(v) + math.sin(s) * math.sin(v)
		if devant <= 0 then return end
		local I = OP.image
		local l, haut = avant and OP.vue or I.l, avant and OP.vue or I.h
		local k = l / math.tan(math.rad(champ)) / devant
		local x, y = math.cos(s) * math.sin(g) * k, -(math.sin(s) * math.cos(v) - math.cos(s) * math.cos(g) * math.sin(v)) * k
		if math.abs(x) >= l or math.abs(y) >= haut then return end
		return pose_image(x, y, avant)
	else
		local ax, ay, rp, nez, cadre = vue_poste(poste, pg)
		local r, a = p.dist / por * rp, math.rad(p.rel + nez)
		local x, y = ax + r * math.sin(a), ay - r * math.cos(a)
		if cadre and SURV.dedans(cadre, x, y) or not cadre and p.dist <= por then return x, y end
	end
end
-- carré de côté l (mètres) centré à e, n (mètres vers l'est et le nord vrais), tourné vers axe : ses quatre bords et le trait qui part de l'avion, en pixels ; proj place un point du sol à l'écran
local function vue_carte(echelle, ax, ay, nez) -- avion au centre, son avant en haut, sauf côté choisi (vue_poste)
	ax, ay, nez = ax or 0, ay or 0, nez or 0
	local ca, sa = math.cos(math.rad(cap_vrai - nez)), math.sin(math.rad(cap_vrai - nez))
	return function(e, n) return ax + (e * ca - n * sa) * echelle, ay - (e * sa + n * ca) * echelle end
end
local function vue_eventail(e, n) return point_eventail(e, n, true) end
local function carre(P, etat, e, n, l, axe, proj, borne)
	mettre(P, etat)
	for b = 1, 5 do mettre(P..b, etat ~= 0 and 1 or 0) end
	if etat == 0 then return end
	local c, s, t = math.cos(math.rad(axe)), math.sin(math.rad(axe)), {}
	local l1, l2 = borne, borne if type(borne) == "table" then l1, l2 = borne[1], borne[2] end
	local function ecrire(x, y) return borner(x, -l1, l1), borner(-y, -l2, l2) end -- y vers le haut, comme le veut TRAIT_MOBILE
	local function point(a, b) return ecrire(proj(e + a * l * c + b * l * s, n - a * l * s + b * l * c)) end -- a vers la droite de la zone, b vers le loin
	for k, q in ipairs({{-0.5, -0.5}, {0.5, -0.5}, {0.5, 0.5}, {-0.5, 0.5}}) do t[k] = {point(q[1], q[2])} end
	for k = 1, 4 do local a, b = t[k], t[k % 4 + 1] mettre(P..k.."X1", a[1]) mettre(P..k.."Y1", a[2]) mettre(P..k.."X2", b[1]) mettre(P..k.."Y2", b[2]) end
	local x, y = point(0, -0.5)
	local x0, y0 = ecrire(proj(0, 0))
	mettre(P.."5X1", x0) mettre(P.."5Y1", y0) mettre(P.."5X2", x) mettre(P.."5Y2", y)
end
local function cote(rel) -- côté regardé, compté depuis le nez
	rel = (rel + 180) % 360 - 180
	return string.format("%s %03.0f", rel < 0 and "LEFT" or "RIGHT", math.abs(rel))
end
local REFUS = {[-1] = "SURF RADAR OFF", [-2] = "BLIND ZONE", [-3] = "TOO FAR", [-4] = "TOO CLOSE"}
-- page SURFACE : cadre de la prochaine image (ce que fera R) et cadre de la dernière
local function zones(i, pg, por)
	local E, O = "EOP"..i.."_", "OPS"..i.."_"
	local fan, patch = eventail(i, pg), image_sol(i, pg) and not eventail(i, pg)
	local ax, ay, rp, nez, cadre = vue_poste(i, pg)
	local proj, borne, loin = vue_carte(rp / por / 1852, ax, ay, nez), cadre and {cadre[3], cadre[2]} or OP.r, por * 1852
	if fan then proj, borne, loin = vue_eventail, {OP.sol_l, OP.sol}, portee_eventail() elseif patch then proj, borne, loin = vers_image, OP.sol, 1e9 end
	local e, n
	if pg == 2 then
		local p = trouver(lire_param(O.."SEL"))
		if lire_param(O.."CUR") > 0.5 then e, n = vers_monde(i, lire_param(O.."CX"), lire_param(O.."CY")) elseif patch then e, n = sol_e(), sol_n() elseif p then e, n = p.X, p.Y end
	end
	local d = e and math.sqrt(e * e + n * n) or 0
	local function visible(a, b) if cadre and not fan and not patch then return SURV.dedans(cadre, proj(a, b)) end return math.sqrt(a * a + b * b) <= loin * 1.01 end
	if e and d > 1 and visible(e, n) then
		local rang, axe = borner(lire_param("ORD_SOL_L"), 1, #RADAR_IMAGE.largeurs), math.deg(math.atan2(e, n))
		if not patch then rang = taille_possible(rang, d) end -- ce que prendra V
		local l = RADAR_IMAGE.largeurs[rang]
		local etat = RADAR_IMAGE.etat(lire_param("CDE_RADAR_MISSION") > 0.5 and lire_param("ORD_RADAR_MODE") ~= 1, rang, d, axe - cap_vrai)
		carre(E.."Z", etat == 1 and 1 or 2, e, n, l * 1852, axe, proj, borne)
		mettre(E.."ZT", REFUS[etat] or string.format((patch and "NEXT " or "MAP ")..(l < 1 and "%.2f NM" or "%.1f NM"), l)) mettre(E.."ZC", cote(axe - cap_vrai))
	else carre(E.."Z", 0) end
	-- zones à fouiller : véhicules à l'arrêt que le radar du sol n'a pas fini de situer (Systems/capteurs_sol.lua)
	local x0, z0 = ici()
	for k = 1, 4 do
		local t, P = pg == 2 and not patch and lire_param(O.."SURF") ~= 2 and lire_param("ZSOL"..k.."_T") or 0, E.."RZ"..k
		local ze, zn, x, y
		if t > 0 then ze, zn = vers_vrai(lire_param("ZSOL"..k.."_X") - x0, lire_param("ZSOL"..k.."_Z") - z0) if fan then x, y = point_eventail(ze, zn) elseif visible(ze, zn) then x, y = proj(ze, zn) end end
		carre(P, x and 1 or 0, ze, zn, t * 1852, lire_param("PST_CONV"), proj, borne)
		if x then mettre(P.."X", x) mettre(P.."Y", y + (fan and 0 or t * rp / por * 0.5 + 14)) mettre(P.."T", string.format("AREA %.0f NM", t)) end
	end
	e, n = sol_e(), sol_n()
	local vu = pg == 2 and not patch and lire_param("SOL_N") > 0
	if vu then if fan then vu = point_eventail(e, n) else vu = visible(e, n) end end
	carre(E.."W", vu and 1 or 0, e, n, lire_param("SOL_L"), lire_param("SOL_AXE"), proj, borne)
end
-- écran du radar : ce qu'il montre, son nord, et les véhicules qui roulent
local function radar_du_sol()
	local vue = lire_param("SOL_PATCH") > 0.5 and 4 or borner(lire_param("ORD_SOL_MODE"), 1, 3)
	mettre("EOP_SOLVUE", vue) mettre("EOP_SOLPNM", portee_eventail() / 1852) mettre("EOP_SOLR", -math.rad(vue == 4 and haut_image() or select(3, pose()) + axe_eventail() - tour_fan()))
	mettre("EOP_SOLTOUR", -math.rad(tour_fan())) mettre("EOP_SOLDEC", tour_fan() / -90 * OP.glisse)
	-- finesse : ce que couvre un point de l'image, ou une case de l'éventail en distance
	mettre("EOP_SOLRES", vue == 4 and lire_param("SOL_L") / RADAR_IMAGE.points or portee_eventail() / RADAR_IMAGE.distances)
	-- distances écrites à la moitié et au bout de l'éventail
	local a, b = RADAR_IMAGE.sur_ecran(14, RADAR_IMAGE.pied - RADAR_IMAGE.rayon / 2 + 14, tour_fan())
	mettre("EOP_SOLDX", a) mettre("EOP_SOLDY", b) mettre("EOP_SOLDEMI", portee_eventail() / 3704)
	local montres = (vue == 2 or vue == 1 and portee_eventail() <= 40 * 1852) and lire_param("SOL_MARCHE") > 0.5
	local x0, z0 = ici()
	local ge, gn = vers_vrai(lire_param("SOL_GX") - x0, lire_param("SOL_GZ") - z0) -- d'où ils ont été vus
	for k = 1, RADAR_IMAGE.mobiles do
		local v, x, y = montres and lire_param("SOL_G"..k) or 0, nil, nil
		if v > 0 then
			local e, n = (math.floor(v / 1000) - 500) * RADAR_IMAGE.grain_mobile, (v % 1000 - 500) * RADAR_IMAGE.grain_mobile
			x, y = point_eventail(e + ge, n + gn)
		end
		mettre("EOP_G"..k, x and 1 or 0)
		if x then mettre("EOP_G"..k.."X", x) mettre("EOP_G"..k.."Y", y) end
	end
end
-- sur l'image : où est la zone par rapport à nous, et où nous sommes par rapport à la zone
local function situer()
	if lire_param("SOL_N") == 0 then return carre("EOP_SOLV", 0) end
	local e, n, l, axe = sol_e(), sol_n(), lire_param("SOL_L"), lire_param("SOL_AXE")
	local d, vers = math.sqrt(e * e + n * n), math.deg(math.atan2(e, n))
	carre("EOP_SOLV", 1, e, n, l, axe, vue_carte(OP.plan / (d + l * 0.75)), OP.plan)
	mettre("EOP_SOLB", cap360(vers + ecart)) mettre("EOP_SOLD", d / 1852) mettre("EOP_SOLC", cote(vers - cap_vrai))
	local x, y = vers_image(0, 0)
	local m = (OP.sol - 30) / math.max(math.abs(x), math.abs(y), 1)
	if m < 1 then x, y = x * m, y * m end -- hors de l'image : ramené au bord
	mettre("EOP_SOLX", x) mettre("EOP_SOLY", y) mettre("EOP_SOLN", -math.rad(cap_vrai - haut_image()))
end
-- réponse IFF d'une piste (nombres publiés par Systems/mission.lua) : texte des modes, mode 4 (0 rien, 1 valide, 2 pas de réponse, 3 mauvaise réponse, 4 notre clé manque, 5 trop loin, 6 angle mort, 7 masquée), source
local function iff(p)
	local etat, mc, m4, via = p.IFF % 10, math.floor(p.IFF / 10) % 10, math.floor(p.IFF / 100) % 10, math.floor(p.IFF / 1000)
	if etat == 0 then return "NOT ASKED YET", 0, 0 end
	if etat >= 2 and etat <= 4 then m4 = etat + 3 end
	local function mode(n, f) return n == 0 and "?" or n == 1 and "--" or string.format(f, n - 2) end
	local m1, m2, m3 = math.floor(p.M12 / 10000), p.M12 % 10000, p.M3
	if m1 + m2 + m3 + mc == 0 then return via == 1 and "MODES 1 2 3 C UNKNOWN" or "NO DATA", m4, via end
	return string.format("1:%s 2:%s 3:%s C:%s%s", mode(m1, "%02d"), mode(m2, "%04d"), mode(m3, "%04d"), ({[0] = "?", "--", "ON"})[mc], m3 == 7702 and " EMER" or etat == 5 and " IDENT" or ""), m4, via
end
local function ecran(i)
	local E, O = "EOP"..i.."_", "OPS"..i.."_"
	local avant = i == 6 -- répétiteur des pilotes : suit la portée de leur carte et montre la piste hostile la plus proche, sinon la plus proche
	local pg = avant and (OP.avant[lire_param("PAGE_BAS")] or 0) or lire_param("PAGE_OP"..i)
	if avant then mettre("PAGE_OP6", pg) end
	if pg == 0 or not avant and lire_param("ALIM_OP"..i) < 0.5 then return end
	if avant then
		local p1
		for _, p in ipairs(de_page(pg)) do if not p1 or p.id == 3 and p1.id ~= 3 then p1 = p end end
		mettre(O.."SEL", p1 and p1.NUM or 0) local e1 for _, e in ipairs(emetteurs) do if not e1 or e.etat > e1.etat then e1 = e end end mettre(O.."EMET", e1 and e1.k or 0) mettre(O.."PORTEE", lire_param("NAV_PORTEE"))
	end
	local m, por, sel = menu(i), math.max(1, lire_param(O.."PORTEE")), lire_param(O.."SEL")
	mettre(E.."AIDE", not avant and a_la_main(i) and "CAMERA BY HAND  F: LOCK  SPACE: CURSOR" or "CHANNEL KNOB: "..aide(m, pg)) mettre(E.."DEMI", por / 2)
	local c = avant and 0 or lire_param("CHRONO_OP"..i)
	mettre(E.."CHRONO", string.format("%02d:%02d:%02d", math.floor(c / 3600) % 100, math.floor(c / 60) % 60, c % 60))
	mettre(E.."DIT", H[O.."MSG"]:get() ~= "---" and 1 or 0)
	local image = not avant and image_sol(i, pg)
	mettre(E.."PAN", image and 4 or pg == 4 and 3 or pg == 3 and 2 or 1) -- panneau de droite : 1 piste, 2 écoute, 3 caméra, 4 radar du sol (aussi dans Systems/ecran_clic.lua)
	-- milieu de l'image du radar, compté depuis celui de la carte : tout ce qui se dessine dessus est décalé d'autant
	local ox, oy = 0, 0
	if image then ox, oy = (eventail(i, pg) and OP.eventail_x or OP.carre_x) - OP.cx, OP.sol_y - OP.cy end
	mettre(E.."CHEVRON", (pg == 4 and not avant or image) and 1 or 0) mettre(E.."IMAGE", image and 1 or 0)
	mettre(E.."ROSE", pg ~= 4 and not image and 1 or 0) mettre(E.."CARTE", pg ~= 4 and (pg ~= 3 or not avant) and not image and 1 or 0) -- pièces communes à plusieurs pages, dessinées une seule fois
	-- symboles : chaque couleur a ses places, les plus proches d'abord
	local montrees = pg == 3 and avant and {} or de_page(not avant and pg == 3 and 1 or pg, not avant and i) -- page ESM d'un poste : les pistes de SURV restent sur la carte
	-- place de l'avion et sens de la carte, pour le fond et la rose
	local ax, ay, rp, nez, cadre = vue_poste(i, pg)
	mettre(E.."VUE", cadre and 1 or 0) mettre(E.."AX", ax) mettre(E.."AY", ay) mettre(E.."NEZ", -math.rad(nez)) mettre(E.."ECH", por * OP.r / rp)
	mettre(E.."FOND", ((cadre and OP.surv.fonds or OP.fonds)[lire_param(O.."FOND")] or 0) * (1 - 0.93 * lire_param("MB_NUIT")))
	local surv, poses = cadre and not avant, {}
	-- points marqués
	local camera = pg == 4 and not avant
	if camera then POINTS_CAMERA.montrer(i) end -- route et marques dans l'image
	for k = 1, camera and 0 or OP.marques do
		local e, n, x, y
		if pg ~= 4 and (pg ~= 3 or not avant) then e, n = marque(k) end
		if e then x, y = placer(en_piste(e, n), pg, por, avant, not avant and i) end
		mettre(E.."M"..k, x and 1 or 0)
		if x then mettre(E.."M"..k.."X", x + ox) mettre(E.."M"..k.."Y", y + oy) end
	end
	-- point du sol que regarde la caméra
	local tx, ty
	if pg ~= 4 and not avant and lire_param("TUR_VU") > 0.5 and lire_param("TUR_MODE") > 1.5 then
		local x0, z0 = ici()
		local e, n = vers_vrai(lire_param("TUR_GX") - x0, lire_param("TUR_GZ") - z0)
		tx, ty = placer(en_piste(e, n), pg, por, avant, i)
	end
	if not avant then
		mettre(E.."CAM", pg ~= 4 and lire_param("OPS"..i.."_VUE") > 0.5 and (a_la_main(i) and 2 or 1) or 0)
		-- à qui est la caméra : 1 gris, 2 vert, 3 ambre
		local n, veut, rang = lire_param("ORD_CAM"), 0, 1e9
		for q = 1, 5 do local r = lire_param("OPS"..q.."_ATT") if r > 0 and r < rang then veut, rang = q, r end end
		local attend = lire_param("OPS"..i.."_ATT") > 0
		mettre(E.."CAMS", (n == i and veut > 0 or attend) and 3 or n == i and 2 or 1)
		mettre(E.."CAMT", n == i and (veut > 0 and "STN "..veut.." ASKS" or "CAM: YOU") or attend and "WAIT STN "..n or n > 0 and "CAM: STN "..n or "CAM: FREE")
	end
	mettre(E.."T", tx and 1 or 0)
	if tx then mettre(E.."TX", tx + ox) mettre(E.."TY", ty + oy) end
	if not avant then mettre(E.."BANDE", lire_param(O.."BAND") > 0.5 and 1 or 0) end
	local pris, base, caches, sx, sy = {}, {0}, 0, nil, nil
	local nommees = 0 -- pistes nommées par un opérateur : le nom sous le symbole
	for id = 1, 4 do pris[id] = 0 base[id + 1] = base[id] + OP.places[id] end
	for _, p in ipairs(montrees) do
		local x, y = placer(p, pg, por, avant, not avant and i)
		-- cible suivie et déjà sous la croix : pas de repère par-dessus l'image
		if x and pg == 4 and not avant and p.NUM == lire_param("ORD_TUR_PISTE") and math.abs(p.rel - lire_param("TUR_AZ_FIN")) < 1 then x = nil end
		if x then
			if p.NUM == sel then sx, sy = x, y end
			if pris[p.id] < OP.places[p.id] then
				pris[p.id] = pris[p.id] + 1
				local S = E.."S"..(base[p.id] + pris[p.id])
				mettre(S, borner(p.CAT, 1, 3)) mettre(S.."X", x + ox) mettre(S.."Y", y + oy) mettre(S.."N", p.NUM)
				if surv then poses[#poses + 1] = {S = S, p = p, x = x, y = y} end
				if p.nommee and nommees < OP.noms then nommees = nommees + 1 local J = E.."J"..nommees mettre(J, 1) mettre(J.."X", x + ox) mettre(J.."Y", y + oy) mettre(J.."T", p.nom) end
				local l = pg ~= 4 and not image and p.VIT >= 3 and borner(p.VIT / 30 / por * rp, 12, 70) or 0 -- chemin fait en deux minutes
				mettre(S.."V", l > 0 and 1 or 0)
				if l > 0 then local a = math.rad(p.RTE - cap_vrai + nez) mettre(S.."VX2", l * math.sin(a)) mettre(S.."VY2", l * math.cos(a)) end
			else caches = caches + 1 end
		end
	end
	for k = nommees + 1, OP.noms do mettre(E.."J"..k, 0) end
	if pg == 2 and lire_param(O.."SURF") > 1 then caches = caches + #de_page(pg) - #montrees elseif surv and pg == 1 then caches = caches + #pistes - #montrees end -- l'autre sorte (SURF), ou celles que le poste cache : comptées, pas dessinées
	for id = 1, 4 do for k = pris[id] + 1, OP.places[id] do mettre(E.."S"..(base[id] + k), 0) mettre(E.."S"..(base[id] + k).."V", 0) end end
	local ecoute = pg == 3 or surv and lire_param(O.."ECOU") > 0.5 -- couche ESM, sur toutes les cartes des postes
	if not avant then mettre(E.."EC", ecoute and cadre and 1 or 0) CLIC.sites[i] = {} end
	if surv and not ecoute then SURV.esm(i, {}, {}) end -- les menaces, elles, se voient toujours
	if ecoute then
		local places = CARTE_SITES.montrer(E, por, lire_param(O.."EMET"), emetteurs, cap_vrai - nez, rp, mettre, surv and {ax, ay, cadre})
		local situes = {} for k, q in pairs(places) do situes[k] = q end
		if surv then SURV.esm(i, emetteurs, places) end
		CLIC.sites[i] = places
		mettre(E.."QE", 0)
		for k = 1, surv and 0 or 12 do mettre(E.."K"..k, 0) end
		for _, e in ipairs(emetteurs) do
			local s = places[e.k] -- situé et dans la carte : à sa place ; sinon au bord, dans sa direction
			if not s and not surv then mettre(E.."K"..e.k, e.etat) end
			if pg == 3 and e.k == lire_param(O.."EMET") then
				if surv then sx, sy = s and s[1], s and s[2] else sx, sy = s and s[1] or lire_param("EOP_E"..e.k.."X"), s and s[2] or lire_param("EOP_E"..e.k.."Y") end
				if surv then
					local site = CARTE_SITES.de(e.k)
					local d = site and site.dist or e.dist
					local rel = site and site.e and math.deg(math.atan2(site.e, site.n)) - cap_vrai or e.rel
					if situes[e.k] and d then poses.cible = {x = sx, y = sy, rel = rel, dist = d, id = 0} end
					mettre(E.."QE", e.etat) mettre(E.."QBR", cap360(rel + cap_vrai + ecart)) mettre(E.."QNM", d and d > 0 and d or -1)
				end
			end
		end
	end
	mettre(E.."SELV", sx and 1 or 0)
	if sx then mettre(E.."SELX", sx + ox) mettre(E.."SELY", sy + oy) end
	local cur = not avant and pg ~= 4 and lire_param(O.."CUR") > 0.5
	mettre(E.."CUR", cur and 1 or 0)
	if cur then
		local x, y = lire_param(O.."CX"), lire_param(O.."CY")
		mettre(E.."CX", x + ox) mettre(E.."CY", y + oy)
		local e, n = vers_monde(i, x, y)
		local d = math.sqrt(e * e + n * n) / 1852
		if eventail(i, pg) then
			local fe, fn, c = pose()
			local rel = (math.deg(math.atan2(e - fe, n - fn)) - c + 180) % 360 - 180
			d = math.sqrt((e - fe) ^ 2 + (n - fn) ^ 2) / 1852
			mettre(E.."CURT", string.format("AZ %03.0f%s  R %.1f", math.abs(rel), rel < 0 and "L" or "R", d))
		else mettre(E.."CURT", string.format(image and "CUR %03d/%5.1f" or "CUR %03d/%3.0f", cap360(math.deg(math.atan2(e, n)) + ecart), d)) end
	end
	if not avant then
		zones(i, pg, por)
		if pg ~= 4 then
			if image then CLIC.calculer(i, pg)
			else
				local proj, x0, z0 = vue_carte(rp / por / 1852, ax, ay, nez), ici()
				DESSINS.carte(i, lire_param(O.."DZ") < 0.5 and function(x, z) local a, b = proj(vers_vrai(x - x0, z - z0)) return a, -b end, cadre and {-cadre[1], -cadre[2], cadre[3], cadre[2]} or OP.r, x0 + (cadre and ay * por * 1852 / rp or 0), z0 - (cadre and ax * por * 1852 / rp or 0), por * 1852 * (cadre and 2.2 or 1)) -- milieu de ce qui est montré
				CLIC.calculer(i, pg, vue_carte(rp / por / 1852, ax, ay, nez), function(x, y) if cadre then return SURV.dedans(cadre, x, y) end return x * x + y * y <= OP.r * OP.r end)
			end
		else CLIC.calculer(i, pg) end
		if image or pg == 4 then DESSINS.carte(i) end
	end
	if surv then SURV.montrer(i, poses, poses.cible) end
	mettre(E.."NB", pg == 3 and #emetteurs or #montrees) mettre(E.."CACHES", caches) if not avant then mettre(E.."PIS", #montrees) end
	-- piste choisie
	local p = trouver(sel)
	mettre(E.."D", p and p.id or 0)
	if p then
		mettre(E.."DNUM", p.NUM) mettre(E.."DNOM", p.nom) mettre(E.."DBRG", cap360(p.rel + cap_vrai + ecart)) mettre(E.."DDIST", p.dist) mettre(E.."DALT", altitude(p))
		mettre(E.."DVIT", p.VIT) mettre(E.."DRTE", cap360(p.RTE + ecart)) mettre(E.."DAGE", math.floor(p.AGE)) mettre(E.."DSRC", source(p.SRC))
		local modes, m4, via = iff(p)
		mettre(E.."DIFF", modes) mettre(E.."DM4", m4) mettre(E.."DVIA", via)
	end
	-- liste : pistes de la page, ou émetteurs ; elle défile avec le choix
	local l, cle, choix = pg == 3 and emetteurs or montrees, pg == 3 and "k" or "NUM", pg == 3 and lire_param(O.."EMET") or sel
	local rang = 0
	for q, x in ipairs(l) do if x[cle] == choix then rang = q end end
	local lignes = avant and OP.lignes_avant or (pg == 3 or not surv) and OP.lignes_etroites or CLIC.actif(i) and OP.lignes_surv_braa or OP.lignes_surv -- le bloc BRAA prend le bas de la liste
	local debut = borner(rang - math.floor(lignes / 2), 0, math.max(0, #l - lignes))
	mettre(E.."RANG", rang > 0 and rang - debut or 0)
	mettre(E.."LISTE", #l == 0 and "NONE" or string.format(caches > 0 and "%d TO %d OF %d  +%d HIDDEN" or "%d TO %d OF %d", debut + 1, math.min(debut + lignes, #l), #l, caches))
	for r = 1, OP.lignes_avant do
		local x, L = r <= lignes and l[debut + r] or nil, E.."L"..r
		mettre(L, not x and 0 or pg == 3 and ({4, 1, 3})[x.etat] or x.id)
		if x then
			mettre(L.."N", x[cle]) mettre(L.."NOM", pg == 3 and (x.nom:sub(1, 8):gsub("%s+$", "")) or x.nom)   -- emetteurs : le relevement est plus large
			if not avant then mettre(L.."TIT", pg == 3 and x.nom:sub(1, 9) or (x.nom == "UNK" or x.nom == "---") and "TRK "..x.NUM or x.nom:sub(1, 9)) end
			mettre(L.."POS", pg == 3 and x.dist <= 0 and string.format("%03d/ --", cap360(x.rel + cap_vrai + ecart)) or string.format("%03d/%3.0f", cap360(x.rel + cap_vrai + ecart), x.dist))
			mettre(L.."FIN", pg == 3 and (avant and {"SEARCH", "TRACK", "LAUNCH"} or {"SRCH", "TRK", "FIRE"})[x.etat] or x.CAT == 1 and altitude(x) or string.format("%.0f KT", x.VIT))
		end
	end
	-- route de l'avion : reprise de la carte des pilotes, ramenée à la portée du poste
	local ech, cn, sn = lire_param("NAV_PORTEE") / CARTE.rayon / por * rp, math.cos(math.rad(nez)), math.sin(math.rad(nez))
	for k = 1, (camera or surv) and 0 or OP.points do
		local vu = lire_param("NAV_PT"..k)
		local x, y = (lire_param("NAV_PT_X"..k) - CARTE.x) * ech, -(lire_param("NAV_PT_Y"..k) - CARTE.y) * ech
		x, y = ax + x * cn - y * sn, ay + x * sn + y * cn
		if x * x + y * y > OP.r * OP.r then vu = 0 end
		mettre(E.."R"..k, vu)
		if vu > 0 then mettre(E.."R"..k.."X", x) mettre(E.."R"..k.."Y", y) end
	end
	if avant then return end
	-- audio
	for k, q in ipairs(OP.volumes) do mettre(E.."VOL"..k, math.floor(lire("OP"..i.."_"..q[1]) * 100 + 0.5)) end
	for k, q in ipairs(OP.lumieres) do mettre(E.."LUM"..k, math.floor(lire("OP"..i.."_"..q[1]) * 100 + 0.5)) end
	mettre(E.."RAD", lire_param("CDE_RADAR_MISSION") > 0.5 and lire_param("ORD_RADAR_MODE") or 0) -- radar principal : 0 coupé, sinon son mode
	mettre(E.."MASQUE", lire_param("S_CAB_ALT") >= 10000 and lire("OP"..i.."_OXYGENE") < 0.05 and 1 or 0)
	mettre(E.."OXY", math.floor(lire("OP"..i.."_OXYGENE") * 10 + 0.5))
	local mode = 1
	for k, q in ipairs({"_AUD_VEILLE", "_AUD_ECOUTE", "_AUD_EMISSION"}) do if lire("OP"..i..q) > 0.5 then mode = k end end
	mettre(E.."MODE", mode)
	-- niveau entendu : casque x radio, seulement si une radio est écoutée et que le poste n'est pas en veille
	local ecoute = false
	for _, q in ipairs(OP.radios) do if lire("OP"..i.."_"..q[1]) > 0.5 then ecoute = true end end
	mettre(E.."NIVEAU", mode > 1 and ecoute and math.floor(lire("OP"..i.."_AUD_VOL") * lire("OP"..i.."_RAD_VOL") * 100 + 0.5) or 0)
	local function choix(q) for k = 1, 4 do if lire("OP"..q.."_INT_L"..k) > 0.5 then return k end end return 3 end -- 1 cabine arrière, 2 poste de pilotage, 3 tout l'avion, 4 coupé
	local ligne = choix(i)
	mettre(E.."LIGNE", ligne)
	local avec, parle = {}, nil
	-- qui m'entend : les autres joueurs, casque sur la tête, à qui je parle ; qui parle : ceux que j'entends (PARLE : 1 à 5, 6 pilote, 7 copilote)
	local moi = get_player_crew_index and get_player_crew_index() or 0
	for p, n in ipairs({"G", "D", "A1", "A2", "A3", "A4", "A5"}) do
		local q = p - 2 -- poste arrière, ou 0 et moins : pilotes
		if q ~= i and (p - 1 == moi or lire_param("MB_PILOTE_"..n) > 0.5) and lire("CASQUE_"..n:gsub("A", "OP")) > 0.5 then
			local k = q > 0 and choix(q) or lire("LAT_"..n.."_INTERCOM") > 0.5 and 2 or 3
			if ligne ~= 4 and k ~= 4 and (ligne == 3 or ligne == 1 and q > 0 or ligne == 2 and (q <= 0 or k == 2)) then avec[#avec + 1] = q > 0 and q or ({"P", "C"})[p] end
			if ligne ~= 4 and (k == 3 or k == 1 or k == 2 and ligne == 2) and lire_param("TETE_"..n.."_PARLE") > 0.5 then parle = parle or q > 0 and q or p + 5 end
		end
	end
	mettre(E.."AVEC", ligne == 4 and "INTERCOM OFF" or #avec > 0 and "HEARD BY "..table.concat(avec, " ") or "NO ONE LISTENING")
	mettre(E.."PARLE", parle or 0)
end
local function communs()
	for k = 1, 12 do mettre("EOP_E"..k, 0) end
	for _, e in ipairs(emetteurs) do
		local E = "EOP_E"..e.k
		mettre(E, e.etat) mettre(E.."R", -math.rad(e.rel)) mettre(E.."NOM", e.nom)
		local r, a = OP.r * (0.92 - 0.2 * e.force), math.rad(e.rel) -- au bord : on n'a que sa direction
		mettre(E.."X", r * math.sin(a)) mettre(E.."Y", -r * math.cos(a))
	end
	-- menaces (Systems/contre_mesures.lua) : un missile se rapproche du centre avec sa distance ; les autres restent au bord
	for k = 1, 6 do
		local M, E = "CM_M"..k.."_", "EOP_M"..k
		local n, a, d = lire_param(M.."ETAT"), math.rad(lire_param(M.."REL")), lire_param(M.."DIST")
		mettre(E, n)
		if n > 0 then
			local r = n == 3 and OP.r * borner(0.22 + 0.55 * d / 8, 0.22, 0.77) or OP.r * 0.6
			mettre(E.."R", -a) mettre(E.."X", r * math.sin(a)) mettre(E.."Y", -r * math.cos(a))
			local nom = texte(H[M.."NOM"]:get(), 8)
			mettre(E.."T", d > 0 and string.format("%s %.1f NM", nom, d) or nom)
			local seul = 1 -- une menace plus pressante dans la même direction : son étiquette suffit
			for j = 1, k - 1 do if lire_param("CM_M"..j.."_ETAT") > 0 and math.abs((lire_param("CM_M"..j.."_REL") - lire_param(M.."REL") + 180) % 360 - 180) < 15 then seul = 0 end end
			mettre(E.."V", seul)
		end
	end
	mettre("EOP_CLI", (get_absolute_model_time() * 2) % 1 < 0.6 and 1 or 0)
	mettre("EOP_SOLL", lire_param("SOL_L") / 1852) radar_du_sol()
	situer()
	mettre("EOP_TURR", -math.rad(lire_param("TUR_AZ")))
	mettre("EOP_TURLAT", texte(H.TUR_LAT:get(), 14)) mettre("EOP_TURLON", texte(H.TUR_LON:get(), 14))
end

-- valeurs de départ, avant le premier dessin
for i = 1, 6 do
	for k, v in pairs({PORTEE = OP.portee_depart, SEL = 0, ATT = 0, VUE = 0, EMET = 0, MENU = 3, ACTION = 1, SOL = 0, CUR = 0, CX = 0, CY = -60, RADIO = 1, EMIS = 1, SURF = 1, FOND = i < 6 and 2 or 1, MSG = "---"}) do h("OPS"..i.."_"..k):set(v) end
	for _, k in ipairs({"AIDE", "DNOM", "DALT", "DSRC", "DIFF", "AVEC", "CURT", "ZT", "ZC", "LISTE"}) do mettre("EOP"..i.."_"..k, "---") end
	mettre("EOP"..i.."_CHRONO", "00:00:00") mettre("EOP"..i.."_CAMT", "CAM: FREE")
	for r = 1, OP.lignes_avant do for _, k in ipairs({"NOM", "POS", "FIN"}) do mettre("EOP"..i.."_L"..r..k, "---") end end
end
for i = 1, 6 do for k = 1, 4 do mettre("EOP"..i.."_RZ"..k.."T", "---") end for k = 1, OP.noms do mettre("EOP"..i.."_J"..k.."T", "---") end for k = 1, OP.points do mettre("EOP"..i.."_RT"..k, "---") end end
for k = 1, 12 do mettre("EOP_E"..k.."NOM", "---") if k == 1 then CARTE_SITES.depart(mettre) end if k <= 6 then mettre("EOP_M"..k, 0) mettre("EOP_M"..k.."T", "---") end end
mettre("EOP_SOLC", "---") mettre("EOP_TURLAT", "---") mettre("EOP_TURLON", "---")
SURV.depart()
h("ALERTE_OP"):set(0) h("PAGE_OP6"):set(0)
h("ORD_RADAR_MODE"):set(3) h("ORD_SOL_L"):set(RADAR_IMAGE.largeur_depart)
h("ORD_LAS_CODE"):set(1688) h("ORD_LAS_ARME"):set(0) h("ORD_LAS_TIR"):set(0)
h("ORD_SOL_MODE"):set(1) h("ORD_SOL_P"):set(RADAR_IMAGE.portee_depart) h("ORD_SOL_AXE"):set(1) h("ORD_SOL_W"):set(1) h("ORD_SOL_AZ"):set(0) h("SOL_PATCH"):set(0) h("ORD_SOL_ORI"):set(1) h("ORD_SOL_FRZ"):set(0)
for k = 1, OP.marques do for _, c in ipairs({"", "_X", "_Z"}) do h("MRQ"..k..c):set(0) end end
for _, c in ipairs({"ON", "X", "Z"}) do h("BULL_"..c):set(0) end
local heure = (get_absolute_model_time() / 3600) % 24
local nuit = heure >= 21 or heure < 5 -- départ de nuit : infrarouge d'office
h("TUR_VOIE"):set(nuit and 2 or 1) h("TUR_PIP"):set(0)
for k in ipairs(CAMERA_BOULE.images) do IMAGE.voies[k] = {0, CAMERA_BOULE.contraste_depart} end -- lumière 0 : AUTO, la nuit s'ajoute dans Systems/boule.lua
IMAGE.regler(unpack(IMAGE.voies[nuit and 2 or 1]))
for _, k in ipairs({"ORD_TUR_AZ", "ORD_TUR_SITE", "ORD_TUR_ZOOM", "ORD_TUR_ZOOMER", "ORD_TUR_PISTE", "ORD_TUR_POINT", "ORD_TUR_PX", "ORD_TUR_PY", "ORD_TUR_VERROU", "ORD_CAM", "ORD_TUR_SUIVI", "ORD_TUR_MAIN", "ORD_TUR_LARGE", "ORD_SOL", "ORD_SOL_PX", "ORD_SOL_PY", "ORD_IFF", "ORD_IFF_PISTE", "ORD_IFF_SECT", "ORD_IFF_AZ", "ORD_IFF_DEMI", "ORD_IFF_COUPE", "IFF_S_REP", "IFF_S_N", "IFF_S_AMIS", "ORD_ID", "ORD_ID_N", "ORD_ID_PISTE"}) do h(k):set(0) end

function apres_depart() for i = 1, 5 do geste("OP"..i.."_RAD_DATA", 1) end end -- molette sur les pistes dès le départ
dofile(LockOn_Options.script_path.."Systems/commun.lua")
for id, c in pairs(COMMANDES) do
	if c.systeme == SYSTEME and c.typ then
		c.id = id
		if not liste[c.nom] then liste[c.nom] = c end
		if c.groupe then groupes[c.groupe] = groupes[c.groupe] or {}; table.insert(groupes[c.groupe], c) end
	end
end

-- L'affichage et l'alerte tournent à toutes les places, même invitées.
-- Le poste où l'on est assis est redessiné à chaque pas (40 fois par seconde) ; les autres à tour de rôle (4 fois par seconde).
local depart_commun, maj_commun = post_initialize, update
local sirene, alerte_vue, tour, impair = nil, 0, 0, false
make_default_activity(RADAR_IMAGE.pas)
function post_initialize()
	depart_commun()
	pcall(function() sirene = create_sound_host("COCKPIT", "2D", 0, 0, 0):create_sound("GlobalEye_FR/carillon_rouge") end)
end
function update()
	impair = not impair
	if impair then maj_commun() end
	local assis = get_player_crew_index() - 1
	local au_poste = assis >= 1 and assis <= 5
	dessiner_sol(RADAR_IMAGE.pas, au_poste)
	tour = tour % 10 + 1
	if tour % 5 == 1 then recevoir() else deriver() end
	SURV.temps(RADAR_IMAGE.pas, pistes)
	if au_poste then communs() ecran(assis) elseif tour == 1 then communs() end
	if tour % 2 == 0 and tour / 2 ~= assis then ecran(tour / 2) end
	if tour == 5 then ecran(6) end
	DESSINS.maj(RADAR_IMAGE.pas)
	if assis < 1 and impair and capteurs then -- carte de navigation des pilotes : mêmes repères que Systems/navigation.lua
		if not CARTE then dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua") end
		local x0, _, z0 = capteurs.getSelfCoordinates()
		local a, loin = -capteurs.getHeading(), math.max(1, lire_param("NAV_PORTEE")) * 1852
		local c, s, e = math.cos(a), math.sin(a), CARTE.rayon / loin
		DESSINS.carte(7, lire_param("PAGE_BAS") < 0.5 and function(x, z) x, z = x - x0, z - z0 return (z * c - x * s) * e, (x * c + z * s) * e end, {CARTE.x1 - CARTE.x, CARTE.y1 - CARTE.y, CARTE.x2 - CARTE.x, CARTE.y2 - CARTE.y - 0.010}, x0, z0, loin * 1.7)
	end
	local a = lire_param("ALERTE_OP")
	if a ~= alerte_vue then
		alerte_vue = a
		if a > 0 then
			print_message_to_user("ALERTE GÉNÉRALE : poste opérateur "..a, 10)
			-- la molette SONNERIE du poste occupé coupe le carillon ; les pilotes l'entendent toujours
			local place = get_player_crew_index() - 1
			if sirene and (place < 1 or lire("OP"..math.min(place, 5).."_INT_SONNERIE") > 0.02) then pcall(function() sirene:play_once() end) end
		end
	end
end
