-- Briques de dessin communes à tous les écrans.
-- On dessine comme sur les maquettes : en pixels, zéro en haut à gauche, y vers le bas. LARGEUR px = largeur de la dalle (DALLE_L mètres).
-- Les formes de même couleur qui se suivent sont réunies en une seule pièce : le jeu a beaucoup moins d'objets à dessiner.
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
-- viseur (HUD) : un pixel = un milliradian, zéro au centre, dessin vu à l'infini (il reste posé sur le monde quand la tête bouge)
if HUD then SetScale(MILLYRADIANS) else SetCustomScale(1.0) end -- sinon : mètres
K = HUD and 1 or DALLE_L / LARGEUR
HAUTEUR_PX = DALLE_H / K -- hauteur du dessin, en pixels
-- écrans 1 à 3 : image réduite autour du centre, pour que le cadre ne mange pas les bords
local REDUIT = not HUD and ECRAN:find("^ECRAN_[1-3]$") and dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua").REDUIT or 1
K = K * REDUIT
local MX, MY = DALLE_L / 2 * REDUIT, DALLE_H / 2 * REDUIT
-- DEMI : page serrée dans une moitié d'écran. {x = bord gauche en pixels de la dalle, e = réduction du dessin}
local BORD = DEMI and DEMI.x * K or 0
if DEMI then K = K * DEMI.e end
local DECX, DECY = 0, 0 -- DECALER : déplace ce qui est posé directement sur la dalle
local MOUV = HUD and 1 / 3000 or 1 -- viseur : gain mesuré en jeu avec une mire (100 demandés = 300 vus avec 1/1000)
local HAUTEUR = HAUTEUR_PX
HUD = HUD or false
local TEINTES = {fond = {5, 9, 13}, pan = {12, 21, 28}, pan2 = {23, 39, 51}, trait = {58, 80, 95}, inactif = {112, 132, 146}, gris = {154, 169, 180}, blanc = {240, 244, 246}, vert = {65, 227, 116},
	cyan = {65, 205, 245}, mag = {242, 112, 232}, ambre = {255, 178, 46}, rouge = {255, 74, 61}, ciel = {37, 115, 196}, terre = {116, 72, 31}, noir = {0, 0, 0}, choix = {31, 86, 115},
	piste = {85, 96, 106}, vtf = {18, 61, 36}, rgf = {74, 20, 16}, ruban = {11, 24, 34}, jaune = {255, 225, 90}, bleu = {92, 200, 255}, voile = {0, 0, 0, 70}, eclat = {255, 253, 245}, halo = {255, 253, 245, 120}, eclat_v = {150, 255, 160}, halo_v = {150, 255, 160, 120},
	svs_ciel = {8, 84, 238}, svs_1 = {56, 122, 50}, svs_2 = {54, 94, 46}, svs_3 = {48, 74, 44}, svs_4 = {42, 60, 42}, svs_mont = {104, 108, 62}, vitre = {4, 12, 52, 165}, plaque = {6, 14, 40, 242}, sol_uni = {92, 78, 50}, svs_mer = {8, 10, 12}, bandeau = {18, 46, 150},
	relief_1 = {226, 44, 32}, relief_2 = {240, 132, 26}, relief_3 = {226, 204, 44}, relief_4 = {58, 146, 60}, relief_5 = {40, 72, 46}, relief_ciel = {10, 34, 84}, relief_ciel1 = {16, 48, 108}, relief_ciel2 = {24, 64, 130}, relief_ciel3 = {36, 82, 150}, relief_ciel4 = {54, 102, 166}, relief_ciel5 = {78, 124, 180}}
COTE_VTH = HUD and ECRAN:find("_D$") and "_D" or "" -- viseur du copilote : ses propres réglages
if HUD then TEINTES.vert = {50, 255, 116, 255} end
local M, F, COUL = {}, {}, {}
for k, c in pairs(TEINTES) do
	local v = {}
	for i = 1, 3 do v[i] = math.floor(255 * (c[i] / 255) ^ 2.2 + 0.5) end -- le jeu éclaircit les teintes : on les donne assombries d'autant
	v[4] = c[4] or 255
	COUL[k] = v
	M[k] = MakeMaterial("arcade.tga", v)
