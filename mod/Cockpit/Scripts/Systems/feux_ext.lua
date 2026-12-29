-- Système FEUX_EXT : chaque interrupteur allume ses feux sur le modèle extérieur.
-- Trois feux ont un rotatif de mode A B C D à côté de leur interrupteur (FEU_…_MODE) ; A = réglage normal.
SYSTEME = "FEUX_EXT"
local FAIBLE = 0.3 -- éclat des feux de navigation en veilleuse
-- n éclats de duree secondes, un toutes les ecart secondes, puis on recommence après periode
local function eclats(periode, n, duree, ecart) local e = {} for i = 1, n do e[i] = {(i - 1) * (ecart or 0), (i - 1) * (ecart or 0) + duree} end return {periode = periode, eclats = e} end
local FEUX = {
	-- Navigation : A fixe, B fixe en veilleuse, C clignotant, D clignotant en veilleuse
	FEU_NAV = {190, 191, 192, modes = {{}, {niveau = FAIBLE}, {periode = 1.2, eclats = {{0, 0.7}}}, {periode = 1.2, eclats = {{0, 0.7}}, niveau = FAIBLE}}},
	-- Anticollision rouge : A un éclat, B deux éclats, C rapide, D lent
	FEU_BALISE = {193, modes = {eclats(1.15, 1, 0.17), eclats(1.4, 2, 0.15, 0.35), eclats(0.6, 1, 0.15), eclats(2.4, 1, 0.25)}},
	-- Éclats blancs : A deux éclats, B un, C trois, D quatre ; on reconnaît un avion en les comptant
	FEU_ECLAT = {204, modes = {eclats(1.3, 2, 0.06, 0.17), eclats(1.3, 1, 0.06), eclats(1.5, 3, 0.06, 0.17), eclats(1.7, 4, 0.06, 0.17)}},
	FEU_AILE = {1712},
	FEU_DERIVE = {1713},
	FEU_FORMATION = {200}, -- bouton rotatif : de éteint à plein éclat
	PHARE_G = {208},
	PHARE_D = {1708},
	PHARE_NEZ = {1709},
	PHARE_ROULAGE = {209},
}
local TRAIN = {PHARE_NEZ = true} -- phare porté par la jambe avant : éteint train rentré
local TAXI_NEZ = 0.6 -- l'interrupteur TAXI allume aussi les phares de la jambe avant, à cette part de leur éclat
local t, barre = 0, get_param_handle("ALIM_BARRE_SEC")
-- Surprise : feu TAXI allumé 20 fois de suite (jamais plus de 10 s entre deux) : NOEL = 1, vignettes sur les grands écrans (Ecrans/noel.lua).
-- Pendant 10 s rien ne l'arrête ; ensuite, rallumer le feu TAXI une fois rend les écrans normaux.
local FOIS, PAUSE = 20, 10
local noel, serie, dernier, bloque = get_param_handle("NOEL"), 0, -PAUSE, 0
noel:set(0)
function sur_commande(nom, v)
	if nom ~= "PHARE_ROULAGE" or v < 0.5 then return end
	if noel:get() > 0.5 then if t >= bloque then noel:set(0) serie = 0 end return end
	serie, dernier = t - dernier <= PAUSE and serie + 1 or 1, t
	if serie >= FOIS then noel:set(1) serie, bloque = 0, t + PAUSE end
end
function sur_temps(dt)
	t = t + dt
	local courant = barre:get() > 0.5 -- batteries coupées : tout s'éteint dehors aussi
	for nom, f in pairs(FEUX) do
		local v = courant and lire(nom) or 0
		if TRAIN[nom] and courant then v = math.max(v, TAXI_NEZ * lire("PHARE_ROULAGE")) end
		if v > 0 and TRAIN[nom] and get_aircraft_draw_argument_value(0) < 0.9 then v = 0 end
		local m = v > 0 and f.modes and f.modes[math.floor(lire(nom.."_MODE") * 10 + 0.5) + 1]
		if m and m.periode then
			local u, vu = t % m.periode, 0
			for _, e in ipairs(m.eclats) do if u < e[2] and u + dt > e[1] then vu = 1 end end
			v = vu
		end
		if m and m.niveau then v = v * m.niveau end
		for _, arg in ipairs(f) do set_aircraft_draw_argument_value(arg, v) end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
