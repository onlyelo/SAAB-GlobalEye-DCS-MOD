-- Transpondeur militaire : modes 1, 2, 3/A, C et 4, IDENT, détresse. Chargé par Systems/radio.lua (place 1), qui garde le code du mode 3 (page ATC) et le bouton TCAS (veille, marche, altitude).
-- Publie : XPDR_ETAT (0 veille, 1 répond, 2 IDENT), XPDR_M1, _M2, _M3 (code répondu, -1 coupé), XPDR_MC (1 : donne l'altitude), XPDR_M4 (0 coupé, 1 répond, 2 en marche mais sans clé),
--   XPDR_CLE (1 : clé du mode 4 chargée), XPDR_URG (1 : détresse), XPDR_ALERTE (0 rien, 1 mode 4 demandé mais pas prêt, 2 en vol sans mode 4).
--   Page IFF (Ecrans/petits.lua et page_iff.lua) : XPDR_LIGNE (1 à 6), XPDR_ON1, _ON2, _ON3, XPDR_ACT1, _ACT2 (codes réglés), XPDR_ATT1, _ATT2 (codes préparés), XPDR_SEL4, XPDR_ATT4 (1 OFF, 2 ON, 3 HOLD, 4 ZERO).
-- Reçoit : NB_XPDR_DEMANDE (touches du clavier) : 1 IDENT, 2 mode 4 ON / HOLD, 3 détresse, 4 page de l'écran du bas.
-- Clé du mode 4 : chargée au sol, en laissant ON quelques secondes. ZERO l'efface tout de suite ; une coupure du courant l'efface aussi, sauf sur HOLD. En vol, on ne peut pas la recharger.
local CHARGE, COUPURE = 5, 3 -- secondes : chargement au sol, coupure de courant supportée
local X = {}
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local function publier(nom, v) if P[nom]:get() ~= v then P[nom]:set(v) end end
local LIGNES = 6 -- 1 mode 4, 2 mode 1, 3 mode 2, 4 mode 3, 5 mode C, 6 détresse
local M4 = {OFF = 1, ON = 2, HOLD = 3, ZERO = 4}
local ligne, m4, m4_att, altitude, urgence = 1, M4.ON, M4.HOLD, true, false
local cle, charge, coupure = true, 0, 0
-- codes en base 10 ; mode 1 : 00 à 73 (premier chiffre 0 à 7, second 0 à 3), donc 32 codes ; mode 2 et 3 : 0000 à 7777
local codes = {{act = 0, att = 0, on = false, nb = 32}, {act = 0, att = 0, on = false, nb = 4096}}
local mode3 = true
local function ecrire1(c) return math.floor(c / 4) * 10 + c % 4 end
local function ecrire4(c) return math.floor(c / 512) * 1000 + math.floor(c / 64) % 8 * 100 + math.floor(c / 8) % 8 * 10 + c % 8 end

function X.suivant() ligne = ligne % LIGNES + 1 end
function X.tourner(n, atc) -- prépare, sans rien changer à ce qui est émis
	local pas = math.abs(n) > 1 and (n > 0 and 1 or -1) or n
	if ligne == 1 then m4_att = (m4_att - 1 + pas) % 4 + 1
	elseif ligne == 2 then codes[1].att = (codes[1].att + (math.abs(n) > 1 and 4 * pas or n)) % codes[1].nb
	elseif ligne == 3 or ligne == 4 then
		local q = ligne == 3 and codes[2] or atc
		q.att = (q.att + (math.abs(n) > 1 and 64 * pas or n)) % 4096
	end
end
local function regler_m4(v)
	m4 = v
	if v == M4.ZERO then cle, charge = false, 0 end
	m4_att = v == M4.ON and M4.HOLD or M4.ON -- prochain choix proposé : jamais ZERO
end
function X.valider(atc) -- code neuf : il part et le mode s'allume ; même code : le mode s'allume ou se coupe
	if ligne == 1 then regler_m4(m4_att)
	elseif ligne <= 3 then
		local q = codes[ligne - 1]
		if q.att ~= q.act then q.act, q.on = q.att, true else q.on = not q.on end
	elseif ligne == 4 then mode3 = not mode3
	elseif ligne == 5 then altitude = not altitude
	else urgence = not urgence end
end
function X.ordres() -- vrai : IDENT demandé
	local d = P.NB_XPDR_DEMANDE:get()
	if d == 0 then return false end
	P.NB_XPDR_DEMANDE:set(0)
	if d == 2 then regler_m4(m4 == M4.ON and M4.HOLD or M4.ON)
	elseif d == 3 then urgence = not urgence
	elseif d == 4 then P.PAGE_BAS:set(P.PAGE_BAS:get() == 27 and 0 or 27) end
	return d == 1
end
function X.maj(dt, courant, selecteur, ident, atc)
	local sol = P.S_SOL_VOL:get() > 0.5
	coupure = courant and 0 or coupure + dt
	if coupure > COUPURE and m4 ~= M4.HOLD then cle = false end
	charge = courant and sol and m4 == M4.ON and not cle and charge + dt or 0
	if charge >= CHARGE then cle, charge = true, 0 end
	local repond = courant and (selecteur > 0 or urgence) -- la détresse répond même en veille
	publier("XPDR_ETAT", repond and (ident and 2 or 1) or 0)
	for k = 1, 2 do
		local q, f = codes[k], k == 1 and ecrire1 or ecrire4
		publier("XPDR_M"..k, q.on and f(q.act) or -1) publier("XPDR_ON"..k, q.on and 1 or 0) publier("XPDR_ACT"..k, f(q.act)) publier("XPDR_ATT"..k, f(q.att))
	end
	publier("XPDR_ON3", mode3 and 1 or 0) publier("XPDR_M3", urgence and 7700 or mode3 and ecrire4(atc.act) or -1)
	publier("XPDR_ONC", altitude and 1 or 0) publier("XPDR_MC", altitude and (selecteur >= 2 or urgence) and 1 or 0) -- TCAS sur ALT ou plus
	publier("XPDR_M4", m4 == M4.ON and (cle and 1 or 2) or 0) publier("XPDR_CLE", cle and 1 or 0)
	publier("XPDR_SEL4", m4) publier("XPDR_ATT4", m4_att) publier("XPDR_LIGNE", ligne) publier("XPDR_URG", urgence and 1 or 0)
	publier("XPDR_ALERTE", not courant and 0 or m4 == M4.ON and not cle and charge == 0 and 1 or not sol and (m4 ~= M4.ON or not repond) and 2 or 0)
end
X.maj(0, false, 0, false, {act = 1024})
P.NB_XPDR_DEMANDE:set(0)
return X
