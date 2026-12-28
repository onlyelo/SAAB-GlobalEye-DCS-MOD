-- Fond de carte : les vraies cartes aéronautiques fournies par DCS avec chaque région, affichées par leur nom (aucune image dans le mod).
-- Liste des feuilles : cartes/<région>.lua, faite par outils/cartes/lister.mjs. Une région sans liste : pas de fond.
-- o : poser(e, x, y, dans, p, c) pose une pièce (mètres, y vers le haut, depuis dans) ; x, y, r : avion et longueur de la portée ; portees ; portee, force, cap : noms des paramètres
--     (portée en NM, force de l'image de 0 à 1, angle de la carte) ; loin : coin le plus éloigné de l'avion, en portées ; place : {dx, dy, gain} si l'avion n'est pas toujours au même endroit ; nez : son angle.
if CARTES == nil then
	CARTES = false
	pcall(function() dofile(LockOn_Options.script_path.."cartes/"..get_terrain_related_data("name")..".lua") end)
end
function FOND_CARTE(o)
	if not CARTES then return end
	local base = CreateElement "ceSimple"
	local p, c = {}, {}
	if o.place then p = {o.place[1], o.place[2]} c = {{"move_left_right_using_parameter", 0, o.place[3]}, {"move_up_down_using_parameter", 1, -o.place[3]}} end
	if o.nez then p[#p + 1] = o.nez c[#c + 1] = {"rotate_using_parameter", #p - 1, 1} end
	o.poser(base, o.x, o.y, nil, p, c)
	local rose = CreateElement "ceSimple"
	o.poser(rose, 0, 0, base, {o.cap}, {{"rotate_using_parameter", 0, 1}})
	for _, portee in ipairs(o.portees) do
		local m = CARTES.echelles[portee]
		local f = m and CARTES.feuilles[m]
		if f then
			local km = portee * 1.852
			local g, demi = o.r / km, f[1] / 2000 -- mètres d'écran par kilomètre ; demi-côté d'une feuille en kilomètres
			local tapis = CreateElement "ceSimple"
			o.poser(tapis, 0, 0, rose, {"CARTE_E", "CARTE_N"}, {{"move_left_right_using_parameter", 0, -g}, {"move_up_down_using_parameter", 1, -g}})
			local u = 0.5 / 1024 -- deux feuilles voisines ont une rangée de points en commun : on la partage
			local d = demi * g * (1 - 2 * u)
			local loin = km * (o.loin or 1) + demi
			for k = 2, #f do
				local e, n, z = CreateElement "ceTexPoly", f[k][2] / 1000, f[k][3] / 1000
				e.material = MakeMaterial(f[k][1], o.teinte or {95, 112, 148, 255}) -- teinte froide : les symboles jaunes et verts ressortent
				e.vertices = {{-d, d}, {d, d}, {d, -d}, {-d, -d}}
				e.indices, e.tex_coords = {0, 1, 2, 0, 2, 3}, {{u, u}, {1 - u, u}, {1 - u, 1 - u}, {u, 1 - u}}
				-- seules les feuilles proches de l'avion sont dessinées
				o.poser(e, z * g, n * g, tapis, {o.portee, "CARTE_N", "CARTE_E", o.force}, {{"parameter_in_range", 0, portee - 0.4, portee + 0.4}, {"parameter_in_range", 1, n - loin, n + loin}, {"parameter_in_range", 2, z - loin, z + loin},
					{"parameter_in_range", 3, 0.01, 2}, {"opacity_using_parameter", 3}})
			end
		end
	end
end
