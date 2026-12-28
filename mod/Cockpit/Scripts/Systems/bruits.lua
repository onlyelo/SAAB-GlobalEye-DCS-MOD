-- Système BRUITS : ce qu'on entend dans la cabine, à toutes les places et sur tous les PC. Volumes : reglages_bruits.lua ; sons : outils/sons/cabine.mjs.
-- Tout vient de valeurs partagées (S_…, écrites par le modèle de vol). Chez un équipier DCS ne fait aucun bruit de réacteur : l'avion vole sur l'autre PC.
-- Chez lui ces valeurs arrivent une à deux fois par seconde : elles sont donc lissées.
local dt = 0.05
make_default_activity(dt)
dofile(LockOn_Options.script_path.."reglages_bruits.lua")
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function borne(x, a, b) return x < a and a or x > b and b or x end
local function part(x, a, b) return borne((x - a) / (b - a), 0, 1) end
local lisse = {}
local function doux(k, x, tau) local v = lisse[k] v = v and v + (x - v) * (1 - math.exp(-dt / tau)) or x lisse[k] = v return v end
local function glisse(k, x, tau) return doux(k.."_2", doux(k, x, tau), tau) end -- lissé deux fois : la hauteur monte sans à-coups quand la valeur arrive par marches
-- lente dérive, propre à chaque son : aucun passage d'une boucle n'est rejoué à l'identique. Entre -1 et 1, trois ondes sans rapport simple.
local horloge, phases = 0, {}
local function derive(k)
	local p = phases[k]
	if not p then p = {} for i = 1, 3 do p[i] = 2 * math.pi * math.random() end phases[k] = p end
	return (math.sin(horloge / 1.7 + p[1]) + math.sin(horloge / 4.3 + p[2]) + math.sin(horloge / 11.9 + p[3])) / 3
end

-- casque porté (CDE_CASQUE_*, un par place) : tout ce qui vient de la cabine est étouffé
local CASQUES, casque = {[0] = "G", "D", "OP1", "OP2", "OP3", "OP4", "OP5"}, 1
local function etouffer() local n = CASQUES[get_player_crew_index()] casque = doux("casque", n and lire("CDE_CASQUE_"..n) > 0.5 and BRUITS.casque or 1, 0.12) end

local hote, sons, joue = nil, {}, {}
local function son(nom) if sons[nom] == nil then local bon, s = pcall(function() return hote:create_sound("GlobalEye_FR/"..nom) end) sons[nom] = bon and s or false end return sons[nom] end
local function boucle(nom, hauteur, volume, flotte) -- flotte : dérive du volume (0.04 = 4 %)
	local s = hote and son(nom)
	if not s then return end
	volume = volume * BRUITS.general * casque * (1 + (flotte or 0.05) * derive("v_"..nom))
	if volume < 0.004 then if joue[nom] then s:stop() joue[nom] = false end return end
	s:update(hauteur, math.min(volume, 1), nil) -- hauteur, volume, filtre
	if not joue[nom] then s:play_continue() joue[nom] = true end
end
local function coup(nom, volume, hauteur)
	local s = hote and son(nom)
	volume = volume * BRUITS.general * BRUITS.cellule * casque
	if not s or volume < 0.004 then return end
	s:update(hauteur or 1, math.min(volume, 1), nil) s:play_once()
end

local sol_avant, vz_avant, nz_avant, mouvement, train_bouge, volets_bouge, prochain, depart = nil, 0, 1, {}, 0, 0, 5, 2
local function bouge(k, seuil) -- la pièce est-elle en mouvement ? reste vrai 0,8 s : les valeurs reçues avancent par marches
	local v, m = lire(k), mouvement[k]
	if not m then m = {v = v, t = 0} mouvement[k] = m end
	if math.abs(v - m.v) > seuil then m.v, m.t = v, 0.8 else m.t = m.t - dt end
	return m.t > 0
