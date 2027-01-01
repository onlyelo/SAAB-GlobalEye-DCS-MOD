-- Notre avion sur les cartes : le GlobalEye détouré vu de dessus, avec son radar dorsal. Points relevés sur le rendu du modèle 3D (outils/silhouette/rendre.py) :
-- {vers l'avant, vers le côté} en points de l'image (28,4 points par mètre), une moitié ; l'autre est son miroir. Morceaux convexes, comme le veut POLY.
local MILIEU, LONG = 535, 863 -- origine du modèle ; longueur de l'avion
local FUSELAGE = {{945, 0}, {931, 11}, {900, 23}, {860, 33}, {820, 38}, {410, 38}, {245, 14}}
local COTE = {
	{{690, 34}, {660, 48}, {554, 181}, {455, 181}, {470, 34}},                          -- aile, près du fuselage
	{{554, 181}, {388, 388}, {352, 395}, {455, 181}},                                    -- aile, vers le bout
	{{388, 388}, {372, 398}, {340, 408}, {326, 408}, {352, 392}},                        -- ailette
	{{248, 4}, {248, 12}, {137, 133}, {122, 138}, {84, 139}, {157, 4}},                  -- empennage
	{{426, 46}, {426, 86}, {412, 92}, {370, 93}, {279, 79}, {279, 54}, {300, 44}},       -- moteur
	{{410, 30}, {410, 50}, {290, 50}, {265, 38}, {265, 14}},                             -- mât du moteur
}
-- coul : l'avion ; radar : son antenne dorsale (nil : pas dessinée) ; x, y : sa place ; taille : sa longueur en pixels ; nez vers le haut
function SILHOUETTE(coul, radar, x, y, taille)
	local e = taille / LONG
	local function p(a, b) return {x + b * e, y - (a - MILIEU) * e} end
	local f = {}
	for _, q in ipairs(FUSELAGE) do f[#f + 1] = p(q[1], q[2]) end
	for k = #FUSELAGE, 2, -1 do f[#f + 1] = p(FUSELAGE[k][1], -FUSELAGE[k][2]) end
	POLY(coul, f)
	for _, m in ipairs(COTE) do for c = -1, 1, 2 do
		local s = {}
		for k = 1, #m do local q = m[c > 0 and k or #m + 1 - k] s[k] = p(q[1], c * q[2]) end
		POLY(coul, s)
	end end
	POLY(coul, {p(250, 7), p(130, 5), p(130, -5), p(250, -7)}) -- dérive
	if radar then local l = math.max(9, 1.1 / e) POLY(radar, {p(732, l), p(458, l), p(458, -l), p(732, -l)}) end
end
