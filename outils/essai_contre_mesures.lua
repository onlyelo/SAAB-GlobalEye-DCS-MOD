-- Essai hors jeu des contre-mesures : "/g/DCS World/bin/luae.exe" outils/essai_contre_mesures.lua
local S, essais, fautes = "mod/Cockpit/Scripts/", 0, 0
LockOn_Options = {script_path = S}
local function voir(titre, lu, attendu) essais = essais + 1 if lu ~= attendu then fautes = fautes + 1 print("FAUTE "..titre.." : "..tostring(lu).." au lieu de "..tostring(attendu)) end end
local function avion(jeu_muet) -- un poste neuf ; jeu_muet : les fonctions du jeu n'existent pas
	local E, P = setmetatable({}, {__index = _G}), {}
	local J = {leurres = 120, paillettes = 120, tirs = {}, cotes = {[0] = 0, 0}, temps = 0}
	E.get_param_handle = function(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
	E.make_default_activity = function() end
	E.dofile = function(f) local l = assert(loadfile(f)) setfenv(l, E) l() end
	local D = {}
	if not jeu_muet then
		local function larguer(quoi) return function(_, n, c) assert(n == 1 and (c == 0 or c == 1)) assert(J[quoi] > 0, "stock négatif") J[quoi] = J[quoi] - n J.cotes[c] = J.cotes[c] + 1 J.tirs[#J.tirs + 1] = {t = J.temps, quoi = quoi} end end
		D.drop_flare, D.drop_chaff = larguer("leurres"), larguer("paillettes")
		D.get_flare_count, D.get_chaff_count = function() return J.leurres end, function() return J.paillettes end
		D.set_ECM_status = function(_, v) assert(type(v) == "boolean") J.ecm = v end
	end
	E.GetSelf = function() return D end
	E.get_param_handle("CDE_CM_SEL_MODE"):set(0.1) E.get_param_handle("CDE_CM_SEL_PROG"):set(0.2) -- rotatifs au départ
	if not jeu_muet then -- le geste du script fait tourner le rotatif du poste
		E.devices = {MISSION = 1}
		E.GetDevice = function(d) assert(d == 1) return {performClickableAction = function(_, id, v) for n, k in pairs(E.device_commands) do if k == id then E.get_param_handle("CDE_"..n):set(v) end end end} end
	end
	E.dofile(S.."Systems/contre_mesures.lua")
	local A = {J = J}
	function A.v(n) return P[n] and P[n].v end
	function A.poser(n, x) E.get_param_handle(n):set(x) end
	function A.passer(s) for _ = 1, math.floor(s * 20 + 0.5) do J.temps = J.temps + 0.05 E.update() end end
	function A.ordre(k, s) A.poser("NB_CM_DEMANDE", k) A.passer(s or 0.05) end
	function A.partis() return 240 - J.leurres - J.paillettes end
	E.post_initialize()
	A.poser("ALIM_BARRE_SEC", 1) A.poser("CDE_AUTOPROTECTION", 1) A.passer(0.1)
	return A
end
local PROGRAMME = 16 -- MIXED : 4 salves de 2 et 2
do
	local A = avion()
	voir("départ : MAN", A.v("CM_MODE"), 1) voir("départ : MIXED", A.v("CM_PROG_NOM"), "MIXED") voir("départ : stock", A.v("CM_LEURRES") + A.v("CM_PAILLETTES"), 240) voir("départ : prêt", A.v("CM_ETAT"), 2)
	A.ordre(1) voir("MAN : largage", A.v("CM_ETAT"), 3) A.passer(4) voir("MAN : un programme", A.partis(), PROGRAMME) voir("MAN : des deux côtés", A.J.cotes[0], A.J.cotes[1]) voir("MAN : durée", math.abs(A.J.tirs[PROGRAMME].t - A.J.tirs[1].t - 1.5) < 0.06, true)
	voir("MAN : stock affiché", A.v("CM_LEURRES"), 112)
	A.ordre(1) A.ordre(1) A.passer(4) voir("deux appuis pendant un largage : un seul programme", A.partis(), 2 * PROGRAMME)
	A.ordre(2, 1) A.ordre(3, 1) voir("un leurre, une paillette", A.partis(), 2 * PROGRAMME + 2)
	A.poser("S_SOL_VOL", 1) A.ordre(1, 3) voir("au sol : rien", A.partis(), 2 * PROGRAMME + 2) voir("au sol : dit", A.v("CM_ETAT"), 1) A.J.leurres, A.J.paillettes = 120, 120 A.passer(1.5) voir("au sol : recomplété", A.v("CM_LEURRES"), 120) A.poser("S_SOL_VOL", 0)
	A.poser("CDE_AUTOPROTECTION", 0) A.ordre(1, 3) voir("coupé : rien", A.partis(), 0) voir("coupé : dit", A.v("CM_ETAT"), 0) A.poser("CDE_AUTOPROTECTION", 1)
	A.poser("ESM4_ETAT", 3) A.poser("ESM4_NOM", "SA-10") A.poser("ESM4_REL", -90) A.passer(3) voir("MAN : une alerte ne largue pas", A.partis(), 0) voir("alerte radar", A.v("CM_ALERTE"), 1) voir("alerte : texte", A.v("CM_ALERTE_T"), "LAUNCH SA-10  9 H") voir("alerte : voix", A.v("CM_SON_N"), 13) voir("alerte : une seule voix", A.v("CM_SON"), 1)
	A.poser("ESM4_ETAT", 2) A.passer(1) A.poser("ESM4_ETAT", 3) A.passer(1) voir("alerte qui clignote : une seule", A.v("CM_SON"), 1) A.poser("ESM4_ETAT", 0) A.passer(3) voir("alerte finie", A.v("CM_ALERTE"), 0) voir("texte vidé", A.v("CM_ALERTE_T"), "---")
	A.ordre(6) voir("brouilleur : jeu", A.J.ecm, true) voir("brouilleur : affiché", A.v("CM_BROUILLEUR"), 1) A.poser("ALIM_BARRE_SEC", 0) A.passer(0.2) voir("brouilleur : coupé avec le courant", A.J.ecm, false) A.poser("ALIM_BARRE_SEC", 1) A.passer(1) voir("brouilleur : ne repart pas seul", A.J.ecm, false)
	A.ordre(5) voir("programme suivant", A.v("CM_PROG_NOM"), "HEAVY") A.ordre(5) voir("programme : retour au premier", A.v("CM_PROG_NOM"), "FLARES") A.ordre(1, 4) voir("FLARES : que des leurres", A.J.paillettes, 120) voir("FLARES : 8", A.J.leurres, 112)
end
do -- SEMI
	local A = avion() A.ordre(4) voir("mode SEMI", A.v("CM_MODE"), 2)
	A.poser("MAW_ETAT", 2) A.poser("MAW_TYPE", 1) A.poser("MAW_REL", 178) A.poser("MAW_DIST", 3.2) A.passer(3)
	voir("SEMI : attend", A.partis(), 0) voir("SEMI : demande", A.v("CM_ETAT"), 4) voir("SEMI : voix", A.v("CM_SON_N"), 14) voir("missile : texte", A.v("CM_ALERTE_T"), "MISSILE IR  6 H  3.2 NM")
	A.ordre(1, 4) voir("SEMI : confirmé, largue", A.partis(), PROGRAMME) voir("SEMI : ne redemande pas pour la même", A.v("CM_ETAT"), 2)
	A.poser("MAW_ETAT", 1) A.passer(3) A.poser("MAW_ETAT", 2) A.passer(0.1) voir("SEMI : missile suivant, redemande", A.v("CM_ETAT"), 4)
	A.poser("MAW_ETAT", 1) A.passer(3) voir("SEMI : missile perdu, ne demande plus", A.v("CM_ETAT"), 2)
end
do -- AUTO
	local A = avion() A.ordre(4) A.ordre(4) voir("mode AUTO", A.v("CM_MODE"), 3) A.passer(5) voir("AUTO : sans menace, rien", A.partis(), 0)
	A.poser("ESM1_ETAT", 2) A.passer(5) voir("AUTO : poursuite radar, rien", A.partis(), 0)
	A.poser("ESM1_ETAT", 3) A.poser("ESM1_NOM", "SA-6") A.passer(0.1) voir("AUTO : part tout de suite", A.partis() > 0, true) A.passer(4) voir("AUTO : un programme", A.partis(), PROGRAMME) A.passer(5) voir("AUTO : menace qui dure, un deuxième", A.partis(), 2 * PROGRAMME)
	A.passer(120) voir("AUTO : borné", A.partis(), 5 * PROGRAMME)
	A.poser("ESM1_ETAT", 0) A.passer(3) A.poser("ESM1_ETAT", 3) A.passer(0.1) A.ordre(4) voir("OFF", A.v("CM_MODE"), 0) local n = A.partis() A.passer(20) voir("OFF : arrête tout", A.partis(), n) A.ordre(1, 3) voir("OFF : la touche ne fait rien", A.partis(), n) voir("OFF : dit", A.v("CM_ETAT"), 6)
	A.poser("INVITE", 1) A.ordre(4, 1) voir("place invitée : ne calcule rien", A.v("CM_MODE"), 0)
end
do -- panneau du pylône
	local A = avion() local function presser(n) A.poser("NB_"..n, (A.v("NB_"..n) or 0) + 1) A.passer(0.1) end
	local function cran(n) return math.floor(A.v("CDE_CM_SEL_"..n) * 10 + 0.5) end
	A.poser("CDE_CM_SEL_PROG", 0) A.passer(0.1) voir("rotatif : FLARES", A.v("CM_PROG_NOM"), "FLARES") presser("CM_TIR_PROG") voir("PGM : allumé", A.v("VOY_CM_TIR_PROG"), 1) A.passer(4) voir("PGM : 8 leurres", A.J.leurres, 112) voir("PGM : pas de paillette", A.J.paillettes, 120) voir("PGM : éteint", A.v("VOY_CM_TIR_PROG"), 0)
	presser("CM_TIR_LEURRE") voir("FLARE : un", A.J.leurres, 111) voir("FLARE : allumé", A.v("VOY_CM_TIR_LEURRE"), 1) A.passer(1) voir("FLARE : éteint", A.v("VOY_CM_TIR_LEURRE"), 0) presser("CM_TIR_PAILLETTE") voir("CHAFF : une", A.J.paillettes, 119) voir("CHAFF : pas de leurre", A.J.leurres, 111)
	presser("CM_BROUILLAGE") voir("JAMMER : marche", A.J.ecm, true) voir("JAMMER : allumé", A.v("VOY_CM_BROUILLAGE"), 1) presser("CM_BROUILLAGE") voir("JAMMER : arrêt", A.J.ecm, false)
	A.ordre(4) A.passer(0.1) voir("touche : le rotatif MODE suit", cran("MODE"), 2) voir("touche : SEMI", A.v("CM_MODE"), 2) A.ordre(5) A.passer(0.1) voir("touche : le rotatif PROGRAM suit", cran("PROG"), 1) voir("touche : CHAFF", A.v("CM_PROG_NOM"), "CHAFF")
	A.poser("CDE_CM_SEL_MODE", 0) A.passer(0.1) voir("rotatif : OFF", A.v("CM_MODE"), 0) local n = A.partis() presser("CM_TIR_PROG") presser("CM_TIR_LEURRE") A.passer(3) voir("OFF : les boutons ne font rien", A.partis(), n)
	for k = 1, 3 do A.poser("CDE_CM_SEL_MODE", k * 0.1) A.passer(0.1) voir("rotatif MODE cran "..k, A.v("CM_MODE"), k) end for k = 0, 3 do A.poser("CDE_CM_SEL_PROG", k * 0.1) A.passer(0.1) voir("rotatif PROGRAM cran "..k, A.v("CM_PROG"), k + 1) end
	A.poser("S_SOL_VOL", 1) A.passer(0.1) n = A.partis() presser("CM_TIR_LEURRE") presser("CM_TIR_PROG") A.passer(3) voir("au sol : les boutons ne font rien", A.partis(), n)
end
do -- stock vide
	local A = avion() for _ = 1, 40 do A.ordre(1, 3) end
	voir("vide : tout est parti, jamais plus", A.partis(), 240) voir("vide : dit", A.v("CM_ETAT"), 5) voir("vide : voix", A.v("CM_SON_N"), 16) voir("vide : deux voix", A.v("CM_SON"), 2)
	A = avion(true) A.ordre(1, 4) A.ordre(6, 1) voir("jeu muet : pas d'erreur, stock compté", A.v("CM_LEURRES"), 112)
end
print(essais.." essais, "..fautes.." faute(s)") os.exit(fautes == 0 and 0 or 1)