end
-- viseur : notre police fine (outils/vth/police.mjs) ; celle du jeu n'a que 13 x 20 points par lettre, elle bave sur la glace
if HUD then fontdescription = fontdescription or {} fontdescription["font_vth"] = dofile(LockOn_Options.script_path.."Ecrans/police_vth.lua") end
local function police(k) F[k] = F[k] or MakeFont(HUD and fontdescription["font_vth"] or {used_DXUnicodeFontData = "font_cockpit_usa"}, COUL[k]) return F[k] end
local n, NIVEAU, CONDITIONS, GROUPE, ATTENTE = 0, 8, VUE and {VUE} or {}, nil, nil -- VUE : condition de toute la page quand un écran en a plusieurs (commun_page.lua)
local PREFIXE = ECRAN..(VUE and "_V"..VUE.n or "").."_"

-- Conditions d'affichage en cours (page choisie, option…) : ajoutées à chaque élément. {nom, mini, maxi}
local function finir(e, o)
	n = n + 1
	e.name = o.nom or (PREFIXE..n)
	e.h_clip_relation = o.decoupe or h_clip_relations.COMPARE
	e.level = NIVEAU
	e.use_mipfilter = not o.net -- la police du viseur a ses propres tailles réduites, dessinées une à une
	e.additive_alpha = false
	e.collimated = HUD
	local g = o.dans or GROUPE
	if g then e.parent_element = g.name end
	local x, y = o.x or 0, o.y or 0
	if g or HUD then e.init_pos = {x * K, -y * K, 0} else e.init_pos = {(x + DECX) * K + BORD - MX, MY - (y + DECY) * K, 0} end
	if o.rot then e.init_rot = {o.rot, 0, 0} end
	local p, c = {}, {}
	for _, v in ipairs(o.p or {}) do p[#p + 1] = v end
	for _, v in ipairs(o.c or {}) do c[#c + 1] = v end
	for _, liste in ipairs({CONDITIONS, o.si or {}}) do
		for _, q in ipairs(liste) do
			p[#p + 1] = q[1]
			c[#c + 1] = {"parameter_in_range", #p - 1, q[2], q[3]}
		end
	end
	if HUD and not o.decoupe and not o.plein then p[#p + 1] = "ECLAT_VTH"..COTE_VTH c[#c + 1] = {"opacity_using_parameter", #p - 1} end -- éclat réglé sur la lumière du jour (Systems/eclairage.lua)
	if #p > 0 then e.element_params = p end
	if #c > 0 then e.controllers = c end
	Add(e)
	return e
end
function vider()
	if not ATTENTE then return end
	local a = ATTENTE
	ATTENTE = nil
	local e = CreateElement "ceMeshPoly"
	e.primitivetype = "triangles"
	e.material = M[a.coul]
	e.vertices = a.v
	e.indices = a.i
	finir(e, a.o)
end
-- éléments à part (texte, ligne mobile, groupe) : on pose d'abord les formes en attente, l'ordre de dessin est gardé
function poser(e, o) vider() return finir(e, o or {}) end
-- pose en mètres depuis le coin haut gauche, y vers le haut, comme le veut carte_fond.lua
function poser_metres(e, x, y, dans, p, c) vider() return finir(e, {x = x / K, y = -y / K, dans = dans, p = p, c = c}) end
-- Pour chaque appel : polygone convexe, points {x, y} en pixels
local function memes(a, b)
	if a == b then return true end
	if not a or not b or #a ~= #b then return false end
	for i = 1, #a do for j = 1, 3 do if a[i][j] ~= b[i][j] then return false end end end
	return true
end
local VIDE = {}
function POLY(coul, points, o)
	o = o or VIDE
	if not (ATTENTE and ATTENTE.coul == coul and ATTENTE.o.dans == o.dans and not o.p and not ATTENTE.o.p and memes(ATTENTE.o.si, o.si) and #ATTENTE.v < 1500) then
		vider()
		ATTENTE = {coul = coul, v = {}, i = {}, o = {dans = o.dans, p = o.p, c = o.c, si = o.si, decoupe = o.decoupe, nom = o.nom}}
	end
	local v, i, b = ATTENTE.v, ATTENTE.i, #ATTENTE.v
	for _, q in ipairs(points) do v[#v + 1] = {q[1] * K, -q[2] * K} end
	for k = 1, #points - 2 do i[#i + 1] = b i[#i + 1] = b + k i[#i + 1] = b + k + 1 end
	if o.p then vider() end
end
function RECT(coul, x, y, w, h, o)
	if HUD and coul == "vert" then -- viseur : traits un peu épaissis pour tenir sur un ciel clair, sans bouger leur milieu
		if w <= 2 then x, w = x - w * 0.075, w * 1.15 end
		if h <= 2 then y, h = y - h * 0.075, h * 1.15 end
	end
	POLY(coul, {{x, y}, {x + w, y}, {x + w, y + h}, {x, y + h}}, o)
end
function TRAIT(coul, x1, y1, x2, y2, e, o)
	local dx, dy = x2 - x1, y2 - y1
	local d = math.sqrt(dx * dx + dy * dy)
	if d == 0 then return end
	local a, b = -dy / d * (e or 3) / 2, dx / d * (e or 3) / 2
	POLY(coul, {{x1 + a, y1 + b}, {x2 + a, y2 + b}, {x2 - a, y2 - b}, {x1 - a, y1 - b}}, o)
end
function LIGNES(coul, points, e, ferme, o) -- ligne brisée
	local m = #points
	for i = 1, ferme and m or m - 1 do local a, b = points[i], points[i % m + 1] TRAIT(coul, a[1], a[2], b[1], b[2], e, o) end
end
function CADRE(coul, x, y, w, h, e, o)
	e = e or 2
	RECT(coul, x, y, w, e, o) RECT(coul, x, y + h - e, w, e, o) RECT(coul, x, y, e, h, o) RECT(coul, x + w - e, y, e, h, o)
end
function BOITE(fond, bord, x, y, w, h, e, o) RECT(fond, x, y, w, h, o) CADRE(bord, x, y, w, h, e, o) end
-- arc : angles en degrés, 0 = haut, sens des aiguilles d'une montre
function POL(x, y, r, a) a = math.rad(a - 90) return x + r * math.cos(a), y + r * math.sin(a) end
function ARC(coul, x, y, r, a0, a1, e, o)
	local m = math.max(2, math.ceil(math.abs(a1 - a0) / 6))
	e = (e or 3) / 2
	for i = 0, m - 1 do
		local a, b = a0 + (a1 - a0) * i / m, a0 + (a1 - a0) * (i + 1) / m
		local x1, y1 = POL(x, y, r + e, a) local x2, y2 = POL(x, y, r + e, b)
		local x3, y3 = POL(x, y, r - e, b) local x4, y4 = POL(x, y, r - e, a)
		POLY(coul, {{x1, y1}, {x2, y2}, {x3, y3}, {x4, y4}}, o)
	end
end
function CERCLE(coul, x, y, r, e, o) ARC(coul, x, y, r, 0, 360, e, o) end
function DISQUE(coul, x, y, r, o)
	local q = {}
	for i = 0, 15 do q[#q + 1] = {POL(x, y, r, i * 22.5)} end
	POLY(coul, q, o)
end
-- texte fixe : v ; texte lu : o.f (format) et o.p = {"PARAMETRE"}. a = "g", "m" ou "d". y = milieu des lettres.
local ANCRE = {g = "Left", m = "Center", d = "Right"}
function TEXTE(coul, x, y, h, a, v, o)
	vider()
	o = o or {}
	local e = CreateElement "ceStringPoly"
	e.material = police(coul)
	local t = h * (HUD and 0.000505 or 0.78) * K -- viseur : majuscules hautes de 0,9 h, comme avant ; une case de la police (64 unités) = 3000 x t
	e.stringdefs = {t, t * (HUD and 1 or 0.80), 0, 0}
	e.alignment = ANCRE[a or "g"].."Center"
	local q = {x = x, y = y, rot = o.rot, dans = o.dans, si = o.si, p = o.p, c = o.c}
	if o.f then
		e.formats = {o.f}
		q.c = {{"text_using_parameter", 0, 0}}
		for _, c in ipairs(o.c or {}) do q.c[#q.c + 1] = c end
	else e.value = v end
	return finir(e, q)
end
function VAL(coul, x, y, h, a, f, p, o) o = o or {} return TEXTE(coul, x, y, h, a, nil, {f = f, p = {p}, dans = o.dans, si = o.si, rot = o.rot}) end
-- valeur dont la couleur dépend d'elle-même ou d'un autre paramètre : zones = {{"vert", mini, maxi}, …}
function VALC(zones, x, y, h, a, f, p, q, o)
	for _, z in ipairs(zones) do
		local si = {{q or p, z[2], z[3]}}
		for _, s in ipairs(o and o.si or {}) do si[#si + 1] = s end
		VAL(z[1], x, y, h, a, f, p, {si = si, dans = o and o.dans})
	end
end
-- état écrit en clair selon un paramètre : cas = {{"ON", "vert", 0.5, 1.5}, …}
function ETAT(x, y, h, a, p, cas, o)
	for _, c in ipairs(cas) do
		local si = {{p, c[3], c[4]}}
		for _, s in ipairs(o and o.si or {}) do si[#si + 1] = s end
		TEXTE(c[2], x, y, h, a, c[1], {si = si, dans = o and o.dans})
	end
end
-- image fournie par le jeu (caméra), posée sur le monde. uv(x, y) : où lire l'image pour chaque direction du verre
-- opacite : paramètre 0 à 1 ; niveau : paramètre entier, de 0 (noir) à #teintes - 1 ; teintes : {rouge, vert, bleu} de l'image
-- seuil : lumière de l'image rendue noire. Image à moitié transparente sur un fond de couleur négative : teinte x (image - seuil)
function IMAGE_GRILLE(nom, bords, uv, nx, ny, opacite, niveau, teintes, seuil)
	local s, tex, ind = {}, {}, {}
	for j = 0, ny do for i = 0, nx do
		local x, y = bords.g + (bords.d - bords.g) * i / nx, bords.b + (bords.h - bords.b) * j / ny
		s[#s + 1] = {x * 1000 * K, y * 1000 * K} tex[#tex + 1] = {uv(x, y)}
		if i < nx and j < ny then local a = j * (nx + 1) + i for _, k in ipairs({a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1}) do ind[#ind + 1] = k end end
	end end
	local function couche(e, matiere, gain)
		e.material, e.vertices, e.indices = matiere, s, ind
		local c = {{"opacity_using_parameter", 0}}
		for i, t in ipairs(teintes) do c[#c + 1] = {"change_color_when_parameter_equal_to_number", 1, i - 1, gain * t[1], gain * t[2], gain * t[3]} end
		return poser(e, {x = 0, y = 0, plein = true, p = {opacite, niveau}, c = c})
	end
	local n, f, e = CreateElement "ceTexPoly", CreateElement "ceMeshPoly", CreateElement "ceTexPoly"
	n.tex_coords, f.primitivetype, e.tex_coords = tex, "triangles", tex
	couche(n, MakeMaterial(nom, {255, 255, 255, 255}), 0) -- noir opaque : cache le paysage, le fond négatif ne le fait pas
	couche(f, MakeMaterial("arcade.tga", {255, 255, 255, 255}), -2 * (seuil or 0))
	return couche(e, MakeMaterial(nom, {255, 255, 255, 127.5}), 2)
end
-- trait dont les deux bouts bougent : paramètres <p> (visible), <p>X1, <p>Y1, <p>X2, <p>Y2 (y vers le haut)
function TRAIT_MOBILE(coul, p, e, gain)
	local l = CreateElement "ceSimpleLineObject"
	l.material = MakeMaterial(nil, COUL[coul]) -- matière sans image et tex_params obligatoires, sinon la ligne est invisible
	l.width = e * K
	l.vertices = {{0, 0}, {0, 1}}
	l.tex_params = {{0, 0}, {1, 0}, {1, 1}}
	return poser(l, {p = {p, p.."X1", p.."Y1", p.."X2", p.."Y2"}, c = {{"parameter_in_range", 0, 0.5, 1.5}, {"line_object_set_point_using_parameters", 0, 1, 2, gain, gain}, {"line_object_set_point_using_parameters", 1, 3, 4, gain, gain}}})
end
function COULEUR_TRAIT(coul) return COUL[coul] end
-- segment entre deux points partagés (a et b : noms, suivis de X et Y) ; vis : paramètre à 1 quand il se voit
function SEGMENT(coul, vis, a, b, e, gain)
	local l = CreateElement "ceSimpleLineObject"
	l.material = MakeMaterial(nil, COUL[coul])
	l.width = e * K
	l.vertices = {{0, 0}, {0, 1}}
	l.tex_params = {{0, 0}, {1, 0}, {1, 1}}
	return poser(l, {p = {vis, a.."X", a.."Y", b.."X", b.."Y"}, c = {{"parameter_in_range", 0, 0.5, 1.5}, {"line_object_set_point_using_parameters", 0, 1, 2, gain, gain}, {"line_object_set_point_using_parameters", 1, 3, 4, gain, gain}}})
end
-- repère mobile : tout ce qui est dessiné dans la fonction bouge avec lui.
-- m = {rot = {"P", échelle}, dx = {"P", px par unité}, dy = {"P", px par unité vers le bas}, si = …}
function REPERE(x, y, m, dessin)
	vider()
	m = m or {}
	local e = CreateElement "ceSimple"
	local p, c = {}, {}
	if m.dx then p[#p + 1] = m.dx[1] c[#c + 1] = {"move_left_right_using_parameter", #p - 1, m.dx[2] * K * MOUV} end
	if m.dy then p[#p + 1] = m.dy[1] c[#c + 1] = {"move_up_down_using_parameter", #p - 1, -m.dy[2] * K * MOUV} end
	if m.rot then p[#p + 1] = m.rot[1] c[#c + 1] = {"rotate_using_parameter", #p - 1, m.rot[2]} end
	local g = finir(e, {x = x, y = y, rot = m.angle, p = p, c = c})
	local avant = GROUPE
	GROUPE = g
	dessin()
	vider()
	GROUPE = avant
	return g
end
-- fenêtre : ce qui est dessiné dans la fonction est coupé à ses bords (polygone convexe en pixels). formes : plusieurs bords au choix, {points, condition}
function FENETRE(points, dessin, formes)
	vider()
	local function masque(relation) for _, forme in ipairs(formes or {{points}}) do
		local points = forme[1]
		local e = CreateElement "ceMeshPoly"
		e.primitivetype = "triangles"
		e.material = M.noir
		local v, i = {}, {}
		for _, q in ipairs(points) do v[#v + 1] = {q[1] * K, -q[2] * K} end
		for k = 1, #points - 2 do i[#i + 1] = 0 i[#i + 1] = k i[#i + 1] = k + 1 end
		e.vertices = v
		e.indices = i
		e.isvisible = false
		finir(e, {decoupe = relation, si = forme[2] and {forme[2]}})
	end end
	masque(h_clip_relations.INCREASE_IF_LEVEL)
	NIVEAU = NIVEAU + 1
	dessin()
	vider()
	masque(h_clip_relations.DECREASE_IF_LEVEL)
	NIVEAU = NIVEAU - 1
end
function DECALER(dx, dy, dessin) vider() DECX, DECY = DECX + dx, DECY + dy dessin() vider() DECX, DECY = DECX - dx, DECY - dy end
function BORDS(x, y, w, h) return {{x, y}, {x + w, y}, {x + w, y + h}, {x, y + h}} end
-- condition commune à tout ce que la fonction dessine
function SI(nom, mini, maxi, dessin)
	vider()
	CONDITIONS[#CONDITIONS + 1] = {nom, mini, maxi}
	dessin()
	vider()
	CONDITIONS[#CONDITIONS] = nil
end
-- barre verticale ou horizontale remplie selon un paramètre : une forme pleine glisse sous une fenêtre
function BARRE(coul, x, y, w, h, p, maxi, vertical)
	RECT("pan2", x, y, w, h)
	FENETRE(BORDS(x, y, w, h), function()
		if vertical then REPERE(x, y + h, {dy = {p, -h / maxi}}, function() RECT(coul, 0, 0, w, h * 1.5) end)
		else REPERE(x, y, {dx = {p, w / maxi}}, function() RECT(coul, -w * 1.5, 0, w * 1.5, h) end) end
	end)
	CADRE("trait", x, y, w, h, 2)
end
function BLOC(x, y, w, h, titre)
	BOITE("pan", "trait", x, y, w, h, 2)
	if titre then RECT("pan2", x + 2, y + 2, w - 4, 36) TEXTE("blanc", x + 14, y + 21, 24, "g", titre) end
end
-- tambour de compteur : chiffres qui roulent. p = paramètre (position en pas), textes du bas vers le haut
function TAMBOUR(coul, x, y, w, h, taille, pas, p, textes, a)
	FENETRE(BORDS(x, y, w, h), function()
		REPERE(a == "g" and x or x + w, y + h / 2, {dy = {p, pas}}, function()
			for i = -2, #textes + 1 do TEXTE(coul, 0, -i * pas, taille, a or "d", textes[i % #textes + 1]) end
		end)
	end)
end
-- fond noir de toute la dalle
if not HUD and not SANS_FOND and not DEMI then RECT("fond", 0, 0, LARGEUR, HAUTEUR) end -- DEMI : la page entière l'a déjà posé
-- écran sans courant : rien n'est dessiné (chaque page est dans un SI("ALIM_<écran>", …))
-- viseur : seul celui de la place où est assis le joueur est dessiné (VTH_AILLEURS, Systems/boule.lua) ; vu de l'autre siège, il serait faux et coûterait pour rien
function PAGE(dessin)
	local function page() SI("ALIM_"..ECRAN, 0.5, 1.5, dessin) end
	if HUD then SI("MB_VTH_AILLEURS"..COTE_VTH, -0.5, 0.5, page) else page() end
	vider()
end
