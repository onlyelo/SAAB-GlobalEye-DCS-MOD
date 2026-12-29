-- Contre-mesures : leurres, paillettes, brouilleur. Appareil du jeu (classe avSimpleWeaponSystem) : lui seul peut larguer. Calculé à la place 1 ; les autres places reçoivent les valeurs.
-- Alimenté par l'interrupteur AUTOPROTECTION du plafond et la barre de secours ; largage interdit au sol.
-- Reçoit : NB_CM_DEMANDE (numéro d'ordre, remis à 0) : 1 larguer le programme (en SEMI : confirmer), 2 un leurre, 3 une paillette, 4 mode suivant, 5 programme suivant, 6 brouilleur.
-- Panneau COUNTERMEASURES du pylône : rotatifs CDE_CM_SEL_MODE (0 à 0.3) et CDE_CM_SEL_PROG (0 à 0.5, un dixième par programme), appuis comptés NB_CM_TIR_PROG, NB_CM_TIR_LEURRE, NB_CM_TIR_PAILLETTE, NB_CM_BROUILLAGE. Une touche ou le poste 3 fait aussi tourner les rotatifs.
--   Alerte : MAW_ETAT, MAW_NB, MAW_REL, MAW_DIST, MAW_TYPE (puis MAW2_, MAW3_ : missiles suivants) et ESMk_ETAT = 3 (tir) ou 2 (verrouillage), ESMk_DIST, ESMk_AMI, publiés par Systems/mission.lua.
-- Publie : CM_MODE (0 OFF, 1 MAN, 2 SEMI, 3 AUTO), CM_PROG, CM_PROG_NOM, CM_LEURRES, CM_PAILLETTES, CM_BROUILLEUR (0 arrêt, 1 marche),
--   CM_ETAT (0 sans courant, 1 au sol, 2 prêt, 3 largage, 4 à confirmer, 5 vide, 6 mode OFF), CM_ALERTE (0 rien, 1 tir radar, 2 missile vu), CM_ALERTE_T (texte), CM_HEURE (direction 1 à 12),
--   CM_VERROU et CM_VERROU_T (verrouillé, personne n'a tiré), CM_CONSEIL (1 leurres, 2 paillettes, 3 les deux), _T, _R (raison), _OK (1 le programme choisi convient, 0 non, -1 stock vide),
--   CM_M1 à CM_M6 _ETAT (1 verrouillage, 2 tir, 3 missile), _REL, _DIST, _NOM ; CM_ECRAN et CM_ECRAN_N : page autoprotection à montrer (Systems/ecran_force.lua),
--   VOY_CM_TIR_PROG (allumé : à confirmer ou programme en cours), VOY_CM_TIR_LEURRE, VOY_CM_TIR_PAILLETTE (allumés une demi-seconde quand il en part), VOY_CM_BROUILLAGE ;
--   CM_SON (nombre d'annonces) et CM_SON_N (numéro de la voix, jouée par Systems/alarmes.lua à toutes les places).
dofile(LockOn_Options.script_path.."reglages_contre_mesures.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
local C, dt = CONTRE_MESURES, 0.05
local appareil = GetSelf()
make_default_activity(dt)
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local function publier(nom, v) if P[nom]:get() ~= v then P[nom]:set(v) end end
local function valeur(nom) return tonumber(P[nom]:get()) or 0 end
local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "contre-mesures : "..t) end end
local VOIX = {17, 18, 13, confirmer = 14, bas = 15, vide = 16, verrou = 19} -- 1 à 3 : missile, avec le conseil (leurres, paillettes, les deux)
local mode, prog, brouille, brouilleur_jeu = C.mode_depart, C.programme_depart, false, nil
local serie, cote, temps = nil, 0, 0
local alerte, fin_alerte, series, prochaine, confirmee, sorte = false, 0, 0, 0, false, 0
local compte = {leurres = C.stock, paillettes = C.stock} -- sert si le jeu ne donne pas son stock
local bas_dit, vide_dit = false, false
local refus = {}
local function jeu(nom, ...) -- appel du jeu, qui ne doit jamais arrêter le poste
	local f = appareil and appareil[nom]
	local ok, r = pcall(function(...) return f(appareil, ...) end, ...)
	if not ok and not refus[nom] then refus[nom] = true dire(nom.." refusé : "..tostring(r)) end
	return ok, r
end
local function stock(quoi, nom) local ok, n = jeu(nom) if ok and tonumber(n) then compte[quoi] = tonumber(n) end return compte[quoi] end
local function annoncer(n) publier("CM_SON_N", n) P.CM_SON:set(valeur("CM_SON") + 1) end

-- les rotatifs du panneau : le dernier geste gagne, qu'il vienne du rotatif, d'une touche ou du poste 3
local ROTATIFS = {mode = "CM_SEL_MODE", prog = "CM_SEL_PROG"}
local lu, parti = {mode = C.mode_depart, prog = C.programme_depart - 1}, {leurres = 0, paillettes = 0}
local function tourner(quoi, cran) pcall(function() GetDevice(devices["MISSION"]):performClickableAction(device_commands[ROTATIFS[quoi]], cran * 0.1, true) end) end
local function cran_neuf(quoi) -- le cran si le rotatif vient de bouger
	local n = math.floor(valeur("CDE_"..ROTATIFS[quoi]) * 10 + 0.5)
	if n ~= lu[quoi] then lu[quoi] = n return n end
end

local function ejecter(quoi, nom, n)
	n = math.min(n, compte[quoi])
	for _ = 1, n do jeu(nom, 1, cote) cote = 1 - cote compte[quoi] = compte[quoi] - 1 end
	if n > 0 then parti[quoi] = temps + 0.5 end
	return n
end
local function salve(l, p) return ejecter("leurres", "drop_flare", l) + ejecter("paillettes", "drop_chaff", p) end
local function lancer(p) -- vrai si quelque chose part
	if serie or compte.leurres * p.leurres + compte.paillettes * p.paillettes <= 0 then return false end
	serie = {p = p, reste = p.salves, t = 0}
	return true
end
local function sous_tension() return valeur("ALIM_BARRE_SEC") > 0.5 and valeur("CDE_AUTOPROTECTION") > 0.5 end
local function pret() return sous_tension() and valeur("S_SOL_VOL") < 0.5 and mode > 0 end

local function choisir_mode(m) mode = m confirmee = false if mode == 0 then serie = nil end end -- OFF arrête aussi un largage en cours
local ORDRES = {
	function() if pret() and lancer(C.programmes[prog]) and alerte then confirmee = true end end,
	function() if pret() then salve(1, 0) end end,
	function() if pret() then salve(0, 1) end end,
	function() choisir_mode((mode + 1) % 4) tourner("mode", mode) end,
	function() prog = prog % #C.programmes + 1 tourner("prog", prog - 1) end,
	function() if sous_tension() then brouille = not brouille end end,
}

local BOUTONS = {CM_TIR_PROG = 1, CM_TIR_LEURRE = 2, CM_TIR_PAILLETTE = 3, CM_BROUILLAGE = 6}
local appuis = {}
local function panneau()
	local m, p = cran_neuf("mode"), cran_neuf("prog")
	if m and m ~= mode then choisir_mode(m) end
	if p and C.programmes[p + 1] then prog = p + 1 end
	for nom, k in pairs(BOUTONS) do
		local n = valeur("NB_"..nom)
		if n > (appuis[nom] or 0) then ORDRES[k]() end
		appuis[nom] = n
	end
end

-- ce qui nous menace, le plus pressant d'abord : missiles vus, émetteurs qui tirent, émetteurs qui nous verrouillent (etat 3, 2, 1). dist en milles, 0 : inconnue.
local MENACES, vues, depuis = 6, {}, {}
local function relever()
	local l = {}
	if valeur("MAW_ETAT") > 1.5 then for k = 1, math.max(1, math.min(3, valeur("MAW_NB"))) do
		local q = "MAW"..(k > 1 and k or "").."_"
		local g = valeur(q.."TYPE")
		l[#l + 1] = {etat = 3, cle = "M"..k, rel = valeur(q.."REL"), dist = valeur(q.."DIST"), genre = g, texte = g == 1 and "MISSILE IR" or "MISSILE", nom = g == 1 and "IR" or "MSL"}
	end end
	local deja, tenus = {}, {} -- reconnus par leur nom et leur rang : la case d'un émetteur change quand la liste bouge
	for n = 3, 2, -1 do for k = 1, 12 do
		local q = "ESM"..k.."_"
		local e = math.floor(valeur(q.."ETAT") + 0.5)
		local nom = tostring(P[q.."NOM"]:get()):sub(1, 8)
		local cle = nom..n
		if e >= n then deja[cle] = (deja[cle] or 0) + 1 cle = cle.."/"..deja[cle] tenus[cle] = depuis[cle] or temps end
		if e == n and (n == 3 or valeur(q.."AMI") < 0.5 and temps - tenus[cle] >= C.verrou) then -- un ami qui nous éclaire ne menace pas ; un éclair de radar non plus
			l[#l + 1] = {etat = n - 1, cle = cle, rel = valeur(q.."REL"), dist = valeur(q.."DIST"), texte = (n == 3 and "LAUNCH " or "LOCKED ")..nom, nom = nom}
		end
	end end
	depuis = tenus
	return l
end
-- leurres (1), paillettes (2) ou les deux (3). Missile connu : selon son autodirecteur ; tir radar : paillettes ; sinon selon la distance, près leurres, loin paillettes.
local MOTS = {"FLARES", "CHAFF", "FLARES + CHAFF"}
local function conseil_pour(q)
	if q.genre == 1 then return 1, "IR MISSILE" elseif q.genre == 2 then return 2, "RADAR MISSILE" elseif q.etat == 2 then return 2, "RADAR LAUNCH" end
	if q.dist > 0 and q.dist < C.proche then return 1, "CLOSE RANGE" end
	return 2, q.dist > 0 and "LONG RANGE" or "RADAR LOCK"
end
local function conseiller(l)
	local n, raison
	for _, q in ipairs(l) do
		local c, r = conseil_pour(q)
		if not n then n, raison = c, r elseif q.etat >= 2 and c ~= n then n, raison = 3, "TWO KINDS" end
		if l[1].etat < 2 then break end -- verrouillés seulement : le premier compte
	end
	publier("CM_CONSEIL", n or 0) publier("CM_CONSEIL_T", MOTS[n] or "---") publier("CM_CONSEIL_R", raison or "---")
	if not n then return end
	local p, l_, p_ = C.programmes[prog], n ~= 2, n ~= 1
	publier("CM_CONSEIL_OK", (l_ and compte.leurres <= 0 or p_ and compte.paillettes <= 0) and -1 or (l_ and p.leurres <= 0 or p_ and p.paillettes <= 0) and 0 or 1) -- -1 vide, 0 le programme choisi n'en a pas, 1 bon
	return n
end
local fin_ecran, voix_verrou = 0, -99
local function heure_de(rel) local h = math.floor((rel % 360) / 30 + 0.5) % 12 return h == 0 and 12 or h end
local function phrase(q) return string.format(q.dist > 0 and "%s  %d H  %.1f NM" or "%s  %d H", q.texte, heure_de(q.rel), q.dist) end
local function surveiller()
	local l = sous_tension() and valeur("S_SOL_VOL") < 0.5 and relever() or {}
	local conseil = (l[1] and l[1].etat >= 2 or not alerte) and conseiller(l) or 0 -- fin d'alerte : le conseil reste celui du missile
	local tir, neuf, montrer = false, false, false -- neuf : une menace pas vue depuis C.tenue secondes
	for _, q in ipairs(l) do
		if temps - (vues[q.cle] or -99) > C.tenue then montrer = true if q.etat >= 2 then neuf = true end end
		vues[q.cle] = temps
		if q.etat >= 2 then tir = true end
	end
	local d = l[1]
	if tir then
		local s = d.etat == 3 and 2 or 1
		publier("CM_HEURE", heure_de(d.rel)) publier("CM_ALERTE_T", phrase(d))
		if not alerte or neuf then
			series, prochaine, confirmee = 0, temps, false
			annoncer(mode == 2 and VOIX.confirmer or VOIX[conseil])
			dire("alerte, "..tostring(P.CM_ALERTE_T:get())..", "..MOTS[conseil])
		end
		alerte, sorte, fin_alerte = true, s, temps + C.tenue
	elseif alerte and temps > fin_alerte then alerte, sorte, confirmee = false, 0, false publier("CM_ALERTE_T", "---") end
	publier("CM_ALERTE", alerte and sorte or 0)
	local v = d and d.etat == 1 and not alerte
	publier("CM_VERROU", v and 1 or 0) publier("CM_VERROU_T", v and phrase(d) or "---")
	if v and montrer and temps - voix_verrou > C.voix_verrou then voix_verrou = temps annoncer(VOIX.verrou) dire(phrase(d)) end
	-- directions, dessinées sur la page SELF PROTECTION et sur la page ESM
	for k = 1, MENACES do
		local q, M = l[k], "CM_M"..k.."_"
		publier(M.."ETAT", q and q.etat or 0)
		if q then publier(M.."REL", q.rel) publier(M.."DIST", q.dist) publier(M.."NOM", q.nom) end
	end
	-- page montrée d'office : Systems/ecran_force.lua
	if d then fin_ecran = temps + C.ecran.reste end
	if montrer and C.ecran.auto then P.CM_ECRAN_N:set(valeur("CM_ECRAN_N") + 1) end
	publier("CM_ECRAN", C.ecran.auto and temps < fin_ecran and 1 or 0)
	-- AUTO : tout de suite, puis tant que la menace dure ; borné, pour ne pas vider les stocks sur une alerte qui reste. Une menace de plus, ou le missile enfin vu, remet le compte à zéro.
	if alerte and mode == 3 and pret() and not serie and temps >= prochaine and series < C.auto.series and lancer(C.programmes[prog]) then
		series, prochaine = series + 1, temps + (sorte == 2 and C.auto.repos or C.auto.repos_radar)
	end
end
local function publier_tout()
	publier("CM_MODE", mode) publier("CM_PROG", prog) publier("CM_PROG_NOM", C.programmes[prog].nom)
	publier("CM_LEURRES", compte.leurres) publier("CM_PAILLETTES", compte.paillettes) publier("CM_BROUILLEUR", brouille and 1 or 0)
	local total = compte.leurres + compte.paillettes
	publier("CM_ETAT", not sous_tension() and 0 or mode == 0 and 6 or total <= 0 and 5 or valeur("S_SOL_VOL") > 0.5 and 1 or serie and 3 or alerte and mode == 2 and not confirmee and 4 or 2)
end

local function voyants()
	local e = valeur("CM_ETAT")
	publier("VOY_CM_TIR_PROG", (e == 3 or e == 4 and temps % 0.6 < 0.35) and 1 or 0) publier("VOY_CM_BROUILLAGE", brouille and 1 or 0)
	publier("VOY_CM_TIR_LEURRE", parti.leurres > temps and 1 or 0) publier("VOY_CM_TIR_PAILLETTE", parti.paillettes > temps and 1 or 0)
end

function post_initialize()
	stock("leurres", "get_flare_count") stock("paillettes", "get_chaff_count")
	dire(string.format("%d leurres, %d paillettes%s", compte.leurres, compte.paillettes, next(refus) and ", stock compté ici" or ""))
end
function update()
	if valeur("INVITE") > 0.5 then serie = nil return end
	temps = temps + dt
	local d = valeur("NB_CM_DEMANDE")
	if d ~= 0 then P.NB_CM_DEMANDE:set(0) if ORDRES[d] then ORDRES[d]() end end
	panneau()
	surveiller()
	if serie and not pret() then serie = nil end
	if serie then
		serie.t = serie.t - dt
		if serie.t <= 0.001 then
			local n = salve(serie.p.leurres, serie.p.paillettes)
			serie.reste, serie.t = serie.reste - 1, serie.p.pas
			if n == 0 or serie.reste <= 0 then serie = nil end
		end
	elseif math.floor(temps) ~= math.floor(temps - dt) then stock("leurres", "get_flare_count") stock("paillettes", "get_chaff_count") end -- une fois par seconde : recomplété au sol
	if brouille and not sous_tension() then brouille = false end
	if brouilleur_jeu ~= brouille then brouilleur_jeu = brouille jeu("set_ECM_status", brouille) end
	local mini = math.min(compte.leurres, compte.paillettes)
	if mini > C.bas then bas_dit = false elseif not bas_dit then bas_dit = true if mini > 0 then annoncer(VOIX.bas) end end
	if mini > 0 then vide_dit = false elseif not vide_dit then vide_dit = true annoncer(VOIX.vide) end
	publier_tout() voyants()
end
function SetCommand() end
P.NB_CM_DEMANDE:set(0) P.CM_SON:set(0) P.CM_SON_N:set(0) P.CM_ALERTE:set(0) P.CM_HEURE:set(12) P.CM_ECRAN:set(0) P.CM_ECRAN_N:set(0) P.CM_VERROU:set(0) P.CM_CONSEIL:set(0) P.CM_CONSEIL_OK:set(1)
for _, k in ipairs({"CM_ALERTE_T", "CM_VERROU_T", "CM_CONSEIL_T", "CM_CONSEIL_R"}) do P[k]:set("---") end
for k = 1, MENACES do P["CM_M"..k.."_ETAT"]:set(0) P["CM_M"..k.."_REL"]:set(0) P["CM_M"..k.."_DIST"]:set(0) P["CM_M"..k.."_NOM"]:set("---") end
publier_tout()
need_to_be_closed = false
