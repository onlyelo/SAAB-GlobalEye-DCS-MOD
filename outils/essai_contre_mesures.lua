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
	A.poser("ESM4_ETAT", 3) A.poser("ESM4_NOM", "SA-10") A.poser("ESM4_REL", -90) A.passer(3) voir("MAN : une alerte ne largue pas", A.partis(), 0) voir("alerte radar", A.v("CM_ALERTE"), 1) voir("alerte : texte", A.v("CM_ALERTE_T"), "LAUNCH SA-10  9 H") voir("alerte : voix", A.v("CM_SON_N"), 18) voir("alerte : une seule voix", A.v("CM_SON"), 1)
	A.poser("ESM4_ETAT", 2) A.passer(1) A.poser("ESM4_ETAT", 3) A.passer(1) voir("alerte qui clignote : une seule", A.v("CM_SON"), 1) A.poser("ESM4_ETAT", 0) A.passer(3) voir("alerte finie", A.v("CM_ALERTE"), 0) voir("texte vidé", A.v("CM_ALERTE_T"), "---")
	A.ordre(6) voir("brouilleur : jeu", A.J.ecm, true) voir("brouilleur : affiché", A.v("CM_BROUILLEUR"), 1) A.poser("ALIM_BARRE_SEC", 0) A.passer(0.2) voir("brouilleur : coupé avec le courant", A.J.ecm, false) A.poser("ALIM_BARRE_SEC", 1) A.passer(1) voir("brouilleur : ne repart pas seul", A.J.ecm, false)
	A.ordre(5) voir("programme suivant", A.v("CM_PROG_NOM"), "HEAVY") A.ordre(5) voir("cinquième programme", A.v("CM_PROG_NOM"), "PREVENT") A.ordre(5) voir("sixième programme", A.v("CM_PROG_NOM"), "CORRIDOR") A.ordre(5) voir("programme : retour au premier", A.v("CM_PROG_NOM"), "FLARES") A.ordre(1, 4) voir("FLARES : que des leurres", A.J.paillettes, 120) voir("FLARES : 8", A.J.leurres, 112)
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
	A.poser("ESM1_ETAT", 3) A.poser("ESM1_NOM", "SA-6") A.passer(0.1) voir("AUTO : part tout de suite", A.partis() > 0, true) A.passer(4) voir("AUTO : un programme", A.partis(), PROGRAMME) A.passer(8) voir("AUTO : menace qui dure, un deuxième", A.partis(), 2 * PROGRAMME)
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
	for k = 1, 3 do A.poser("CDE_CM_SEL_MODE", k * 0.1) A.passer(0.1) voir("rotatif MODE cran "..k, A.v("CM_MODE"), k) end for k = 0, 5 do A.poser("CDE_CM_SEL_PROG", k * 0.1) A.passer(0.1) voir("rotatif PROGRAM cran "..k, A.v("CM_PROG"), k + 1) end
	A.poser("S_SOL_VOL", 1) A.passer(0.1) n = A.partis() presser("CM_TIR_LEURRE") presser("CM_TIR_PROG") A.passer(3) voir("au sol : les boutons ne font rien", A.partis(), n)
