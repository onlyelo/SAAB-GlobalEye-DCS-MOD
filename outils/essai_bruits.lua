-- Essai des bruits de cabine hors jeu : "G:/DCS World/bin/luae.exe" outils/essai_bruits.lua [fichier de partition pour outils/sons/ecouter.mjs]
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local fautes, essais, P, S, siege, coups, sortie = 0, 0, {}, {}, 0, {}, arg and arg[1] and io.open(arg[1], "wb")
local function voir(t, a, b) essais = essais + 1 if a ~= b then fautes = fautes + 1 print("FAUTE "..t.." : "..tostring(a).." au lieu de "..tostring(b)) end end
function get_param_handle(k) P[k] = P[k] or {v = 0, get = function(s) return s.v end, set = function(s, v) s.v = v end} return P[k] end
function make_default_activity() end
function get_player_crew_index() return siege end
local t, T0 = 0, 0
function create_sound_host() return {create_sound = function(_, nom)
	local f, w = io.open("mod/Sounds/sdef/"..nom..".sdef"), io.open("mod/Sounds/Effects/"..nom..".wav", "rb")
	voir("fichiers de "..nom, f ~= nil and w ~= nil, true) if f then f:close() end if w then w:close() end
	local s = {nom = nom:match("/(.+)"), vol = 0, haut = 1} S[#S + 1] = s
	function s:update(h, v) assert(h == h and v == v and v >= 0 and v <= 1 and h > 0.05 and h < 3, "réglage absurde : "..self.nom.." "..tostring(h).." "..tostring(v)) self.haut, self.vol = h, v end
	function s:play_continue() voir(self.nom.." lancé deux fois", self.joue, nil) self.joue = true end
	function s:stop() self.joue = nil end
	function s:play_once() coups[#coups + 1] = {nom = self.nom, vol = self.vol, t = t} if sortie then sortie:write(string.format("C %.2f %s %.3f %.4f\n", t - T0, self.nom, self.haut, self.vol)) end end
	return s
end} end
log = {INFO = 0, write = function(_, _, m) voir("journal", m, "") end}
local function depart(place) S, coups, siege, t = {}, {}, place, 0 for _, p in pairs(P) do p.v = 0 end dofile("mod/Cockpit/Scripts/Systems/bruits.lua") post_initialize() end
local cible = {}
-- lent : valeurs reçues d'un autre PC, une fois toutes les 0,55 s
local function vol(d, c, lent)
	local de, n = {}, math.floor(d / 0.05 + 0.5) for k in pairs(c) do de[k] = get_param_handle(k).v end
	for i = 1, n do t = t + 0.05
		if not lent or i % 11 == 0 or i == n then for k, v in pairs(c) do P[k].v = (k == "S_SOL_VOL" or k == "S_VS") and v or de[k] + (v - de[k]) * i / n end end
		update()
		if sortie then for j, s in ipairs(S) do if s.joue then sortie:write(string.format("B %.2f %s#%d %.4f %.4f\n", t - T0, s.nom, j, s.haut, s.vol)) end end end
	end
end
local RMS = 0.195 -- niveau moyen des boucles (outils/sons/cabine.mjs) ; apu.wav : 0,29
local function niveau(motif) local e = 0 for _, s in ipairs(S) do if s.joue and s.nom:find(motif) then e = e + (s.vol * (s.nom == "apu" and 0.29 or RMS)) ^ 2 end end return e > 0 and 10 * math.log10(e) or -99 end
local function ligne(titre) print(string.format("%-34s apu %4.0f  réacteurs %4.0f  air %4.0f  remous %4.0f  roulage %4.0f  ventil. %4.0f  total %4.0f dB", titre, niveau("^apu"), niveau("^reacteur"), niveau("^air"), niveau("^remous"), niveau("^roulage"), niveau("^ventil"), niveau("."))) end
local function nb(motif) local n = 0 for _, c in ipairs(coups) do if c.nom:find(motif) then n = n + 1 end end return n end
math.randomseed(4)
for _, cas in ipairs({{0, "pilote", false}, {3, "équipier arrière, autre PC", true}}) do
	depart(cas[1]) local l = cas[3] print("-- "..cas[2])
	for _, k in ipairs({"S_SOL_VOL", "S_TRAIN1", "S_TRAIN2", "S_TRAIN3", "S_NZ"}) do get_param_handle(k).v = 1 end
	vol(3, {}, l) voir("avion éteint : silence", niveau("."), -99) voir("apparition : ni verrou ni toucher", #coups, 0)
	T0 = t
	vol(5, {S_APU = 100}, l) vol(4, {}, l) ligne("APU seule") voir("APU : au moins 10 dB de moins qu'avant", niveau("^apu") < 20 * math.log10((cas[1] >= 2 and 1 or 0.8) * 0.29) - 10, true)
	vol(3, {S_PACK_G = 1, S_PACK_D = 1}, l) vol(8, {S_N2_G = 62, S_N1_G = 24, S_N2_D = 62, S_N1_D = 24}, l) vol(3, {}, l) ligne("ralenti, APU en marche")
	voir("ralenti : réacteurs plus forts que l'APU", niveau("^reacteur") > niveau("^apu") + 6, true)
	vol(4, {S_APU = 0}, l) vol(3, {}, l) ligne("ralenti, APU arrêtée") voir("APU arrêtée : muette", niveau("^apu"), -99) voir("APU arrêtée : on entend toujours les réacteurs", niveau("^reacteur") > -36, true)
	vol(4, {S_VOLETS = 15, S_BECS = 1}, l) vol(8, {S_SOL = 20}, l) ligne("roulage 20 nœuds")
	vol(4, {S_N1_G = 92, S_N1_D = 92, S_N2_G = 95, S_N2_D = 95}, l) vol(14, {S_SOL = 135, S_CAS = 135}, l) ligne("décollage") voir("décollage : sans saturer", niveau(".") < -9, true)
	local avant = #coups vol(0.3, {S_SOL_VOL = 0, S_VS = 1800, S_NZ = 1.15}, l) voir("envol : pas de choc", nb("toucher"), 0)
	vol(7, {S_TRAIN1 = 0, S_TRAIN2 = 0, S_TRAIN3 = 0, S_CAS = 180, S_SOL = 185, S_NZ = 1.05}, l) vol(2, {}, l) voir("train rentré : un seul verrou", nb("train_verrou"), 1)
	vol(6, {S_VOLETS = 0, S_CAS = 250, S_NZ = 1}, l) vol(4, {S_CAS = 290, S_N1_G = 84, S_N1_D = 84}, l) ligne("montée 290 nœuds") voir("aucun roulage en l'air", niveau("^roulage"), -99)
	for i = 1, 8 do vol(1, {S_NZ = i % 2 == 0 and 1.35 or 0.75}, l) end voir("remous : la cellule craque", nb("craque") + nb("tremble") > 0, true)
	vol(6, {S_NZ = 1, S_CAS = 140, S_SOL = 145, S_N1_G = 48, S_N1_D = 48, S_VOLETS = 30, S_TRAIN1 = 1, S_TRAIN2 = 1, S_TRAIN3 = 1, S_VS = -650}, l) vol(4, {}, l) ligne("finale, tout sorti") voir("train sorti : deuxième verrou", nb("train_verrou"), 2)
	vol(0.1, {S_VS = -420}, l) vol(0.1, {S_SOL_VOL = 1, S_VS = 0}, l) vol(1, {}, l) voir("un seul toucher", nb("toucher"), 1)
	vol(8, {S_SOL = 60, S_CAS = 60, S_N1_G = 70, S_N1_D = 70, S_SPO_G = 1, S_SPO_D = 1}, l) ligne("freinage")
	vol(6, {S_SOL = 0, S_CAS = 0, S_N1_G = 24, S_N1_D = 24, S_SPO_G = 0, S_SPO_D = 0, S_VOLETS = 0}, l) vol(6, {S_N1_G = 0, S_N1_D = 0, S_N2_G = 0, S_N2_D = 0, S_PACK_G = 0, S_PACK_D = 0}, l) vol(12, {}, l) voir("arrêt complet : silence", niveau("."), -99)
	if sortie and cas[1] == 0 then sortie:close() sortie = nil end
end
-- cinq minutes de croisière : craquements rares, jamais une suite
depart(4) for k, v in pairs({S_N1_G = 85, S_N1_D = 85, S_N2_G = 90, S_N2_D = 90, S_CAS = 270, S_NZ = 1, S_PACK_G = 1, S_PACK_D = 1}) do get_param_handle(k).v = v end
vol(300, {}) ligne("croisière, arrière") print("bruits courts en 5 minutes de croisière calme : "..#coups) voir("croisière calme : entre 3 et 25", #coups >= 3 and #coups <= 25, true)
-- répétition : rien ne doit revenir à l'oreille (28/12/2026). Mesure complète : outils/sons/regimes.lua et mesurer.mjs
do
	local function wav(nom) local f = assert(io.open("mod/Sounds/Effects/GlobalEye_FR/"..nom..".wav", "rb")) local b = f:read("*a") f:close()
		local function n(i, k) local v = 0 for j = k, 1, -1 do v = v * 256 + b:byte(i + j) end return v end
		local hz, N = n(24, 4), n(40, 4) / 2 local function x(i) local v = n(44 + 2 * (i % N), 2) return v > 32767 and v - 65536 or v end
		local marche = 0 for i = 1, 20000 do marche = marche + math.abs(x(i) - x(i - 1)) / 20000 end
		voir(nom..".wav : taille annoncée exacte", #b, 44 + 2 * N) voir(nom.." : raccord sans saut", math.abs(x(0) - x(-1)) < 5 * marche, true) return N / hz end
	local vus, durees = {}, {}
	for _, s in ipairs(S) do if s.joue then voir(s.nom..": un fichier par son, sinon écho", vus[s.nom], nil) vus[s.nom] = true end end
	for _, nom in ipairs({"reacteur_grave_1", "reacteur_grave_2", "reacteur_siffle_1", "reacteur_siffle_2", "air", "ventilation", "remous", "roulage", "apu"}) do durees[nom] = wav(nom) voir(nom.." : boucle d'au moins 30 s", durees[nom] >= 30, true) end wav("verins")
	voir("moteurs : durées différentes", durees.reacteur_grave_1 ~= durees.reacteur_grave_2 and durees.reacteur_siffle_1 ~= durees.reacteur_siffle_2, true)
	-- croisière stable : la hauteur flotte, mais par marches trop petites pour s'entendre
	local mini, maxi, avant, marche = {}, {}, {}, 0
	for _ = 1, 1200 do vol(0.05, {}) for _, s in ipairs(S) do if s.joue then local h = s.haut mini[s] = math.min(mini[s] or h, h) maxi[s] = math.max(maxi[s] or h, h) marche = math.max(marche, math.abs(h / (avant[s] or h) - 1)) avant[s] = h end end end
	for s in pairs(mini) do local d = maxi[s] / mini[s] - 1 voir(s.nom.." : hauteur qui flotte un peu", d > 0.0005 and d < 0.025, true) end voir("croisière : pas de marche de hauteur", marche < 0.0005, true)
	-- chez un équipier, N1 arrive par marches : le régime doit monter sans à-coups
	local h, bas, haut = nil, 9, 0 vol(1.65, {S_N1_G = 70}, true)
	local g for _, s in ipairs(S) do if s.nom == "reacteur_grave_1" then g = s end end
	for i = 1, 120 do local n = 70 - 5 * math.floor(i / 11) * 0.55 P.S_N1_G.v = n vol(0.05, {}) if i > 44 then local d = h - g.haut bas, haut = math.min(bas, d), math.max(haut, d) end h = g.haut end
	print(string.format("équipier, régime qui change : vitesse de la hauteur de 1 à %.1f", haut / bas)) voir("équipier : régime sans à-coups", bas > 0 and haut / bas < 2.5, true)
	vol(8, {S_N1_G = 85})
end
-- casque : étouffe tout, en douceur, et seulement le sien
do
	local nu = niveau(".") P.CDE_CASQUE_OP3.v = 1 vol(0.05, {}) voir("casque mis : pas de coupure nette", niveau(".") > nu - 4, true) vol(2, {}) local mis = niveau(".")
	voir("casque : environ 8 dB de moins", mis < nu - 6 and mis > nu - 10, true) print(string.format("casque : %.1f dB", mis - nu))
	P.CDE_CASQUE_OP3.v = 0 P.CDE_CASQUE_G = P.CDE_CASQUE_G or get_param_handle("CDE_CASQUE_G") P.CDE_CASQUE_G.v = 1 vol(2, {}) voir("casque reposé : bruit revenu", math.abs(niveau(".") - nu) < 1.5, true)
end
dofile("mod/Cockpit/Scripts/reglages_bruits.lua") for k in pairs(BRUITS) do BRUITS[k] = 0 end vol(2, {}) voir("réglages à 0 : muet", niveau("."), -99)
print(essais.." essais, "..fautes.." faute(s)")
