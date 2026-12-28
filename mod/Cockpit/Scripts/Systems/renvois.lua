-- Fonctions sans bouton à elles : le vrai Global 6000 n'a pas ces boutons, un autre s'en charge. Appelé par Systems/commun.lua dans chaque système.
-- Une commande « virtuel = true » (outils/generer_cockpit.mjs) garde sa valeur CDE_, son numéro et son effet, mais n'a plus de pièce à cliquer dans le poste.
--   ENGINE RUN sur ON lance le démarreur ; START sur L CRANK ou R CRANK brasse sans allumer.  Tirer une poignée FIRE vide aussi une bouteille s'il y a le feu.
--   BATT MASTER sur ON aligne les centrales et ouvre l'oxygène.  Moteur en marche : les sondes chauffent.  ELT : balise.  Micro sur MASK : masque porté.
--   TUNE sur VHF2 121.5 : les deux radios sur les fréquences de détresse.  TEST des écrans latéraux : voyants, feu, décrochage, sol, fuite d'air, à la suite.
--   CNTL des mêmes écrans : disjoncteurs réarmés.  AFT CABIN règle aussi la cabine de repos.  Éclairage de la planche gauche : bandeau compris.
--   Porte du poste : LOCK la ferme et la verrouille, un second appui la déverrouille et l'ouvre.
local R, S, attente = {}, {}, {}
local function param(nom) S[nom] = S[nom] or get_param_handle(nom) return S[nom]:get() end
local function poser(nom, v) if math.abs(lire(nom) - v) > 0.001 then geste(nom, v) end end
local function plus_tard(s, f) attente[#attente + 1] = {s, f} end
local function appui(nom, duree) geste(nom, 1) plus_tard(duree or 0.25, function() geste(nom, 0) end) end

for _, c in ipairs({"G", "D"}) do
	R["MOTEUR_"..c.."_MARCHE"] = function(v)
		local lance = param("S_DEM_"..c) > 0.5
		if v > 0.5 and not lance and param("S_N2_"..c) < 45 or v < 0.5 and lance then appui("DEMARRAGE_"..c) end
		if v > 0.5 then poser("DEGIVRAGE_SONDES", 1) elseif lire(c == "G" and "MOTEUR_D_MARCHE" or "MOTEUR_G_MARCHE") < 0.5 then poser("DEGIVRAGE_SONDES", 0) end
	end
	R["EXTINCTEUR_MOTEUR_"..c] = function(v) if v > 0.5 and param("S_FEU_"..c) > 0.5 then plus_tard(1, function() appui("EXTINCTEUR_BOUTEILLE") end) end end
	R["LAT_"..c.."_MICRO_MASQUE"] = function() poser("MASQUES", (lire("LAT_G_MICRO_MASQUE") > 0.5 or lire("LAT_D_MICRO_MASQUE") > 0.5) and 1 or 0) end
	R["DISJ_"..c.."_CNTL"] = function(v) if v > 0.5 then appui("DISJONCTEURS") end end
	R["DISJ_"..c.."_ESSAI"] = function(v)
		if v < 0.5 or #attente > 0 then return end
		for i, n in ipairs({"ESSAI_LAMPES", "ESSAI_FEU", "ESSAI_DECROCHAGE", "ESSAI_GPWS", "ESSAI_FUITE"}) do plus_tard((i - 1) * 2.5 + 0.05, function() appui(n, 2) end) end
	end
end
R.EXTINCTEUR_APU = function(v) if v > 0.5 and param("VOY_EXTINCTEUR_APU") > 0.5 then plus_tard(1, function() appui("EXTINCTEUR_BOUTEILLE") end) end end
R.DEMARREUR = function(v)
	poser("VENTILATION_MOTEUR", math.abs(v - 0.1) > 0.05 and 1 or 0)
	for i, c in ipairs({"G", "D"}) do
		local veut = math.abs(v - (i - 1) * 0.2) < 0.05
		if lire("MOTEUR_"..c.."_MARCHE") < 0.5 and veut ~= (param("S_DEM_"..c) > 0.5) then appui("DEMARRAGE_"..c) end
	end
end
R.BATT_MASTER = function(v)
	for _, n in ipairs({"OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS"}) do poser(n, v > -0.5 and 1 or 0) end
	if v > 0.5 then plus_tard(1, function() for i = 1, 3 do if param("S_IRS"..i) < 0.5 then appui("CALAGE_IRS_"..i) end end end) end
end
R.ELT = function(v) poser("BALISE_SECOURS", v) end
R.TUNE_RADIO = function(v) poser("RADIO_SECOURS", v < 0.05 and 1 or 0) end
R.TEMP_ARRIERE = function(v) poser("TEMP_REPOS", v) end
R.LAT_G_ECLAIRAGE_PLANCHE = function(v) poser("ECLAIRAGE_BANDEAU", v) end
R.PORTE_POSTE_VERROU = function(v) if (v > 0.5) == (param("S_PORTE_POSTE") > 0.02) then appui("PORTE_POSTE_APPEL") end end

function renvoi(nom, v, temps) if R[nom] and temps > 2 then R[nom](v) end end -- au tout début, chaque commande est mise en place toute seule (positions_depart.lua)
function renvois_temps(dt)
	for i = #attente, 1, -1 do
		local a = attente[i] a[1] = a[1] - dt
		if a[1] <= 0 then table.remove(attente, i) a[2]() end
	end
end
