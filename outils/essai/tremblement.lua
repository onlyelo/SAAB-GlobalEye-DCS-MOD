-- Mesure le tremblement de l'image de la caméra, hors du jeu : luae outils/essai/tremblement.lua [dossier Scripts à mesurer]
-- L'avion vole en virage léger ; la cible est arrêtée puis roule sur une route sinueuse ; les vraies positions arrivent une fois par seconde, comme dans le jeu.
-- Écart d'une image à la suivante entre la visée montrée et la vraie cible, en pixels de l'écran du poste (936 de large, champ 2 degrés).
local S = (arg[1] or "mod/Cockpit/Scripts").."/"
local function essai(vitesse, champ)
	local P = {} local function par(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
	local moi = {x = 0, z = 0, alt = 6000, cap = 0} local cible = {x = 9000, z = 9000, route = 0.7} local T = 0
	local function base(E)
		E.LockOn_Options = {script_path = S, common_script_path = ""} E.get_param_handle = par E.make_default_activity = function(d) E.PAS_JEU = d end
		E.dofile = function(f) local c = assert(loadfile(f)) setfenv(c, E) local a, b = c() if f:find("reglages_capteurs") then E.PASSERELLE.marche = false E.JOURNAL_CAPTEURS = false end return a, b end
		E.get_base_data = function() return {getSelfCoordinates = function() return moi.x, moi.alt, moi.z end, getHeading = function() return 2 * math.pi - moi.cap end, getPitch = function() return 0.03 end, getRoll = function() return 0.1 end} end
		E.dispatch_action = function() end E.get_player_crew_index = function() return 5 end E.log = {INFO = 1, write = function() end}
		E.dessin = {} E.set_aircraft_draw_argument_value = function(n, v) E.dessin[n] = v end
		E.lo_to_geo_coords = function(x, z) return {lat = 42 + x / 111120, lon = 42 + z / 82000} end
		local D = {} function D:listen_command() end function D:performClickableAction(i, v) E.SetCommand(i, v) end E.GetSelf = function() return D end
		E.require = function(n) if n == "terrain" then return {GetHeight = function(x, z) return 100 + 30 * math.sin(x / 400) * math.sin(z / 300) end, GetSurfaceType = function() return "land" end, isVisible = function() return true end} end return require(n) end
		return setmetatable(E, {__index = _G})
	end
	local M = base({}) M.SOURCE_CAPTEURS = {maj = function() end, emetteurs = function() return {} end, contacts = function() return {} end}
	local lire local vrai = M.dofile
	M.dofile = function(f) local a, b = vrai(f) if f:find("passerelle") then lire = a end return a, b end
	M.dofile(S.."Systems/mission.lua") par("MISSION_ALIM"):set(1) M.post_initialize()
	for i, c in pairs(M.COMMANDES) do if c.nom == "OPTRONIQUE_MISSION" or c.nom == "RADAR_MISSION" then M.SetCommand(i, 1) end end
	local B = base({}) B.dofile(S.."Systems/boule.lua") if B.post_initialize then B.post_initialize() end
	local envoi, pas, tick, boule = 0, 0.01, 0, math.floor(B.PAS_JEU / 0.01 + 0.5)
	local format = not arg[1] and "%d,3,%.1f,%.1f,%.0f,0,Ural" or "%d,3,%.0f,%.0f,%.0f,0,Ural"
	local somme, pire, nb, avant = 0, 0, 0, nil
	for n = 1, 6000 do
		T, tick = n * pas, n
		moi.cap = moi.cap + 0.01 * pas moi.x, moi.z = moi.x + 200 * math.cos(moi.cap) * pas, moi.z + 200 * math.sin(moi.cap) * pas
		cible.route = 0.7 + 0.5 * math.sin(T / 6) cible.x, cible.z = cible.x + vitesse * math.cos(cible.route) * pas, cible.z + vitesse * math.sin(cible.route) * pas
		if n % 100 == 0 then envoi = envoi + 1 lire.lire("GEP1|"..envoi.."|1|1|"..string.format(format, 7, cible.x, cible.z, 100), T) end
		if n % 5 == 0 then M.update() end
		if n == 1500 then for k = 1, 60 do if P["PST"..k.."_NUM"] and P["PST"..k.."_ID"].v ~= 0 then par("ORD_TUR_PISTE"):set(P["PST"..k.."_NUM"].v) end end end
		par("TUR_CHAMP"):set(champ)
		if n % boule == 0 then
			B.update()
			if T > 20 then
				-- direction montrée (args de la boule, remis dans le monde) contre la vraie
				local a, e = -B.dessin[1702] * math.pi, B.dessin[1703] > 0 and -B.dessin[1703] * math.pi / 2 or -B.dessin[1703] * math.pi / 9
				local r, q = 0.1, 0.03
				local x, d, h = math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)
				d, h = d * math.cos(r) + h * math.sin(r), h * math.cos(r) - d * math.sin(r)
				x, h = x * math.cos(q) - h * math.sin(q), h * math.cos(q) + x * math.sin(q)
				local g = math.atan2(d, x) + moi.cap
				local dx, dz, dy = cible.x - moi.x, cible.z - moi.z, 100 - moi.alt
				local plat = math.sqrt(dx * dx + dz * dz)
				local site = math.atan2(dy, plat)
				local k = 936 / math.rad(champ)
				local u, w = (g - math.atan2(dz, dx) + math.pi) % (2 * math.pi) - math.pi, math.asin(h) - site
				u, w = u * math.cos(site) * k, w * k
				if avant then local s = math.sqrt((u - avant[1]) ^ 2 + (w - avant[2]) ^ 2) somme, pire, nb = somme + s, math.max(pire, s), nb + 1 end
				avant = {u, w}
			end
		end
	end
	return somme / nb / (boule * pas) , pire, math.sqrt(avant[1] ^ 2 + avant[2] ^ 2)
end
for _, c in ipairs({{0, 2}, {0, 0.8}, {15, 2}, {15, 0.8}}) do print(string.format("cible à %2d m/s, champ %.1f : chemin de l'image %6.0f pixels par seconde, plus gros saut %5.1f px, écart final %4.0f px", c[1], c[2], essai(c[1], c[2]))) end