end
do -- menaces, conseil, page montrée d'office
	local A = avion() local function esm(k, etat, nom, rel, dist, ami) for c, x in pairs({ETAT = etat, NOM = nom or "SA-6", REL = rel or 0, DIST = dist or 0, AMI = ami or 0}) do A.poser("ESM"..k.."_"..c, x) end end
	local function maw(...) local l = {...} A.poser("MAW_ETAT", #l > 0 and 2 or 1) A.poser("MAW_NB", #l) for k = 1, 3 do local q, m = "MAW"..(k > 1 and k or "").."_", l[k] or {0, 0, 0} A.poser(q.."TYPE", m[1]) A.poser(q.."REL", m[2]) A.poser(q.."DIST", m[3]) end end
	esm(1, 1) A.passer(2) voir("recherche : rien", A.v("CM_ECRAN") + A.v("CM_VERROU") + A.v("CM_CONSEIL"), 0)
	esm(1, 2, "SA-6", 90, 20) A.passer(0.3) voir("éclair de radar : rien", A.v("CM_VERROU"), 0) A.passer(0.5)
	voir("verrouillé : dit", A.v("CM_VERROU_T"), "LOCKED SA-6  3 H  20.0 NM") voir("verrouillé : page demandée", A.v("CM_ECRAN") + A.v("CM_ECRAN_N"), 2) voir("verrouillé : voix", A.v("CM_SON_N"), 19) voir("verrouillé : pas une alerte de tir", A.v("CM_ALERTE"), 0)
	voir("verrouillé de loin : paillettes", A.v("CM_CONSEIL_T"), "CHAFF") voir("verrouillé : direction", A.v("CM_M1_REL"), 90) voir("verrouillé : ambre", A.v("CM_M1_ETAT"), 1)
	A.passer(20) voir("verrouillage qui dure : une seule fois", A.v("CM_ECRAN_N") + A.v("CM_SON"), 2) esm(1, 2, "SA-6", 90, 3) A.passer(0.1) voir("verrouillé de près : leurres", A.v("CM_CONSEIL_T"), "FLARES")
	esm(1, 3, "SA-6", 90, 3) A.passer(0.1) voir("tir : page demandée de nouveau", A.v("CM_ECRAN_N"), 2) voir("tir radar : paillettes, même de près", A.v("CM_CONSEIL_T"), "CHAFF") voir("tir : voix paillettes", A.v("CM_SON_N"), 18) voir("tir : plus de bandeau ambre", A.v("CM_VERROU"), 0) voir("tir : rouge", A.v("CM_M1_ETAT"), 2)
	maw({1, 180, 2}) A.passer(0.1) voir("missile infrarouge en plus : les deux", A.v("CM_CONSEIL"), 3) voir("missile : d'abord", A.v("CM_ALERTE_T"), "MISSILE IR  6 H  2.0 NM") voir("missile : distance", A.v("CM_M1_DIST"), 2) voir("les deux directions", A.v("CM_M2_NOM"), "SA-6")
	esm(1, 0) A.passer(0.1) voir("missile infrarouge : leurres", A.v("CM_CONSEIL_T"), "FLARES") A.passer(3) maw({0, 10, 2}) A.passer(0.1) voir("missile inconnu et proche : leurres", A.v("CM_CONSEIL_T"), "FLARES") maw({0, 10, 7}) A.passer(0.1) voir("missile inconnu et loin : paillettes", A.v("CM_CONSEIL_T"), "CHAFF") voir("raison", A.v("CM_CONSEIL_R"), "LONG RANGE")
	maw({2, 10, 4}, {1, -60, 6}) A.passer(0.1) voir("deux missiles, deux sortes", A.v("CM_CONSEIL_T"), "FLARES + CHAFF") voir("MIXED convient", A.v("CM_CONSEIL_OK"), 1) A.ordre(5) A.ordre(5) voir("FLARES ne suffit pas", A.v("CM_CONSEIL_OK"), 0) A.ordre(5) maw({2, 10, 4}) A.passer(0.1) voir("CHAFF convient", A.v("CM_CONSEIL_OK"), 1)
	A.J.paillettes = 0 A.passer(1.5) voir("plus de paillettes : dit", A.v("CM_CONSEIL_OK"), -1)
	maw() A.passer(5) voir("fin : la page reste un peu", A.v("CM_ECRAN"), 1) voir("fin : plus de conseil", A.v("CM_CONSEIL"), 0) voir("fin : plus de direction", A.v("CM_M1_ETAT"), 0) A.passer(4) voir("fin : page rendue", A.v("CM_ECRAN"), 0)
	esm(2, 2, "F-16C", 0, 0, 1) A.passer(2) voir("un ami nous éclaire : rien", A.v("CM_ECRAN"), 0) esm(2, 3, "F-16C", 0, 0, 1) A.passer(0.1) voir("un ami nous tire dessus : alerte", A.v("CM_ALERTE"), 1)
	A.poser("S_SOL_VOL", 1) A.passer(12) voir("au sol : rien", A.v("CM_ECRAN"), 0)
end
do -- la liste des émetteurs bouge : le même tireur change de case, ce n'est pas une nouvelle menace
	local A = avion() A.poser("ESM1_ETAT", 1) A.poser("ESM1_NOM", "PERRY") A.poser("ESM2_ETAT", 3) A.poser("ESM2_NOM", "Su-27") A.passer(0.2) local n = A.v("CM_SON")
	A.poser("ESM1_ETAT", 3) A.poser("ESM1_NOM", "Su-27") A.poser("ESM2_ETAT", 1) A.poser("ESM2_NOM", "PERRY") A.passer(0.2) voir("même tireur, autre case : pas de nouvelle alerte", A.v("CM_SON"), n)
	A.poser("ESM2_ETAT", 3) A.poser("ESM2_NOM", "Su-27") A.passer(0.2) voir("deuxième tireur du même type : nouvelle alerte", A.v("CM_SON"), n + 1)
end
do -- AUTO : menaces qui se suivent
	local A = avion() A.ordre(4) A.ordre(4) A.poser("ESM1_ETAT", 3) A.poser("ESM1_NOM", "SA-10") A.passer(60) voir("AUTO : tir lointain, encore en réserve à la minute", A.partis(), 5 * PROGRAMME) A.passer(30)
	A.poser("MAW_ETAT", 2) A.poser("MAW_NB", 1) A.poser("MAW_TYPE", 2) A.poser("MAW_DIST", 6) A.passer(0.1) voir("AUTO : missile enfin vu, ça repart", A.partis() > 5 * PROGRAMME, true) A.passer(4)
	A.passer(60) local n = A.partis() A.poser("MAW_NB", 2) A.poser("MAW2_DIST", 7) A.passer(0.1) voir("AUTO : deuxième missile, ça repart", A.partis() > n, true)
	for p, q in ipairs({{"FLARES", 8, 0}, {"CHAFF", 0, 8}, {"MIXED", 8, 8}, {"HEAVY", 24, 24}, {"PREVENT", 10, 0}, {"CORRIDOR", 0, 24}}) do -- le programme choisi part bien, seul, une fois par menace courte
		local B = avion() B.poser("CDE_CM_SEL_MODE", 0.3) B.poser("CDE_CM_SEL_PROG", (p - 1) * 0.1) B.passer(0.1) B.poser("MAW_ETAT", 2) B.poser("MAW_TYPE", 1) B.passer(1) B.poser("MAW_ETAT", 1) B.passer(p > 4 and 24 or 5)
		voir("AUTO "..q[1].." : nom", B.v("CM_PROG_NOM"), q[1]) voir("AUTO "..q[1].." : leurres", 120 - B.J.leurres, q[2]) voir("AUTO "..q[1].." : paillettes", 120 - B.J.paillettes, q[3])
	end
end
do -- Systems/ecran_force.lua : l'équipage garde la main
	local V = {CM_ECRAN = 0, CM_ECRAN_N = 0} local E = setmetatable({get_param_handle = function(n) return {get = function() return V[n] end} end}, {__index = _G})
	local l = assert(loadfile(S.."Systems/ecran_force.lua")) setfenv(l, E)
	local page = 5 local f = l()(function() return page end, function(n) page = n end, 26) f() voir("page : rien sans menace", page, 5)
	V.CM_ECRAN, V.CM_ECRAN_N = 1, 1 f() voir("page : montrée", page, 26) V.CM_ECRAN = 0 f() voir("page : rendue", page, 5)
	V.CM_ECRAN, V.CM_ECRAN_N = 1, 2 f() page = 0 f() f() voir("page : quittée, on n'insiste pas", page, 0) V.CM_ECRAN_N = 3 f() voir("page : menace suivante", page, 26) f() V.CM_ECRAN_N = 4 f() V.CM_ECRAN = 0 f() voir("page : la bonne revient", page, 0)
	page = 26 V.CM_ECRAN, V.CM_ECRAN_N = 1, 5 f() V.CM_ECRAN = 0 f() voir("page : déjà là, elle reste", page, 26)
end
do -- stock vide
	local A = avion() for _ = 1, 40 do A.ordre(1, 3) end
	voir("vide : tout est parti, jamais plus", A.partis(), 240) voir("vide : dit", A.v("CM_ETAT"), 5) voir("vide : voix", A.v("CM_SON_N"), 16) voir("vide : deux voix", A.v("CM_SON"), 2)
	A = avion(true) A.ordre(1, 4) A.ordre(6, 1) voir("jeu muet : pas d'erreur, stock compté", A.v("CM_LEURRES"), 112)
end
print(essais.." essais, "..fautes.." faute(s)") os.exit(fautes == 0 and 0 or 1)