end
local function cycle()
	horloge = horloge + dt
	etouffer()
	local arriere = get_player_crew_index() >= 2
	local vent, sol, roule = lire("S_CAS"), lire("S_SOL_VOL") > 0.5, lire("S_SOL")
	-- réacteurs, à l'arrière de la cabine
	local n1 = {glisse("g", lire("S_N1_G"), 0.35), glisse("d", lire("S_N1_D"), 0.35)}
	local n2 = math.max(lire("S_N2_G"), lire("S_N2_D"))
	local place = (arriere and 1 or 0.72) * BRUITS.reacteurs
	for i = 1, 2 do -- un fichier par moteur : le même pour les deux ferait un écho
		local n = borne(n1[i] / 100, 0, 1.05)
		local tourne, h = part(n, 0.02, 0.18), 1 + 0.002 * derive("moteur"..i) -- régime à 0,2 % près
		boucle("reacteur_grave_"..i, (0.42 + 0.58 * n + (i - 1) * 0.004) * h, place * tourne * (0.16 + 0.40 * n * n))
		boucle("reacteur_siffle_"..i, (0.25 + 0.75 * n + (i - 1) * 0.003) * h, place * tourne * (0.07 + 0.09 * n))
	end
	-- APU : loin dans la queue, et presque couverte dès qu'un réacteur tourne
	local a = borne(doux("apu", lire("S_APU"), 0.4) / 100, 0, 1)
	boucle("apu", (0.35 + 0.65 * a) * (1 + 0.001 * derive("apu")), a < 0.02 and 0 or (arriere and 0.07 or 0.03) * math.sqrt(a) * (1 - 0.8 * part(n2, 20, 55)) * BRUITS.apu)
	-- air : comme la pression dynamique, plus aigu quand on va vite ; en montant, l'air porte moins
	local q = doux("vent", part(vent, 40, 340), 0.7)
	boucle("air", (0.75 + 0.4 * q) * (1 + 0.01 * derive("air")), (arriere and 0.30 or 0.42) * q ^ 1.6 * BRUITS.air, 0.08)
	local sorti = 0.5 * part(math.max(lire("S_TRAIN1"), lire("S_TRAIN2"), lire("S_TRAIN3")), 0.05, 0.6) + 0.35 * part(lire("S_VOLETS"), 1, 30) + 0.7 * part(math.max(lire("S_SPO_G"), lire("S_SPO_D")), 0.05, 0.6)
	boucle("remous", (0.9 + 0.2 * q) * (1 + 0.01 * derive("remous")), 0.65 * doux("sorti", sorti, 0.6) * part(vent, 70, 250) * BRUITS.air)
	boucle("ventilation", 1 + 0.002 * derive("ventilation"), 0.055 * doux("pack", math.min(1, lire("S_PACK_G") + lire("S_PACK_D")), 1.5) * BRUITS.ventilation)
	-- roues
	local r = doux("roule", sol and part(roule, 2, 130) or 0, 0.25)
	boucle("roulage", 0.55 + 0.6 * r, 0.6 * r ^ 0.7 * BRUITS.cellule)
	-- vérins : train et volets
	local t, v = false, bouge("S_VOLETS", 0.05)
	for i = 1, 3 do if bouge("S_TRAIN"..i, 0.004) then t = true end end
	boucle("verins", t and 1 or 0.82, doux("verins", t and 0.16 or v and 0.09 or 0, 0.15) * BRUITS.cellule)
	if train_bouge and not t and depart <= 0 then coup("train_verrou", 0.7) end
	train_bouge = t
	-- toucher des roues : plus fort si l'avion descendait vite (S_VS en pieds par minute, relevé avant le contact)
	if depart > 0 then depart = depart - dt sol_avant = sol end
	if sol and sol_avant == false then
		local f = part(-vz_avant, 30, 600)
		coup(f > 0.45 and "toucher_2" or "toucher_1", 0.35 + 0.65 * f)
		if f > 0.15 then coup("tremble_"..math.random(3), 0.2 + 0.4 * f) end
	end
	sol_avant = sol
	if not sol then vz_avant = lire("S_VS") end
	-- la cellule travaille : craquements quand la charge change, vibrations dans les remous ou au roulage
	local nz = lire("S_NZ")
	local secousse = doux("secousse", math.min(1, math.abs(nz - nz_avant) * 6), 0.8)
	nz_avant = nz
	prochain = prochain - dt * (1 + 9 * secousse + 2 * r + (sol and 0 or 0.6 * sorti))
	if prochain <= 0 then
		prochain = 14 + 26 * math.random()
		local force = math.max(sol and 0 or 0.06 + 0.10 * q, 0.35 * secousse, 0.22 * r)
		if force > 0.05 then coup((r > 0.2 or math.random() < 0.35) and "tremble_"..math.random(3) or "craque_"..math.random(4), force, 0.88 + 0.24 * math.random()) end
	end
end
local panne = false
function post_initialize() pcall(function() hote = create_sound_host("COCKPIT", "2D", 0, 0, 0) end) end
function update()
	if panne or not hote then return end
	local bon, e = pcall(cycle)
	if not bon then panne = true if log and log.write then log.write("GLOBALEYE", log.INFO, "bruits de cabine : arrêt, "..tostring(e)) end end
end
need_to_be_closed = false
