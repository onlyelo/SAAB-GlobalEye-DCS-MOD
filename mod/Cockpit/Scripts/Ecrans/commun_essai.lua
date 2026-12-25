-- Page d'essai : cadre, croix et nom de l'écran. Visible si le paramètre ALIM_<écran> vaut 1.
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
SetScale(FOV)
local a = GetAspect()
local vert = {60, 255, 120, 255}
local function commun(e)
	e.h_clip_relation = h_clip_relations.COMPARE
	e.level = 8 -- le même que le fond (commun_base.lua), sinon rien ne se voit
	e.use_mipfilter = true
	e.additive_alpha = true
	e.collimated = HUD and true or false
	e.element_params = e.element_params or {"ALIM_"..ECRAN}
	e.controllers = e.controllers or {{"parameter_in_range", 0, 0.5, 1.5}}
	Add(e)
end
local function barre(nom, x1, y1, x2, y2)
	local e = CreateElement "ceMeshPoly"
	e.name = ECRAN.."_"..nom
	e.primitivetype = "triangles"
	e.vertices = {{x1, y2}, {x2, y2}, {x2, y1}, {x1, y1}}
	e.indices = {0, 1, 2, 0, 2, 3}
	e.material = MakeMaterial(nil, vert)
	commun(e)
end
local m, t = 0.94, 0.008
barre("haut", -m, m*a - t, m, m*a)
barre("bas", -m, -m*a, m, -m*a + t)
barre("gauche", -m, -m*a, -m + t, m*a)
barre("droite", m - t, -m*a, m, m*a)
barre("croix_h", -0.12, -t/2, 0.12, t/2)
barre("croix_v", -t/2, -0.12*a, t/2, 0.12*a)
local s = CreateElement "ceStringPoly"
s.name = ECRAN.."_nom"
s.material = MakeFont({used_DXUnicodeFontData = "font_cockpit_usa"}, vert)
s.init_pos = {0, 0.45*a}
s.alignment = "CenterCenter"
s.stringdefs = {0.006, 0.006, 0, 0}
s.value = ECRAN
commun(s)
