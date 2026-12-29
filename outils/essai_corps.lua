-- Essai hors jeu du corps des pilotes : "/g/DCS World/bin/luae.exe" outils/essai_corps.lua
-- Joue GlobalEyeTete.lua (la tête vue du jeu) et Systems/corps.lua (ce que le modèle reçoit), à plusieurs caps et inclinaisons.
dofile("outils/ecrans/lfs_faux.lua")
local fautes, essais = 0, 0
local function voir(t, lu, a, ecart) essais = essais + 1 if not lu or math.abs(lu - a) > (ecart or 0.01) then fautes = fautes + 1 print("FAUTE "..t.." : "..tostring(lu).." au lieu de "..a) end end
local P, place, arg7915 = {}, 0, 0
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
function get_player_crew_index() return place end
function get_cockpit_draw_argument_value() return arg7915 end
function update() avancer() end
local file = {}
local faux = {udp = function() return {settimeout = function() end, setsockname = function() return 1 end, close = function() end, sendto = function(_, m) file[#file + 1] = m return #m end, receive = function() return table.remove(file, 1) end} end}
LockOn_Options = {script_path = "S/"}
local vrai = dofile
dofile = function(f) if f:find("brique_reseau") then return faux end return vrai((f:gsub("^S/", "mod/Cockpit/Scripts/"))) end
local heure = 36000
function avancer() heure = heure + 0.02 end
function get_absolute_model_time() return heure end
vrai("mod/Cockpit/Scripts/Systems/corps.lua")
for ici = 0, 6 do -- réglage de vérification : tous visibles sauf ma propre tête
	EQUIPAGE_TOUJOURS_VISIBLE, place = true, ici update()
	for p, c in pairs({[0] = "G", "D", "A1", "A2", "A3", "A4", "A5"}) do voir("tous visibles, place "..ici.." : tête "..c, P["MB_VU_"..c].v, p == ici and 0 or 1) voir("tous visibles, place "..ici.." : corps "..c, P["MB_CORPS_"..c].v, 1) end
end
EQUIPAGE_TOUJOURS_VISIBLE, place = false, 0 update() voir("réglage normal : siège vide", P.MB_VU_A3.v + P.MB_CORPS_A3.v, 0)
-- côté jeu
local vit = {x = 0, y = 0, z = 0}
local moi, cam, t, cb = {Name = "GlobalEye_FR", Position = {x = 1000, y = 5000, z = -300}}, nil, 0, nil
log = {write = function(_, _, m) if m:find("erreur") then fautes = fautes + 1 print(m) end end, INFO = 1}
Export = {LoGetSelfData = function() return moi end, LoGetCameraPosition = function() return cam end, LoGetVectorVelocity = function() return vit end}
DCS = {getRealTime = function() return t end, setUserCallbacks = function(c) cb = c end}
package.preload.socket = function() return faux end
vrai("outils/passerelle/GlobalEyeTete.lua") cb.onSimulationStart()
-- attitude composée pas à pas (cap, puis tangage, puis inclinaison à droite), sans reprendre les formules du fichier essayé
local function tourner(v, k, a) local c, s = math.cos(a), math.sin(a) local d = v[1] * k[1] + v[2] * k[2] + v[3] * k[3] local x = {k[2] * v[3] - k[3] * v[2], k[3] * v[1] - k[1] * v[3], k[1] * v[2] - k[2] * v[1]} local r = {} for i = 1, 3 do r[i] = v[i] * c + x[i] * s + k[i] * d * (1 - c) end return r end
local function jouer(cap, tang, incl, lacet, site, avant, haut, droite)
	local r = math.rad
	local X, Y, Z = {1, 0, 0}, {0, 1, 0}, {0, 0, 1}
	for _, q in ipairs({{2, -r(cap)}, {3, r(tang)}, {1, r(incl)}}) do local k = q[1] == 2 and Y or q[1] == 3 and Z or X X, Y, Z = tourner(X, k, q[2]), tourner(Y, k, q[2]), tourner(Z, k, q[2]) end
	moi.Heading, moi.Pitch, moi.Bank = r(cap), r(tang), r(incl)
	local cx = tourner(X, Y, r(lacet)) local cz = tourner(Z, Y, r(lacet)) cx = tourner(cx, cz, r(site))
	local p = {} for i = 1, 3 do p[i] = X[i] * avant + Y[i] * haut + Z[i] * droite end
	cam = {x = {x = cx[1], y = cx[2], z = cx[3]}, p = {x = moi.Position.x + p[1], y = moi.Position.y + p[2], z = moi.Position.z + p[3]}}
	for _ = 1, 100 do t = t + 0.03 cb.onSimulationFrame() update() end
end
local function v(n) return P["MB_"..n].v end
local function pas(s) for _ = 1, s / 0.02 do update() end end
local function attendre(n) for _ = 1, n or 100 do t = t + 0.03 cb.onSimulationFrame() update() end end
for _, a in ipairs({{0, 0, 0}, {200, 5, 30}, {305, -8, -25}}) do
	local n = " (cap "..a[1]..", inclinaison "..a[3]..")"
	place = 0 jouer(a[1], a[2], a[3], 0, 0, 11.10, 0.61, -0.53) voir("neutre"..n, v("TETE_G_LACET"), 0) voir("neutre côté"..n, v("TETE_G_COTE"), 0) voir("neutre avant"..n, v("TETE_G_AVANT"), -1)
	jouer(a[1], a[2], a[3], 40, -20, 11.152, 0.61, -0.593) voir("regard à gauche"..n, v("TETE_G_LACET"), 0.5) voir("regard en bas"..n, v("TETE_G_TANGAGE"), -0.5) voir("penché à gauche"..n, v("TETE_G_COTE"), 0.5) voir("avancé"..n, v("TETE_G_AVANT"), -0.5, 0.02)
end
-- en vol à 260 m/s, l'avion est donné une ou deux images après la caméra : côté, regard et buste ne doivent pas bouger
do
	local a = {120, 6, -35}
	jouer(a[1], a[2], a[3], 40, -20, 11.10, 0.61, -0.593) local X, Y, Z = moi.Position.x, moi.Position.y, moi.Position.z
	vit = {x = -128, y = 14, z = 225.7} local pire = 0
	for i = 1, 200 do t = t + 0.03 local r = ({0.008, 0.018, 0.034, 0})[i % 4 + 1] moi.Position = {x = X + vit.x * r, y = Y + vit.y * r, z = Z + vit.z * r} cb.onSimulationFrame() update() pire = math.max(pire, math.abs(v("TETE_G_COTE") - 0.5), math.abs(v("TETE_G_LACET") - 0.5), math.abs(v("TETE_G_AVANT") + 1)) end
	voir("en vol : corps sans tremblement", pire, 0, 0.02)
	moi.Position, vit = {x = X, y = Y, z = Z}, {x = 0, y = 0, z = 0}
	jouer(0, 0, 0, 0, 0, 11.10, 0.61, -0.53)
end
voir("corps du joueur", v("CORPS_G"), 1) voir("siège voisin vide", v("CORPS_D"), 0) voir("tête du voisin droite", v("TETE_D_LACET"), 0)
arg7915 = 1 update() voir("Maj P : caché", v("CORPS_G"), 0) arg7915 = 0 update() voir("Maj P : remontré", v("CORPS_G"), 1)
P.MB_PILOTE_D.v = 1 update() voir("voisin assis", v("CORPS_D"), 1) P.MB_PILOTE_D.v = 0
-- poste arrière 1 : assise face à la gauche de l'avion
place, GLOBALEYE_PLACE = 2, 2
for _, a in ipairs({{0, 0, 0}, {200, 5, 30}}) do
	local n = " (cap "..a[1]..")"
	jouer(a[1], a[2], a[3], 90, 0, 4.22, 0.42, -0.03) voir("arrière : face à l'écran"..n, v("TETE_A1_LACET"), 0) voir("arrière : au centre"..n, v("TETE_A1_COTE"), 0) voir("arrière : buste en retrait"..n, v("TETE_A1_AVANT"), -1)
	jouer(a[1], a[2], a[3], 130, -20, 4.185, 0.42, -0.11) voir("arrière : regard à sa gauche"..n, v("TETE_A1_LACET"), 0.5) voir("arrière : regard en bas"..n, v("TETE_A1_TANGAGE"), -0.5) voir("arrière : penchée à sa gauche"..n, v("TETE_A1_COTE"), 0.5) voir("arrière : penchée vers l'écran"..n, v("TETE_A1_AVANT"), 0.5, 0.02)
end
vit = {x = 250, y = 0, z = 0} jouer(0, 0, 0, 90, 0, 9.0, 0.42, -0.03) voir("arrière, en vol : pas de tremblement", v("TETE_A1_COTE"), 0) vit = {x = 0, y = 0, z = 0}
voir("arrière : son corps", v("CORPS_A1"), 1) voir("arrière : pilote non montré", v("CORPS_G"), 0)
place, GLOBALEYE_PLACE = 3, 3 for _ = 1, 100 do t = t + 0.03 cb.onSimulationFrame() update() end voir("poste 2 : poste 1 vide", v("CORPS_A1"), 0) voir("poste 2 : sa tête ne bouge personne", v("TETE_A1_AVANT"), 0)
P.MB_PILOTE_A1.v = 1 update() voir("opératrice vue du poste 2", v("CORPS_A1"), 1) P.MB_PILOTE_A1.v = 0
-- poste arrière 2 : même siège, 1,05 m plus en arrière
jouer(0, 0, 0, 130, -20, 3.135, 0.42, -0.11) voir("poste 2 : regard à sa gauche", v("TETE_A2_LACET"), 0.5) voir("poste 2 : penchée à sa gauche", v("TETE_A2_COTE"), 0.5) voir("poste 2 : penchée vers l'écran", v("TETE_A2_AVANT"), 0.5, 0.02) voir("poste 2 : son corps", v("CORPS_A2"), 1) voir("poste 2 : donne sa tête aux autres", v("REGARD_LACET"), 0.5)
place, GLOBALEYE_PLACE = 4, 4 jouer(0, 0, 0, 90, 0, 2.12, 0.42, -0.10) voir("poste 3 : face à l'écran", v("TETE_A3_LACET"), 0) voir("poste 3 : buste en retrait", v("TETE_A3_AVANT"), -1) voir("poste 3 : son corps", v("CORPS_A3"), 1)
place, GLOBALEYE_PLACE = 5, 5 jouer(0, 0, 0, 90, 0, 1.07, 0.42, -0.06) voir("poste 4 : face à l'écran", v("TETE_A4_LACET"), 0) voir("poste 4 : buste en retrait", v("TETE_A4_AVANT"), -1) voir("poste 4 : son corps", v("CORPS_A4"), 1) voir("poste 4 : poste 3 vide", v("CORPS_A3"), 0)
place, GLOBALEYE_PLACE = 6, 6 jouer(0, 0, 0, 90, 0, 0.02, 0.42, -0.08) voir("poste 5 : face à l'écran", v("TETE_A5_LACET"), 0) voir("poste 5 : buste en retrait", v("TETE_A5_AVANT"), -1) voir("poste 5 : son corps", v("CORPS_A5"), 1) voir("poste 5 : poste 2 vide", v("CORPS_A2"), 0)
do local a, m = v("FUMEE"), 0 for _ = 1, 400 do update() local b = v("FUMEE") m = math.max(m, b) if b < 0 or b >= 1 then m = 9 end end voir("fumée du cigare : un tour en boucle", m > 0.97 and m < 1 and 1 or 0, 1) end
place, GLOBALEYE_PLACE = 3, 3
-- tête des autres : reçue du réseau, lissée, au repos si le siège est vide
P.TETE_G_LACET.v = 0.6 P.TETE_A1_COTE.v = -0.4 P.MB_PILOTE_A1.v = 1
do local avant = v("TETE_A1_COTE") update() local pas = math.abs(v("TETE_A1_COTE") - avant) voir("tête d'un autre : sans saut", pas > 0 and pas < 0.1 and 1 or 0, 1) end
for _ = 1, 300 do t = t + 0.03 cb.onSimulationFrame() update() end
voir("tête de l'autre opératrice suivie", v("TETE_A1_COTE"), -0.4) voir("siège vide : tête droite", v("TETE_G_LACET"), 0)
P.MB_PILOTE_G.v = 1 for _ = 1, 300 do t = t + 0.03 cb.onSimulationFrame() update() end voir("tête du pilote suivie", v("TETE_G_LACET"), 0.6)
P.MB_PILOTE_G.v, P.TETE_G_LACET.v, P.TETE_A1_COTE.v, P.MB_PILOTE_A1.v = 0, 0, 0, 0
GLOBALEYE_PLACE = 1
place = 1 jouer(90, 2, 10, -80, 0, 11.10, 0.61, 0.53) voir("copilote : regard à droite", v("TETE_D_LACET"), -1) voir("copilote : au centre", v("TETE_D_COTE"), 0) voir("copilote : son corps", v("CORPS_D"), 1) voir("copilote : place gauche vide", v("CORPS_G"), 0)
cam.p.x = cam.p.x + 40 for _ = 1, 100 do t = t + 0.03 cb.onSimulationFrame() update() end voir("vue de dehors : tête au repos", v("TETE_D_LACET"), 0)
-- casque : le sien montre son fil, celui des autres se voit sur leur tête
place, GLOBALEYE_PLACE = 0, 0 jouer(0, 0, 0, 0, 0, 11.10, 0.61, -0.53) attendre(300)
voir("casque posé : pas de fil", v("FIL_G"), 0) P.CDE_CASQUE_G.v = 1 update() voir("pilote : pas encore casqué", v("FIL_G"), 0)
do
	local bas, saut, avant = 1, 0, v("VIE_G_CASQUE_METTRE") for _ = 1, 325 do update() local x = v("VIE_G_CASQUE_METTRE") saut = math.max(saut, math.abs(x - avant)) avant = x bas = math.min(bas, x) end
	voir("pilote : casque pris sans saut", saut < 0.05 and 1 or 0, 1) voir("pilote : geste fini", avant, 1)
end
voir("casque porté : fil", v("FIL_G"), 1) voir("son propre casque : pas devant ses yeux", v("PORTE_G"), 0) voir("voisin absent : pas de fil", v("FIL_D"), 0)
arg7915 = 1 update() voir("corps caché : fil caché", v("FIL_G"), 0) arg7915 = 0 update()
P.MB_PILOTE_D.v = 1 update() voir("voisin sans casque : tête nue", v("PORTE_D"), 0) P.CDE_CASQUE_D.v = 1 update() voir("copilote : pas encore casqué", v("PORTE_D"), 0) do local haut = 0 for _ = 1, 500 do update() haut = math.max(haut, math.abs(v("VIE_D_CASQUE_METTRE") - 0.5) < 0.1 and 1 or haut) end voir("copilote : le geste se joue", haut, 1) end voir("voisin casqué", v("PORTE_D"), 1) voir("voisin : son fil", v("FIL_D"), 1) P.MB_PILOTE_D.v, P.CDE_CASQUE_D.v = 0, 0
for n = 1, 5 do local c = "A"..n P["MB_PILOTE_"..c].v, P["CDE_CASQUE_OP"..n].v = 1, 1 update() voir("opérateur "..n.." : pas encore casqué", v("PORTE_"..c), 0) pas(6.5) voir("opérateur "..n.." casqué", v("PORTE_"..c), 1) voir("opérateur "..n.." : fil", v("FIL_"..c), 1) P["MB_PILOTE_"..c].v, P["CDE_CASQUE_OP"..n].v = 0, 0 pas(0.1) voir("opérateur "..n.." parti : casque reposé d'un coup", v("VIE_"..c.."_CASQUE_METTRE"), 0) pas(8) end
-- vie à bord (equipage_vivant.lua) : chaque mouvement de la liste existe, reste dans ses bornes et bouge ; un personnage caché ne fait rien
do
	local L, f = {}, io.open("cockpit/equipage_actions.json") for x in f:lines() do local n, q, a, b = x:match('"nom": "([%w_]+)"'), x:match('"parametre": "([%w_]+)"'), x:match('"mini": (%-?%d+)'), x:match('"maxi": (%-?%d+)') if q then L[#L + 1] = {q = q, n = n, a = tonumber(a), b = tonumber(b), bas = 9, haut = -9} end end f:close()
	voir("mouvements de la liste", #L > 90 and 1 or 0, 1)
	for _, m in ipairs(L) do voir("mouvement branché : "..m.q, P[m.q] and 1 or 0, 1) end
	local function suivre(duree) for _, m in ipairs(L) do m.bas, m.haut = 9, -9 end for _ = 1, duree / 0.02 do update() for _, m in ipairs(L) do local x = P[m.q].v m.bas, m.haut = math.min(m.bas, x), math.max(m.haut, x) end end end
	local actif = {casque_mettre = false, fumee_main = true}
	local function n(k) return get_param_handle(k) end
	pas(1) suivre(20) for _, m in ipairs(L) do if not m.q:find("_G_") and m.n ~= "fumee_main" then voir("siège vide : rien ne bouge "..m.q, m.haut - m.bas, 0) end end
	EQUIPAGE_TOUJOURS_VISIBLE = true
	n("S_SOL_VOL").v, n("S_RA").v, n("S_SOL").v, n("PA_ENGAGE").v = 0, 30000, 400, 1 for i = 1, 3 do n("S_TRAIN"..i).v = 0 end
	n("VOLANT_ROULIS").v, n("VOLANT_TANGAGE").v = 0.4, -0.3
	for c in ("G D A1 A2 A3 A4 A5"):gmatch("%S+") do n("TETE_"..c.."_PARLE").v = 1 end n("MB_REGARD_PARLE").v = 1 pas(4) suivre(10)
	for _, m in ipairs(L) do if m.n == "bouche_ouverture" then voir("parle : bouche "..m.q, m.haut > 0.2 and 1 or 0, 1) end end
	for c in ("G D A1 A2 A3 A4 A5"):gmatch("%S+") do n("TETE_"..c.."_PARLE").v = 0 end n("MB_REGARD_PARLE").v = 0 pas(4) suivre(1200)
	for _, m in ipairs(L) do
		voir("dans ses bornes : "..m.q, m.bas >= m.a - 0.001 and m.haut <= m.b + 0.001 and 1 or 0, 1)
		if not m.n:find("^bouche") and not m.n:find("^main_repos") and actif[m.n] == nil and not m.n:find("^suivi") and not m.n:find("^pied") and not m.n:find("^frein") and m.n ~= "palonnier" and not m.q:find("_G_PAUSE") then voir("bouge : "..m.q, m.haut - m.bas > 0.3 and 1 or 0, 1) end
	end
	for _, m in ipairs(L) do if m.q:find("_G_PAUSE") then voir("jamais de petit geste pour le joueur : "..m.q, m.haut - m.bas, 0) end end
	place, GLOBALEYE_PLACE = 1, 1 pas(4) suivre(300)
	for _, m in ipairs(L) do if m.q:find("_D_PAUSE") then voir("copilote joueur : pas de petit geste : "..m.q, m.haut - m.bas, 0) end end
	place, GLOBALEYE_PLACE = 2, 2 pas(4) suivre(1200)
	for _, m in ipairs(L) do if m.q:find("_G_PAUSE") then voir("vu de l'arrière, le pilote bouge : "..m.q, m.haut - m.bas > 0.3 and 1 or 0, 1) end end
	place, GLOBALEYE_PLACE = 0, 0 pas(4)
	local pose, main = 1, 0 for _ = 1, 60000 do update() pose, main = math.min(pose, v("CIGARE_POSE")), math.max(main, v("CIGARE_MAIN")) if v("CIGARE_POSE") + v("CIGARE_MAIN") ~= 1 then pose = 9 break end end
	voir("cigare : quitte le cendrier", pose, 0) voir("cigare : en main", main, 1)
	-- tasses et cigares : un clic lance le geste, à la place d'un autre comme à la sienne
	do
		local message = "" local ancien = print_message_to_user print_message_to_user = function(m) message = m end
		local function clic(nom) local h = n("CDE_"..nom) h.v = 1 - (h.v or 0) update() end
		local function pic(q, duree) local m, saut, avant = 0, 0, v(q) for _ = 1, duree / 0.02 do update() local x = v(q) m = math.max(m, x) if x > 0 and avant > 0 then saut = math.max(saut, math.abs(x - avant)) end avant = x end return m, saut end
		for c, q in pairs({CAFE_OP3 = "VIE_A3_CAFE", CAFE_OP4 = "VIE_A4_CAFE", CIGARE_OP5 = "VIE_A5_CIGARE", BOITE_CIGARES_OP5 = "VIE_A5_CIGARE"}) do
			for k = 1, 3 do -- à trois moments, dont un pendant d'autres gestes
				pas(31 * k) for _ = 1, 3000 do if v(q) == 0 then break end update() end
				clic(c) local m, saut = pic(q, q:find("CAFE") and 9 or 24) voir("clic "..c.." : geste entier", m > 0.97 and 1 or 0, 1) voir("clic "..c.." : sans saut", saut < 0.05 and 1 or 0, 1)
			end
		end
		for _, x in ipairs({{4, "CAFE_OP3", "VIE_A3_CAFE", "A3", 9}, {6, "CIGARE_OP5", "VIE_A5_CIGARE", "A5", 24}}) do
			place, GLOBALEYE_PLACE = x[1], x[1] pas(12) voir("joueur assis : pas de geste tout seul "..x[4], (pic(x[3], 200)), 0) clic(x[2]) voir("joueur assis : son clic marche "..x[4], pic(x[3], x[5]) > 0.97 and 1 or 0, 1) pas(8)
		end
		place, GLOBALEYE_PLACE = 0, 0
		n("CDE_CASQUE_OP3").v = 1 pas(12) message = "" clic("CAFE_OP3") voir("casque porté : pas de café", (pic("VIE_A3_CAFE", 14)), 0) voir("casque porté : un message le dit", message:find("casque") and 1 or 0, 1) n("CDE_CASQUE_OP3").v = 0 pas(8)
		n("TETE_A4_PARLE").v = 1 pas(8) clic("CAFE_OP4") voir("en train de parler : il attend", (pic("VIE_A4_CAFE", 4)), 0) n("TETE_A4_PARLE").v = 0 voir("puis il boit", pic("VIE_A4_CAFE", 9) > 0.97 and 1 or 0, 1)
		print_message_to_user = ancien
	end
	-- carnet d'Élodie (A1) et d'Inès (A2) : elles écrivent d'elles-mêmes ; planchette sortie, elles posent le stylo et n'écrivent plus
	for _, x in ipairs({{"A1", 1, 2}, {"A2", 2, 3}}) do
		local e, b, pl = "VIE_"..x[1].."_ECRIRE", "VIE_"..x[1].."_ECRIRE_BOUCLE", n("CDE_PLANCHETTE_OP"..x[2])
		pl.v = 0 pas(8)
		local mal, saut, a, lignes, fois = 0, 0, v(e), 0, 0
		for _ = 1, 60000 do update() local p, q = v(e), v(b) if q > 0 and p < 1 then mal = mal + 1 end if a == 0 and p > 0 then fois = fois + 1 end saut, lignes, a = math.max(saut, math.abs(p - a)), math.max(lignes, q), p end
		voir("carnet "..x[1].." : écrit en 20 minutes", fois >= 3 and fois <= 12 and 1 or 0, 1) voir("carnet "..x[1].." : va au bout de ses lignes", lignes > 0.95 and 1 or 0, 1) voir("carnet "..x[1].." : lignes seulement stylo en main", mal, 0) voir("carnet "..x[1].." : sans saut", saut < 0.05 and 1 or 0, 1)
		for _ = 1, 60000 do update() if v(b) > 0.3 then break end end pl.v = 0.5 local t0 for i = 1, 500 do update() if v(e) == 0 then t0 = i * 0.02 break end end
		voir("carnet "..x[1].." : planchette sortie, stylo posé en 4 s", t0 and t0 <= 4 and 1 or 0, 1) local m = 0 for _ = 1, 30000 do update() m = math.max(m, v(e)) end voir("carnet "..x[1].." : n'écrit pas sur la planchette", m, 0) pl.v = 0
		place, GLOBALEYE_PLACE = x[3], x[3] pas(12) m = 0 for _ = 1, 30000 do update() m = math.max(m, v(e)) end voir("carnet "..x[1].." : jamais tout seul pour le joueur", m, 0) place, GLOBALEYE_PLACE = 0, 0 pas(8)
	end
	-- volant : tenu à deux mains par les deux au décollage et en approche, sur les cuisses du copilote sinon
	voir("croisière : copilote mains sur les cuisses", v("VIE_D_MAIN_REPOS_GAUCHE"), 1) voir("croisière : ses bras ne suivent plus le volant", v("VIE_D_SUIVI_ROULIS_GAUCHE"), 0)
	n("S_FMA_LAT").v = "LOC" pas(4) for _, c in ipairs({"G", "D"}) do for _, m in ipairs({"GAUCHE", "DROITE"}) do voir("approche : main "..c.." "..m, v("VIE_"..c.."_MAIN_REPOS_"..m), 0) voir("approche : bras "..c.." "..m, v("VIE_"..c.."_SUIVI_ROULIS_"..m), 0.4) voir("approche : bras "..c.." "..m, v("VIE_"..c.."_SUIVI_TANGAGE_"..m), -0.3) end end
	-- pieds : avec les mains. Sur les pédales en approche, au plancher pour le copilote en croisière ; ils suivent le palonnier et les freins seulement s'ils y sont
	n("PALONNIER").v, n("S_PEDALE_FREIN_G").v, n("S_PEDALE_FREIN_D").v = -0.5, 0.8, 0.3 pas(3)
	for _, c in ipairs({"G", "D"}) do voir("approche : pied gauche "..c, v("VIE_"..c.."_PIED_GAUCHE"), 1) voir("approche : pied droit "..c, v("VIE_"..c.."_PIED_DROIT"), 1) voir("approche : palonnier "..c, v("VIE_"..c.."_PALONNIER"), -0.5) voir("approche : frein gauche "..c, v("VIE_"..c.."_FREIN_GAUCHE"), 0.8) voir("approche : frein droit "..c, v("VIE_"..c.."_FREIN_DROIT"), 0.3) end
	n("S_FMA_LAT").v = "" do local mal, saut, a = 0, 0, 1 for _ = 1, 400 do update() local m, p = v("VIE_D_MAIN_REPOS_GAUCHE"), v("VIE_D_PIED_GAUCHE") if m > 0.97 and p > 0 then mal = mal + 1 end saut, a = math.max(saut, math.abs(p - a)), p end voir("copilote : pieds rentrés avant que la main se pose", mal, 0) voir("pieds : sans saut", saut < 0.03 and 1 or 0, 1) end
	voir("croisière : pied gauche du copilote au plancher", v("VIE_D_PIED_GAUCHE"), 0) voir("croisière : pied droit du copilote au plancher", v("VIE_D_PIED_DROIT"), 0) voir("croisière : il ne suit pas le palonnier", v("VIE_D_PALONNIER"), 0) voir("croisière : ni les freins", v("VIE_D_FREIN_GAUCHE"), 0)
	do local bas = 1 for _ = 1, 30000 do update() bas = math.min(bas, v("VIE_G_PIED_GAUCHE")) if bas == 0 then break end end voir("pilote automatique : le commandant finit par poser les pieds", bas, 0) end
	n("MANCHE_L").v = 0.3 pas(1) voir("palonnier poussé : pied gauche vite sur la pédale", v("VIE_G_PIED_GAUCHE"), 1) voir("palonnier poussé : pied droit aussi", v("VIE_G_PIED_DROIT"), 1) voir("palonnier poussé : les mains aussi", v("VIE_G_MAIN_REPOS_DROITE"), 0) n("MANCHE_L").v = 0
	n("PALONNIER").v, n("S_PEDALE_FREIN_G").v, n("S_PEDALE_FREIN_D").v = 0, 0, 0
	n("VOLANT_ROULIS").v, n("VOLANT_TANGAGE").v = 0, 0
	EQUIPAGE_TOUJOURS_VISIBLE = false
end
update()
-- ballant du fil : nul au repos, borné, il dépasse puis se calme
voir("fil au repos : immobile", v("BALLANT_G_C"), 0, 0.02)
do
	local haut, bas, trop = 0, 0, 0
	jouer(0, 0, 0, 0, 0, 11.10, 0.61, -0.63) for _ = 1, 100 do update() end -- calmé, penché à gauche
	cam.p.z = moi.Position.z - 0.43 for _ = 1, 150 do t = t + 0.03 cb.onSimulationFrame() update() local b = v("BALLANT_G_C") haut, bas = math.max(haut, b), math.min(bas, b) if math.abs(b) >= 1 or b ~= b then trop = trop + 1 end end
	voir("se penche vite : le fil traîne", bas < -0.1 and 1 or haut > 0.1 and 1 or 0, 1) voir("puis dépasse de l'autre côté", bas < -0.05 and haut > 0.05 and 1 or 0, 1) voir("jamais hors de sa place", trop, 0)
	attendre(200) voir("le fil se calme", v("BALLANT_G_C"), 0, 0.02)
	get_param_handle("S_ACC").v = 0.3 attendre(20) voir("poussée : le fil part en arrière", v("BALLANT_G_A") < -0.05 and 1 or 0, 1) get_param_handle("S_ACC").v = 0 attendre(300) voir("poussée finie : calmé", v("BALLANT_G_A"), 0, 0.02)
end
print(essais.." essais, "..fautes.." faute(s)") if fautes > 0 then os.exit(1) end
