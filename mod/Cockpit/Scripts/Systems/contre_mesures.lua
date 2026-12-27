-- Contre-mesures : leurres, paillettes, brouilleur. Appareil du jeu (classe avSimpleWeaponSystem) : lui seul peut larguer. Calculé à la place 1 ; les autres places reçoivent les valeurs.
-- Alimenté par l'interrupteur AUTOPROTECTION du plafond et la barre de secours ; largage interdit au sol.
-- Reçoit : NB_CM_DEMANDE (numéro d'ordre, remis à 0) : 1 larguer le programme (en SEMI : confirmer), 2 un leurre, 3 une paillette, 4 mode suivant, 5 programme suivant, 6 brouilleur.
--   Alerte : MAW_ETAT, MAW_REL, MAW_DIST, MAW_TYPE (détecteur de départ missile) et ESMk_ETAT = 3 (tir vu par l'écoute radar), publiés par Systems/mission.lua.
-- Publie : CM_MODE (0 OFF, 1 MAN, 2 SEMI, 3 AUTO), CM_PROG, CM_PROG_NOM, CM_LEURRES, CM_PAILLETTES, CM_BROUILLEUR (0 arrêt, 1 marche),
--   CM_ETAT (0 sans courant, 1 au sol, 2 prêt, 3 largage, 4 à confirmer, 5 vide, 6 mode OFF), CM_ALERTE (0 rien, 1 tir radar, 2 missile vu), CM_ALERTE_T (texte), CM_HEURE (direction 1 à 12),
--   CM_SON (nombre d'annonces) et CM_SON_N (numéro de la voix, jouée par Systems/alarmes.lua à toutes les places).
dofile(LockOn_Options.script_path.."reglages_contre_mesures.lua")
local C, dt = CONTRE_MESURES, 0.05
local appareil = GetSelf()
make_default_activity(dt)
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local function publier(nom, v) if P[nom]:get() ~= v then P[nom]:set(v) end end
local function valeur(nom) return tonumber(P[nom]:get()) or 0 end
local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "contre-mesures : "..t) end end
local VOIX = {missile = 13, confirmer = 14, bas = 15, vide = 16}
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

local function ejecter(quoi, nom, n)
	n = math.min(n, compte[quoi])
	for _ = 1, n do jeu(nom, 1, cote) cote = 1 - cote compte[quoi] = compte[quoi] - 1 end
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

local ORDRES = {
	function() if pret() and lancer(C.programmes[prog]) and alerte then confirmee = true end end,
	function() if pret() then salve(1, 0) end end,
	function() if pret() then salve(0, 1) end end,
	function() mode = (mode + 1) % 4 confirmee = false if mode == 0 then serie = nil end end, -- OFF arrête aussi un largage en cours
	function() prog = prog % #C.programmes + 1 end,
	function() if sous_tension() then brouille = not brouille end end,
}

-- ce qui nous menace : le missile vu d'abord, sinon l'émetteur qui tire
local function menace()
	if valeur("MAW_ETAT") > 1.5 then return 2, valeur("MAW_REL"), valeur("MAW_TYPE") == 1 and "MISSILE IR" or "MISSILE", valeur("MAW_DIST") end
	for k = 1, 12 do if valeur("ESM"..k.."_ETAT") > 2.5 then return 1, valeur("ESM"..k.."_REL"), "LAUNCH "..tostring(P["ESM"..k.."_NOM"]:get()):sub(1, 8) end end
end
local function surveiller()
	local s, rel, texte, dist = nil, nil, nil, nil
	if sous_tension() and valeur("S_SOL_VOL") < 0.5 then s, rel, texte, dist = menace() end
	if s then
		local h = math.floor((rel % 360) / 30 + 0.5) % 12
		publier("CM_HEURE", h == 0 and 12 or h)
		publier("CM_ALERTE_T", string.format(dist and "%s  %d H  %.1f NM" or "%s  %d H", texte, h == 0 and 12 or h, dist))
		if not alerte or s == 2 and sorte == 1 then
			if not alerte then series, prochaine, confirmee = 0, temps, false end
			annoncer(mode == 2 and VOIX.confirmer or VOIX.missile)
			dire("alerte, "..tostring(P.CM_ALERTE_T:get()))
		end
		alerte, sorte, fin_alerte = true, s, temps + C.tenue
	elseif alerte and temps > fin_alerte then alerte, sorte, confirmee = false, 0, false publier("CM_ALERTE_T", "---") end
	publier("CM_ALERTE", alerte and sorte or 0)
	-- AUTO : tout de suite, puis tant que la menace dure ; borné, pour ne pas vider les stocks sur une alerte qui reste
	if alerte and mode == 3 and pret() and not serie and temps >= prochaine and series < C.auto.series and lancer(C.programmes[prog]) then
		series, prochaine = series + 1, temps + C.auto.repos
	end
end
local function publier_tout()
	publier("CM_MODE", mode) publier("CM_PROG", prog) publier("CM_PROG_NOM", C.programmes[prog].nom)
	publier("CM_LEURRES", compte.leurres) publier("CM_PAILLETTES", compte.paillettes) publier("CM_BROUILLEUR", brouille and 1 or 0)
	local total = compte.leurres + compte.paillettes
	publier("CM_ETAT", not sous_tension() and 0 or mode == 0 and 6 or total <= 0 and 5 or valeur("S_SOL_VOL") > 0.5 and 1 or serie and 3 or alerte and mode == 2 and not confirmee and 4 or 2)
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
	publier_tout()
end
function SetCommand() end
P.NB_CM_DEMANDE:set(0) P.CM_SON:set(0) P.CM_SON_N:set(0) P.CM_ALERTE:set(0) P.CM_HEURE:set(12) P.CM_ALERTE_T:set("---")
publier_tout()
need_to_be_closed = false
