-- Écran et clavier cliquables des postes arrière, BRAA entre deux pistes, bullseye et interception. Chargé par Systems/operateurs.lua, qui lui prête ses fonctions (table O).
-- Zones posées par scripts/edm/ecran_clic.py, envoyées par Systems/touches.lua sur OPi_RAD_CANAL_APPUI : -(0,5 + code x 0,0002) ;
--   code 1 à 1020 : clic gauche ; 1100 + zone : clic droit ; 2200 + touche : clavier ; 2290 et 2291 : zoom de la caméra, un cran.
-- Partagés : OPSi_REF (piste de référence, 0 : aucune), OPNk_NUM et OPNk_T (noms donnés aux pistes), EOP_BULL_ON, EOP_BULL_X, EOP_BULL_Z (grille du jeu), ORD_FREQ1 et 2 (kHz, lus par Systems/radio.lua).
-- Ce que fait chaque clic : les boutons de Ecrans/boutons_operateur.lua d'abord (la même liste sert au dessin), sinon la carte ou l'image.
-- Dessinés par Ecrans/operateur.lua : EOPi_BR*, EOPi_BU*, EOPi_BT, EOPi_IT*.
return function(O)
	local M = {COLONNES = 30, RANGEES = 34, NOMS = O.OP.noms, sites = {}}
	local L, H = 1360 / M.COLONNES, 1360 * 0.42 / 0.64 / M.RANGEES -- taille d'une zone, en pixels
	local PRES, NM = 48, 1852 -- une piste à moins de tant de pixels du clic est touchée
	local h, lire, dire, mettre, page, saisie, d = O.h, O.lire_param, O.dire, O.mettre, O.page, O.saisie, O.directs
	local floor, abs, sqrt, rad, deg, sin, cos, atan2 = math.floor, math.abs, math.sqrt, math.rad, math.deg, math.sin, math.cos, math.atan2
	local GESTES
	local epinglee, dernier = {}, {} -- référence choisie au clic droit ; dernier clic : zone et rang dans le paquet
	local function p(i, n) return "OPS"..i.."_"..n end

	-- ------------------------------------------------------------ référence du BRAA
	local function referencer(i, num, fixe)
		h(p(i, "REF")):set(num or 0) epinglee[i] = num and num > 0 and fixe or nil
	end
	local function choisir(i, num) -- un premier avion, puis un second : le BRAA va du premier au second
		local avant = lire(p(i, "SEL"))
		if not epinglee[i] and avant ~= num and O.trouver(avant) then referencer(i, avant) end
		if lire(p(i, "REF")) == num then referencer(i, 0) end
		h(p(i, "SEL")):set(num) O.neuve[i] = true
	end
	local function effacer_braa(i) if lire(p(i, "REF")) == 0 then return false end referencer(i, 0) dire(i, "BRAA CLEARED") return true end

	-- ------------------------------------------------------------ clic sur la carte
	local function milieu(i) -- centre de ce qui est montré : carte, éventail ou image du radar
		if not O.image_sol(i) then
			if page[i] ~= 4 then return O.OP.surv.x, O.OP.surv.y, O.OP.surv.l end
			return O.OP.cx, O.OP.cy, O.OP.r
		end
		if O.eventail(i) then return O.OP.eventail_x, O.OP.sol_y, O.OP.sol_l end
		return O.OP.carre_x, O.OP.sol_y, O.OP.sol
	end
	local function touchees(i, x, y) -- pistes sous le clic, la plus proche d'abord
		local l, por = {}, math.max(1, lire(p(i, "PORTEE")))
		for _, q in ipairs(O.de_page(page[i] == 3 and 1 or page[i], i)) do
			local a, b = O.placer(q, page[i], por, nil, i)
			local e = a and sqrt((a - x) ^ 2 + (b - y) ^ 2)
			if e and e < PRES then l[#l + 1] = {num = q.NUM, e = e} end
		end
		table.sort(l, function(a, b) if a.e ~= b.e then return a.e < b.e end return a.num < b.num end)
		return l
	end
	local function parmi(i, zone, l) -- un nouveau clic au même endroit passe à la piste suivante du paquet
		local q = dernier[i]
		local rang = q and q.zone == zone and q.rang % #l + 1 or 1
		dernier[i] = {zone = zone, rang = rang}
		return l[rang].num
	end
	local function emetteur(i, x, y)
		local mieux, choix = PRES, nil
		for _, e in ipairs(O.emetteurs()) do
			local s = M.sites[i] and M.sites[i][e.k]
			local ecart = s and sqrt((s[1] - x) ^ 2 + (s[2] - y) ^ 2) or 1e9
			if ecart < mieux then mieux, choix = ecart, e.k end
		end
		if choix then -- le panneau suit ce que l'on touche : une piste, son panneau ; un émetteur, celui de l'écoute
			h(p(i, "EMET")):set(choix) h(p(i, "CUR")):set(0) O.curseur_t[i] = nil
			if page[i] ~= 3 then O.geste("OP"..i.."_PAGE_ESM", 1) end
		end
		return choix
	end
	local function carte(i, zone, px, py, droit)
		local cx, cy, r = milieu(i)
		local x, y = px - cx, py - cy
		if page[i] == 3 and not droit and emetteur(i, x, y) then return end
		if page[i] == 4 then -- la caméra va vers le clic ; sur le repère d'une piste, elle la suit
			local l = touchees(i, x, y)
			if #l > 0 then h(p(i, "SEL")):set(parmi(i, zone, l)) O.neuve[i] = true return d[10](i) end
			local I = O.OP.image
			return O.pointer((px - I.x) / I.l, -(py - I.y) / I.h)(i)
		end
		local l = touchees(i, x, y)
		if droit then
			if #l == 0 then return effacer_braa(i) end
			local n = parmi(i, zone, l)
			if lire(p(i, "SEL")) == n then h(p(i, "SEL")):set(0) end
			referencer(i, n, true) return dire(i, "BRAA FROM TRK "..n)
		end
		if #l > 0 then h(p(i, "CUR")):set(0) O.curseur_t[i] = nil choisir(i, parmi(i, zone, l)) if page[i] == 3 then O.geste("OP"..i.."_PAGE_AIR", 1) end return end
		if page[i] ~= 3 and emetteur(i, x, y) then return end
		dernier[i] = nil
		if O.image_sol(i) then if abs(x) > r + 8 or abs(y) > O.OP.sol + 8 then return end
		elseif x < -r or x > (lire(p(i, "PANN")) > 0.5 and O.OP.surv.large or r) or abs(y) > O.OP.surv.h then return end
		h(p(i, "CX")):set(x) h(p(i, "CY")):set(y) h(p(i, "CUR")):set(1) O.curseur_t[i] = 20
	end

	-- ------------------------------------------------------------ boutons (Ecrans/boutons_operateur.lua)
	local PAGES = {"PAGE_AIR", "PAGE_MER", "PAGE_ESM", "PAGE_OPTRO", "PAGE_LIAISON"}
	local VOLET = {RAD_DATA = 3, RAD_COM = 1, RAD_MENU = 4, station = 6}
	local function menu(i, n) if n ~= "station" then O.geste("OP"..i.."_"..n, 1) end h(p(i, "MENU")):set(VOLET[n]) end -- écrit aussi le choix : la touche du pupitre peut être déjà enfoncée
	-- clavier NAME, à la place de la liste (OPSi_MENU = 5) : nommer la piste choisie
	local NOM, ouvert = 5, {}
	-- volet refermé autrement que par SAVE (onglet, touche du pupitre, autre page) : la saisie est oubliée
	local function oublier_nom(i) if ouvert[i] and lire(p(i, "MENU")) ~= NOM then ouvert[i], saisie[i] = nil, nil O.msg_t[i] = math.min(O.msg_t[i] or 0, 0.1) end end
	local function ecrire_nom(i) saisie[i] = (saisie[i] or ""):sub(1, 9) dire(i, "NAME: "..(saisie[i] or ""):gsub(" ", ".").."_") O.msg_t[i] = 600 end
	M.ecrire_nom = ecrire_nom
	function M.ouvrir_nom(i)
		if not O.trouver(lire(p(i, "SEL"))) then return dire(i, "SELECT A TRACK FIRST") end
		saisie[i], ouvert[i] = nil, true h(p(i, "MENU")):set(NOM) ecrire_nom(i)
	end
	local function fermer_nom(i) saisie[i], ouvert[i] = nil, nil menu(i, "RAD_DATA") end
	local function dessins(i) local v = lire(p(i, "DZ")) > 0 and 0 or 1 h(p(i, "DZ")):set(v) dire(i, lire("EOP_DZ_N") == 0 and "NO MISSION DRAWINGS" or v > 0 and "MISSION DRAWINGS HIDDEN" or "MISSION DRAWINGS SHOWN") end
	local function basculer(i, n) local nom = "OP"..i.."_"..n O.geste(nom, O.lire(nom) > 0.5 and 0 or 1) end
	local ENCORE = "TOUCH AGAIN: GENERAL ALERT"
	local FAIRE = { -- premier mot de « fait » ; a, b : les suivants
		direct = function(i, n) d[n](i, (n == 11 or n == 12) and "palier" or nil) end, -- ZOOM - et ZOOM + : champ suivant
		action = function(i, nom) local n = O.OP.action[nom] h(p(i, "ACTION")):set(n) O.actions[n](i) end,
		categorie = function(i, k) h(p(i, "ACTION")):set(O.OP.categories[k].debut) end,
		page = function(i, k) if k ~= page[i] then dernier[i] = nil O.geste("OP"..i.."_"..PAGES[k], 1) end end,
		menu = menu,
		ecoute = function(i) local v = lire(p(i, "ECOU")) > 0.5 and 0 or 1 h(p(i, "ECOU")):set(v) dire(i, v > 0 and "EMITTERS ON MAP" or "EMITTERS HIDDEN") end,
		radar = function(i) if page[i] ~= 2 then O.geste("OP"..i.."_PAGE_MER", 1) if lire(p(i, "SOL")) > 0.5 then return end end O.actions[O.OP.action["RADAR SCREEN"]](i) end,
		regler = function(i, n, pas) local nom = "OP"..i.."_"..n O.geste(nom, floor(O.borner(O.lire(nom) + pas, 0, 1) * 100 + 0.5) / 100) end,
		geste = function(i, n, v) O.geste("OP"..i.."_"..n, v) end,
		coup = function(i, n) O.geste("OP"..i.."_"..n, 1) O.geste("OP"..i.."_"..n, 0) end,
		bascule = basculer,
		appel = function(i) O.geste("OP"..i.."_APPEL", 1) O.geste("OP"..i.."_APPEL", 0) end,
		alerte = function(i) -- deux appuis pour la lancer, un seul pour l'arrêter
			if O.lire("OP"..i.."_AUD_ALERTE") > 0.5 then basculer(i, "AUD_ALERTE") return dire(i, "GENERAL ALERT OFF") end
			if h(p(i, "MSG")):get() ~= ENCORE then return dire(i, ENCORE) end
			basculer(i, "AUD_ALERTE") dire(i, "GENERAL ALERT ON")
		end,
		oxygene = function(i) -- NORMAL, 100 %, EMERGENCY
			local v = (floor(O.lire("OP"..i.."_OXYGENE") * 10 + 0.5) + 1) % 3
			O.geste("OP"..i.."_OXYGENE", v / 10) dire(i, "OXYGEN "..({[0] = "NORMAL", "100 PERCENT", "EMERGENCY"})[v])
		end,
		radio = function(i, k) h(p(i, "RADIO")):set(k) dire(i, O.OP.radios[k][2].." SELECTED") end,
		emettre = function(i, k) h(p(i, "RADIO")):set(k) h(p(i, "EMIS")):set(k) dire(i, "TRANSMIT ON "..O.OP.radios[k][2]) end,
		zones = dessins, nom = function(i) M.ouvrir_nom(i) end, braa = effacer_braa,
		aucune = function(i) if page[i] == 3 then h(p(i, "EMET")):set(0) end h(p(i, "SEL")):set(0) end,
		sa_piste = function(i) O.piste_sur_emetteur(i) end,
		ligne = function(i, r) -- ligne r de la liste : piste ou émetteur
			local n = lire("EOP"..i.."_L"..r.."N")
			if page[i] == 3 then h(p(i, "EMET")):set(n) else choisir(i, n) end
		end,
		lettre = function(i, l) saisie[i] = ((saisie[i] or "")..l):sub(1, 9) ecrire_nom(i) end,
		touche_nom = function(i, t)
			if t == "SPACE" then saisie[i] = ((saisie[i] or "").." "):sub(1, 9) return ecrire_nom(i)
			elseif t == "BACK" then saisie[i] = (saisie[i] or ""):sub(1, -2) return ecrire_nom(i)
			elseif t == "NO NAME" then M.nommer_piste(i) return fermer_nom(i) end
			M.garder_nom(i)
		end}
	M.FAIRE = FAIRE
	local function large(i) return page[i] == 4 or O.image_sol(i) end
	local DIRECT = { -- ce qui change à l'instant du clic est recalculé, sans attendre le prochain dessin de l'écran
		P = function(i) return page[i] end,
		["E:IMAGE"] = function(i) return O.image_sol(i) and 1 or 0 end,
		["E:CARTE"] = function(i) return not large(i) and 1 or 0 end,
		["E:BANDE"] = function(i) return lire(p(i, "BAND")) > 0.5 and 1 or 0 end,
		["E:PAN"] = function(i) return O.image_sol(i) and 4 or page[i] == 4 and 3 or page[i] == 3 and 2 or 1 end}
	local function montre(i, si)
		for _, q in ipairs(si) do local v = DIRECT[q[1]] and DIRECT[q[1]](i) or lire(O.OP.parametre(i, q[1])) if v < q[2] or v > q[3] then return false end end
		return true
	end
	local function dans(q, c, r) return c >= q[1] and c < q[1] + q[3] and r >= q[2] and r < q[2] + q[4] end
	-- bouton touché, ou faux si l'on touche un bandeau à côté d'un bouton ; rien : c'est la carte ou l'image. Le dernier dessiné répond le premier.
	function M.sous(i, c, r)
		local G = O.OP.groupes
		for k = #G, 1, -1 do local g = G[k]
			if montre(i, g.si) then
				for _, b in ipairs(g.boutons) do if c >= b.c and c < b.c + b.l and r >= b.r and r < b.r + b.h then return b.fait and b or false end end
				if g.zone and dans(g.zone, c, r) then return false end
			end
		end
	end
	function M.zone(i, k, droit)
		if k < 1 or k > M.COLONNES * M.RANGEES or page[i] < 1 or O.lire("OP"..i.."_ALIM") < 0.5 then return end
		O.recevoir()
		local c, r = (k - 1) % M.COLONNES, floor((k - 1) / M.COLONNES)
		local b = M.sous(i, c, r)
		if b == nil then return carte(i, k, (c + 0.5) * L, (r + 0.5) * H, droit) end
		if b and not droit then FAIRE[b.fait[1]](i, b.fait[2], b.fait[3]) end
	end

	-- ------------------------------------------------------------ clavier
	local TOUCHES = {
		"ESC", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", "PRT", "INS", "DEL",
		"`", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=", "BKSP", "HOME", "PGUP",
		"TAB", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[", "]", "NEXT", "END", "PGDN",
		"CAPS", "A", "S", "D", "F", "G", "H", "J", "K", "L", ";", "'", "#", "ENTER", "HAUT", "CTRL",
		"SHIFT", "\\", "Z", "X", "C", "V", "B", "N", "M", ",", ".", "/", "SHIFT", "GAUCHE", "BAS", "DROITE", " "}
	M.TOUCHES = TOUCHES
	local function entree(i) oublier_nom(i) return saisie[i] or "" end
	local function montrer(i)
		local s = entree(i)
		if lire(p(i, "MENU")) == NOM then return ecrire_nom(i) end
		if s == "" or s:match("^%d+$") then return O.montrer_saisie(i) end
		dire(i, "ENTRY "..s:gsub(" ", ".").."_") O.msg_t[i] = 30
	end
	local function frequence(i, mhz)
		local r = lire(p(i, "RADIO"))
		local n = r == 1 and 1 or r == 4 and 2
		local k = floor(mhz * 1000 + 0.5)
		if not n then return dire(i, "SELECT VHF 1 OR UHF 1 IN RADIO MENU") end
		if not (k >= 118000 and k <= 136975 or k >= 225000 and k <= 399975) or k % 25 ~= 0 then return dire(i, "BAD FREQUENCY - 118 TO 136 OR 225 TO 399") end
		saisie[i] = nil h("ORD_FREQ"..n):set(k) dire(i, string.format("%s SET %.3f", O.OP.radios[r][2], k / 1000))
	end
	local function nommer(i, s)
		local q = O.trouver(lire(p(i, "SEL")))
		if not q then return dire(i, "SELECT A TRACK FIRST") end
		local libre, vieux
		for k = 1, M.NOMS do
			local n = lire("OPN"..k.."_NUM")
			if n == q.NUM then libre = k break end
			if n == 0 and not libre then libre = k elseif n > 0 and not vieux and not O.trouver(n) then vieux = k end
		end
		local k = libre or vieux
		if not s then if k and lire("OPN"..k.."_NUM") == q.NUM then h("OPN"..k.."_NUM"):set(0) dire(i, "TRK "..q.NUM.." NAME REMOVED") end return end
		if not k then return dire(i, M.NOMS.." NAMES MAX - DELETE ONE") end
		saisie[i] = nil s = O.texte(s, 9)
		h("OPN"..k.."_T"):set(s) h("OPN"..k.."_NUM"):set(q.NUM) dire(i, "TRK "..q.NUM.." NAMED "..s)
		return true
	end
	M.nommer_piste = nommer
	function M.garder_nom(i)
		local s = entree(i):gsub("^ +", ""):gsub(" +$", "")
		if s == "" then dire(i, "TYPE A NAME FIRST") return end
		if nommer(i, s) then fermer_nom(i) end
	end
	local function valider(i)
		local s = entree(i):gsub("^ +", ""):gsub(" +$", "")
		if lire(p(i, "MENU")) == NOM then return M.garder_nom(i) end
		if s == "" then return dire(i, "TYPE A NAME, A CODE OR A FREQUENCY") end
		if s:match("^%d%d%d%.%d+$") or s:match("^%d%d%d%d%d%d$") then return frequence(i, tonumber(s) > 1000 and tonumber(s) / 1000 or tonumber(s)) end
		if s:match("^%d+$") then return O.valider_saisie(i) end
		if s:match("^[%d%.]+$") then return dire(i, "FREQUENCY: 6 DIGITS, AS 251.000") end
		nommer(i, s)
	end
	GESTES = {
		TAB = function(i) d[3](i) end, NEXT = function(i) d[3](i) end, PGUP = function(i) d[1](i) end, PGDN = function(i) d[2](i) end,
		HOME = function(i) h(p(i, "PORTEE")):set(O.OP.portee_depart) end, END = function(i) if not effacer_braa(i) then dire(i, "NO BRAA") end end,
		["`"] = dessins, F6 = function(i) d[33](i) end, F7 = function(i) d[29](i) end, F8 = function(i) d[30](i) end, F9 = function(i) d[31](i) end, INS = function(i) d[31](i) end,
		F10 = function(i) d[37](i) end, F11 = function(i) d[5](i) end, PRT = function(i) d[32](i) end,
		F12 = function(i) local q = O.trouver(lire(p(i, "SEL"))) if not q then return dire(i, "SELECT A TRACK FIRST") end h(p(i, "SEL")):set(0) referencer(i, q.NUM, true) dire(i, "BRAA FROM TRK "..q.NUM.." - SELECT SECOND") end,
		GAUCHE = function(i) d[13](i) end, DROITE = function(i) d[14](i) end, HAUT = function(i) d[15](i) end, BAS = function(i) d[16](i) end,
		BKSP = function(i) O.effacer_saisie(i) if entree(i) ~= "" then montrer(i) end end, ENTER = valider,
		DEL = function(i) if entree(i) ~= "" then saisie[i] = nil dire(i, "ENTRY CLEARED") else nommer(i) end end,
		ESC = function(i)
			if lire(p(i, "MENU")) == NOM then fermer_nom(i) dire(i, "NAME CANCELLED")
			elseif entree(i) ~= "" then saisie[i] = nil dire(i, "ENTRY CLEARED")
			elseif lire(p(i, "CUR")) > 0.5 then h(p(i, "CUR")):set(0) O.curseur_t[i] = nil
			else effacer_braa(i) end
		end,
	}
	for k = 1, 5 do GESTES["F"..k] = function(i) FAIRE.page(i, k) end end
	function M.touche(i, n)
		local t = TOUCHES[n]
		if not t or O.lire("OP"..i.."_ALIM") < 0.5 then return end
		O.recevoir()
		if GESTES[t] then return GESTES[t](i) end
		if #t > 1 or not t:match("[%w%.%- /]") then return end -- CAPS, SHIFT, CTRL et signes que l'écran n'écrit pas
		saisie[i] = (entree(i)..t):sub(1, 13) montrer(i)
	end
	function M.recevoir(i, code) -- code de l'en-tête de ce fichier
		if code == 2290 or code == 2291 then return d[code - 2279](i) end -- molette sur la page de la caméra : un cran de zoom
		if code > 2200 then M.touche(i, code - 2200) elseif code > 1100 then M.zone(i, code - 1100, true) else M.zone(i, code) end
	end
	function M.nommer(pistes)
		for i = 1, 5 do oublier_nom(i) end
		local noms
		for k = 1, M.NOMS do local n = lire("OPN"..k.."_NUM") if n > 0 then noms = noms or {} noms[n] = O.texte(h("OPN"..k.."_T"):get(), 9) end end
		if noms then for _, q in ipairs(pistes) do if noms[q.NUM] then q.nom, q.nommee = noms[q.NUM], true end end end
	end

	-- ------------------------------------------------------------ manette : curseur du radar et portée
	local cran = {}
	function M.manette(i, a, dt)
		if abs(a[1]) + abs(a[2]) > 0 then
			O.diriger(a[1], a[2])(i)
			local q = O.pan[i]
			if q and q.curseur then q.t, q.depuis, q.az, q.site = dt / 2, 1.3, a[1], a[2] end
		end
		cran[i] = math.max(0, (cran[i] or 0) - dt)
		if abs(a[3]) < 0.3 then cran[i] = 0 elseif cran[i] == 0 then cran[i] = 0.6 O.portee(i, a[3] > 0 and -1 or 1) end
	end

	-- ------------------------------------------------------------ calculs, à chaque place
	local function bullseye() -- mètres vers l'est et le nord vrais, depuis l'avion
		local q = lire("BULL_ON") > 0.5 and "BULL_" or "EOP_BULL_" -- posé par un poste, sinon celui de la mission
		if lire(q.."ON") < 0.5 then return end
		local x, z = O.ici()
		return O.vers_vrai(lire(q.."X") - x, lire(q.."Z") - z)
	end
	local function releve(e, n) return string.format("%03d/%.0f", O.cap360(deg(atan2(e, n)) + O.ecart()), sqrt(e * e + n * n) / NM) end
	local function vers_bull(e, n) local be, bn = bullseye() return be and releve(e - be, n - bn) end
	local function aspect(q, e, n) -- ce que montre la cible à la référence ; e, n : de la référence vers la cible
		if q.VIT < 50 then return "" end
		local a = abs((deg(atan2(-e, -n)) - q.RTE + 180) % 360 - 180)
		return a <= 30 and "HOT" or a <= 70 and "FLANK" or a <= 110 and "BEAM" or "DRAG"
	end
	local function interception(r, c) -- route directe : durée, cap vrai et point de rencontre, à la vitesse de la référence (ou 450 kt si elle est lente)
		local v = r.VIT >= 200 and r.VIT or 450
		local e, n, k = c.X - r.X, c.Y - r.Y, 0.514444
		local ce, cn, vr = c.VIT * k * sin(rad(c.RTE)), c.VIT * k * cos(rad(c.RTE)), v * k
		local A, B, D = ce * ce + cn * cn - vr * vr, e * ce + n * cn, e * e + n * n
		local t
		if abs(A) < 1 then t = B < 0 and -D / (2 * B) or nil
		else
			local q = B * B - A * D
			if q >= 0 then
				local a, b = (-B - sqrt(q)) / A, (-B + sqrt(q)) / A
				if a > b then a, b = b, a end
				t = a > 0 and a or b > 0 and b or nil
			end
		end
		if not t or t > 7200 then return nil, v end
		return t, v, e + ce * t, n + cn * t
	end
	M.interception = interception
	-- trait entre deux points de l'écran, coupé au bord de ce qui est montré
	local function trait(P, dedans, x1, y1, x2, y2)
		local a, b = dedans(x1, y1), dedans(x2, y2)
		if not a and not b then return mettre(P, 0) end
		if a ~= b then
			if b then x1, y1, x2, y2 = x2, y2, x1, y1 end
			local bas, haut = 0, 1
			for _ = 1, 12 do local m = (bas + haut) / 2 if dedans(x1 + (x2 - x1) * m, y1 + (y2 - y1) * m) then bas = m else haut = m end end
			x2, y2 = x1 + (x2 - x1) * bas, y1 + (y2 - y1) * bas
		end
		mettre(P, 1) mettre(P.."X1", x1) mettre(P.."Y1", -y1) mettre(P.."X2", x2) mettre(P.."Y2", -y2)
		return (x1 + x2) / 2, (y1 + y2) / 2
	end
	function M.mesurer(i) if M.actif(i) then effacer_braa(i) else GESTES.F12(i) end end -- bouton MEASURE
	function M.actif(i) return lire(p(i, "REF")) > 0 and O.trouver(lire(p(i, "REF"))) and O.trouver(lire(p(i, "SEL"))) and lire(p(i, "REF")) ~= lire(p(i, "SEL")) end
	function M.calculer(i, pg, proj, dedans) -- proj : est, nord (mètres) vers l'écran ; dedans : ce point se voit-il ? rien sur les pages sans carte
		local E = "EOP"..i.."_"
		local r, c = O.trouver(lire(p(i, "REF"))), O.trouver(lire(p(i, "SEL")))
		local be, bn = bullseye()
		-- bullseye : son repère, et le nôtre, celui du curseur et celui de la piste choisie comptés depuis lui
		local bx, by if be and proj then bx, by = proj(be, bn) end
		local vu = bx and dedans(bx, by)
		mettre(E.."BU", vu and 1 or 0) if vu then mettre(E.."BUX", bx) mettre(E.."BUY", by) end
		mettre(E.."BUM", be and 1 or 0) if be then mettre(E.."BUMT", "BULL "..releve(-be, -bn)) end
		mettre(E.."BUS", be and c and 1 or 0) if be and c then mettre(E.."BUST", "BULL "..vers_bull(c.X, c.Y)) end
		local cur = be and proj and lire(E.."CUR") > 0.5
		mettre(E.."BUC", cur and 1 or 0)
		if cur then mettre(E.."BUCT", "BULL "..vers_bull(O.vers_monde(i, lire(p(i, "CX")), lire(p(i, "CY"))))) end
		-- piste de référence
		local rx, ry if r and proj then rx, ry = proj(r.X, r.Y) end
		vu = rx and dedans(rx, ry)
		mettre(E.."RF", vu and 1 or 0) if vu then mettre(E.."RFX", rx) mettre(E.."RFY", ry) end
		if not (r and c and r ~= c) then
			mettre(E.."BR", 0) mettre(E.."BT", 0) mettre(E.."BTM", 0) mettre(E.."IT", 0) mettre(E.."IP", 0)
			return
		end
		-- de la référence à la piste choisie : relèvement magnétique, distance, altitude, aspect
		local e, n = c.X - r.X, c.Y - r.Y
		mettre(E.."BR", 1)
		mettre(E.."BRT", string.format("TRK %d TO TRK %d", r.NUM, c.NUM)) mettre(E.."BRV", releve(e, n))
		mettre(E.."BRA", c.CAT == 1 and O.altitude(c).."  "..aspect(c, e, n) or O.altitude(c).." TARGET")
		mettre(E.."BRB", be and 1 or 0)
		if be then mettre(E.."BRB1", "BULL "..vers_bull(r.X, r.Y)) mettre(E.."BRB2", "BULL "..vers_bull(c.X, c.Y)) end
		local t, v, ie, in_ = interception(r, c)
		mettre(E.."ITV", v) mettre(E.."ITE", r.CAT ~= 1 and 0 or t and 1 or 2)
		if t then mettre(E.."ITC", O.cap360(deg(atan2(ie, in_)) + O.ecart())) mettre(E.."ITD", sqrt(ie * ie + in_ * in_) / NM) mettre(E.."ITM", string.format("%d:%02d", floor(t / 60), floor(t % 60))) end
		if not proj then mettre(E.."BT", 0) mettre(E.."BTM", 0) mettre(E.."IT", 0) mettre(E.."IP", 0) return end
		local cx, cy = proj(c.X, c.Y)
		local mx, my = trait(E.."BT", dedans, rx, ry, cx, cy)
		mettre(E.."BTM", mx and 1 or 0) if mx then mettre(E.."BTMX", mx) mettre(E.."BTMY", my) end
		if t and r.CAT == 1 then
			local ix, iy = proj(r.X + ie, r.Y + in_)
			trait(E.."IT", dedans, rx, ry, ix, iy)
			mettre(E.."IP", dedans(ix, iy) and 1 or 0) if dedans(ix, iy) then mettre(E.."IPX", ix) mettre(E.."IPY", iy) end
		else mettre(E.."IT", 0) mettre(E.."IP", 0) end
	end
	function M.depart()
		for i = 1, 6 do
			h(p(i, "REF")):set(0) h(p(i, "DZ")):set(0)
			for _, k in ipairs({"BUMT", "BUST", "BUCT", "BRT", "BRV", "BRA", "BRB1", "BRB2", "ITM"}) do mettre("EOP"..i.."_"..k, "---") end
		end
		for k = 1, M.NOMS do h("OPN"..k.."_NUM"):set(0) h("OPN"..k.."_T"):set("---") end
		h("ORD_FREQ1"):set(0) h("ORD_FREQ2"):set(0)
	end
	return M
end
