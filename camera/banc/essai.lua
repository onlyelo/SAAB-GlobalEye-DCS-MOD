-- Essais hors jeu de la vraie caméra. Lancer depuis le dossier du projet :
--   "G:/DCS World/bin/luae.exe" camera/banc/essai.lua            (sans le jeu : tout doit être refusé proprement)
--   camera/build/banc.exe "G:\DCS World\bin-mt" camera/banc/essai.lua   (avec les DLL du jeu et une toile fabriquée ; l'image n'est pas essayée)
local S = "mod/Cockpit/Scripts/"
io.stdout:setvbuf("no")
local fautes, controles = 0, 0
local function verifie(bon, quoi, vu) controles = controles + 1 if not bon then fautes = fautes + 1 print("FAUTE "..quoi.." : "..tostring(vu)) end end
local journal = os.getenv("TEMP").."\\GlobalEye_banc\\"
os.execute('mkdir "'..journal..'Logs" 2>nul')
os.remove(journal.."Logs\\GlobalEyeCamera.log")
LockOn_Options = {script_path = S}
lfs = {writedir = function() return journal end}
package.preload.lfs = function() return lfs end
local A = {cap = 0.6, tangage = 0.05, roulis = 0.3, x = -280000, y = 6000, z = 650000, t = 30000}
function get_base_data() return {getHeading = function() return -A.cap end, getPitch = function() return A.tangage end, getRoll = function() return A.roulis end, getSelfCoordinates = function() return A.x, A.y, A.z end, getWOW_NoseLandingGear = function() return A.sol or 0 end, getWOW_LeftMainLandingGear = function() return A.sol or 0 end, getWOW_RightMainLandingGear = function() return A.sol or 0 end} end
function get_absolute_model_time() return A.t end
local messages = 0
function print_message_to_user() messages = messages + 1 end
local vrai_dofile, change = dofile, {}
function dofile(f) local r = vrai_dofile(f) if f:find("reglages_camera_native") then for k, v in pairs(change) do CAMERA_NATIVE[k] = v end end return r end
local function neuf(t) change = t return vrai_dofile(S.."Systems/camera_native.lua") end
local function tourner(M, n, dt) for _ = 1, n do A.t = A.t + 0.02 M.pas(0.02) if dt then b_attendre(dt) end end end

-- réglages livrés et coupures
verifie((neuf({}).etat()) == "absente", "avant démarrage")
local M = neuf({palier = 0})
verifie(M.demarrer(2) == false and M.etat() == "coupee", "palier 0", M.etat())
io.open("mod/camera_native.off", "w"):close()
M = neuf({palier = 3})
local d = M.demarrer(2) M.viser(0, 0, 0) M.champ(10) M.voie("TV") M.pas(0.02) M.arreter()
verifie(d == false and M.etat() == "coupee", "fichier .off", M.etat())
os.remove("mod/camera_native.off")

if not b_toile then
	M = neuf({palier = 3})
	for i = 1, 1000 do
		verifie(M.demarrer(2) == false and M.etat() == "indisponible", "hors du jeu", M.etat())
		M.viser(i % 90, -i % 90, 0) M.champ(5) M.voie("IR_CHAUD_BLANC") M.pas(0.02) M.arreter()
	end
	print("raison : "..select(2, M.etat()))
	print(controles.." contrôles, "..fautes.." fautes") os.exit(fautes > 0 and 1 or 0)
end

-- avec les DLL du jeu
M = neuf({version = "2.9.0.1"})
verifie(not M.demarrer(2) and select(2, M.etat()):find("version"), "autre version du jeu", select(2, M.etat()))
for _, nom in ipairs({"get_camera@ccIndicator", "render_targets@", "SetHorAngle@", "get_cockpit_position", "GET_FLIR"}) do
	M = neuf({palier = 3, retirer = nom})
	verifie(not M.demarrer(2) and M.etat() == "indisponible" and select(2, M.etat()):find("absente"), "fonction retirée "..nom, select(2, M.etat()))
	M.viser(0, 0, 0) M.pas(0.02) M.arreter()
end
M = neuf({palier = 3})
verifie(M.demarrer(2) and M.etat() == "prete", "attend la toile", select(2, M.etat()))
tourner(M, 5)
M.arreter()
local numero = 2
verifie(b_toile(3), "toile fabriquée") -- comme device_init.lua : « mfd2 » est au rang 3
M = neuf({palier = 1})
verifie(M.demarrer(numero), "palier 1", select(2, M.etat())) tourner(M, 2)
verifie(M.etat() == "indisponible" and not b_branchee() and select(2, M.etat()):find("palier 1"), "palier 1 ne branche rien", select(2, M.etat()))
M = neuf({palier = 2}) M.demarrer(numero) M.viser(0, 0, 0) tourner(M, 5)
verifie(M.etat() == "prete" and not b_branchee(), "palier 2 ne branche rien", select(2, M.etat())) M.arreter()

-- palier 3 : genres essayés l'un après l'autre
M = neuf({palier = 3, essai_s = 0.05, ecran_tv = 0})
M.demarrer(numero) M.champ(10) M.viser(90, 0, 0) tourner(M, 1)
verifie(b_branchee(), "palier 3 branché", select(2, M.etat()))
local vus = {}
for _ = 1, 40 do M.viser(90, 0, 0) tourner(M, 1, 12) vus[(b_image())] = true end
local n = 0 for k in pairs(vus) do n = n + 1 verifie(k >= 1 and k <= 6, "genre essayé", k) end
verifie(n == 6 and messages >= 6, "les six genres passent", n)
verifie(M.etat() == "active", "active", M.etat())
verifie(M.voie("IR_CHAUD_BLANC") == false and M.voie("TV") == true and M.voie("AUTRE") == false, "infrarouge refusé au palier 3")
M.arreter()
verifie(not b_branchee() and M.etat() == "coupee", "toile rendue", M.etat())

-- géométrie : la caméra rend ce qu'on vise
local function proche(a, b, tol) return math.abs(a - b) < (tol or 1e-3) end
local function voir(cap, tangage, roulis, az, site, pench, champ)
	A.cap, A.tangage, A.roulis = cap, tangage, roulis
	M.arreter() M.demarrer(numero) M.champ(champ) M.viser(az, site, pench) tourner(M, 1)
	local r = {b_image()} local e = {genre = r[1]}
	for i, k in ipairs({"avant", "haut", "droite", "place"}) do e[k] = {r[3 * i - 1], r[3 * i], r[3 * i + 1]} end
	e.champ, e.vertical, e.format, e.pres, e.loin = r[14], r[15], r[16], r[17], r[18]
	return e
end
M = neuf({palier = 4, ecran_tv = 2})
local e = voir(0, 0, 0, 0, 0, 0, 24)
verifie(e.genre == 2 and proche(e.avant[1], 1) and proche(e.haut[2], 1) and proche(e.droite[3], 1), "droit devant, cap nord")
verifie(proche(e.champ, math.rad(24)) and proche(e.vertical, 2 * math.atan(math.tan(math.rad(12)) * 3 / 4)) and proche(e.format, 4 / 3) and e.pres == 4.5 and e.loin == 150000, "champ", math.deg(e.champ))
verifie(proche(e.place[1], A.x + 10.12, 0.05) and proche(e.place[2], A.y - 1.644, 0.01) and proche(e.place[3], A.z, 0.05), "place de la boule", e.place[1] - A.x)
A.sol = 1 e = voir(0, 0, 0, 0, 0, 0, 24) verifie(math.abs(e.pres - 0.7) < 1e-4, "au sol : la piste sous la boule est gardée", e.pres) A.sol = 0 e = voir(0, 0, 0, 0, 0, 0, 24) verifie(e.pres == 4.5, "en vol : antenne masquée", e.pres)
do local x, y, z = b_point() verifie(x and proche(x, e.place[1], 0.05) and proche(y, e.place[2], 0.05) and proche(z, e.place[3], 0.05), "point du monde donné au jeu", x) end
M = neuf({palier = 4, ecran_tv = 0}) M.demarrer(2) M.champ(24) M.viser(0, 0) M.genre(4) tourner(M, 2) verifie(b_image() == 4 and M.pas() == 0, "genre TV imposé", b_image()) M.genre(0) tourner(M, 2) verifie(b_image() >= 1 and b_image() <= 6 and M.pas() >= 1, "genre TV : reprise des essais", b_image()) M.arreter() M = neuf({palier = 4, ecran_tv = 2})
e = voir(0, 0, 0, 90, 0, 0, 24) verifie(proche(e.avant[3], -1), "azimut positif à gauche", e.avant[3])
e = voir(0, 0, 0, 0, -30, 0, 24) verifie(proche(e.avant[2], -0.5), "site négatif vers le bas", e.avant[2])
e = voir(math.pi / 2, 0, 0, 0, 0, 0, 24) verifie(proche(e.avant[3], 1), "cap est", e.avant[3])
e = voir(0, 0.2, 0, 0, 0, 0, 24) verifie(proche(e.avant[2], math.sin(0.2)), "tangage à cabrer", e.avant[2])
e = voir(0, 0, 0.3, 0, 0, 0, 24) verifie(proche(e.haut[3], math.sin(0.3)), "avion penché à droite", e.haut[3])
e = voir(0, 0, 0.3, 0, 0, -math.deg(0.3), 24) verifie(proche(e.haut[2], 1), "roulis qui redresse", e.haut[2])
e = voir(0.7, 0.1, 0.4, 37, -22, nil, 24) verifie(proche(e.droite[2], 0), "horizon tenu droit sans roulis donné", e.droite[2])
e = voir(0.7, 0.1, 0.4, 37, -90, nil, 0.05) verifie(proche(e.champ, math.rad(0.2), 1e-5) and e.avant[1] == e.avant[1], "plein bas et champ minimum", math.deg(e.champ))
-- même calcul que Systems/boule.lua : un point du monde passé dans les axes de l'avion doit revenir dans sa direction
for i = 1, 200 do
	local g, s, c, q, r = i * 0.7, math.rad(-80 + i * 0.8), i * 0.31, math.sin(i) * 0.3, math.cos(i) * 0.6
	local a, d, h = math.cos(s) * math.cos(g), math.cos(s) * math.sin(g), math.sin(s)
	a, h = a * math.cos(q) + h * math.sin(q), h * math.cos(q) - a * math.sin(q)
	d, h = d * math.cos(r) - h * math.sin(r), h * math.cos(r) + d * math.sin(r)
	e = voir(c, q, r, -math.deg(math.atan2(d, a)), math.deg(math.asin(h)), 0, 5)
	verifie(proche(e.avant[1], math.cos(s) * math.cos(g + c)) and proche(e.avant[2], math.sin(s)) and proche(e.avant[3], math.cos(s) * math.sin(g + c)), "aller et retour "..i)
end
-- infrarouge : seulement une fois la TV active
e = voir(0, 0, 0, 0, 0, 0, 24)
verifie(M.voie("IR_CHAUD_BLANC") == false, "infrarouge avant la TV")
for _ = 1, 3 do M.viser(0, 0, 0) b_image() tourner(M, 1) end
verifie(M.etat() == "active" and M.voie("IR_CHAUD_BLANC") == true and M.voie("IR_CHAUD_NOIR") == false, "infrarouge après la TV", M.etat())
tourner(M, 1) verifie((b_image()) == 7, "genre infrarouge du jeu", (b_image()))
-- coupure en marche
io.open("mod/camera_native.off", "w"):close() tourner(M, 60, 20)
verifie(M.etat() == "coupee" and not b_branchee(), "coupée en marche", M.etat()) os.remove("mod/camera_native.off")
-- valeurs folles
M.demarrer(numero) M.champ(0 / 0) M.champ(-5) M.viser(0 / 0, 0, 0) M.viser(0, 1 / 0, 0) M.viser(0, 0, 0) tourner(M, 1) e = {b_image()}
verifie(e[2] == e[2] and e[14] == e[14] and e[14] > 0, "valeurs folles ignorées")
-- 1000 démarrages, branchements et arrêts
for _ = 1, 50 do voir(0, 0, 0, 10, -10, 0, 5) end
collectgarbage() local avant = b_memoire()
for i = 1, 1000 do voir(0, 0, 0, i % 180, -i % 90, 0, 5) end
M.arreter() collectgarbage() local apres = b_memoire()
print(string.format("mémoire : %.0f Ko puis %.0f Ko après 1000 cycles", avant, apres)) verifie(apres - avant < 512, "fuite", apres - avant)
-- toile détruite par le jeu sans prévenir, puis nouvelle toile
M.demarrer(numero) M.viser(0, 0, 0) tourner(M, 1) verifie(b_branchee(), "rebranchée")
b_detruire() tourner(M, 3) verifie(M.etat() == "prete", "toile détruite", select(2, M.etat())) M.arreter()
b_toile(3) M.demarrer(numero) M.viser(0, 0, 0) tourner(M, 1) verifie(b_branchee(), "nouvelle toile", select(2, M.etat()))
-- deux caméras à la fois : la boule sur mfd2, celle de la VTH sur mfd1, infrarouge d'emblée ; rien ne passe de l'une à l'autre
M.arreter()
local V = {fixe = 1, voie = 1, proche = 1}
M = neuf({palier = 4}) local F = M.avant
verifie(not M.demarrer(2, 1) or (tourner(M, 1) or not b_branchee()), "deux attendues, une seule : rien de branché") M.arreter()
b_choisir(1) b_toile(2) b_choisir(0)
verifie(M.demarrer(2, 1) and F.demarrer(1, 2, V), "les deux démarrent", select(2, F.etat()))
A.cap, A.tangage, A.roulis = 0.7, 0.1, 0.4
local lieu = CAMERA_NATIVE.vth[1]
M.champ(5) M.viser(50, -40, nil) F.champ(51) F.viser(0, 0, 0, lieu) tourner(M, 1) tourner(F, 1)
b_choisir(0) verifie(b_branchee(), "boule branchée", select(2, M.etat())) local b = {b_image()}
b_choisir(1) verifie(b_branchee(), "avant branchée", select(2, F.etat())) local v = {b_image()}
verifie(v[1] == 7 and b[1] >= 1 and b[1] <= 6, "avant en infrarouge dès le départ, boule en couleurs", v[1].." "..b[1])
verifie(proche(b[14], math.rad(5)) and proche(v[14], math.rad(51)), "chacune son champ") verifie(v[17] == 1 and b[17] == 4.5, "chacune son plan proche", v[17])
verifie(proche(v[2], math.cos(0.1) * math.cos(0.7)) and proche(v[3], math.sin(0.1)) and proche(v[4], math.cos(0.1) * math.sin(0.7)), "avant : dans l'axe du nez", v[3])
verifie(math.abs(v[10]) > 0.3, "avant : penche avec l'avion", v[10]) verifie(proche(b[9], 0), "boule : horizon droit", b[9])
verifie(M.voie("IR_CHAUD_BLANC") == false, "la voie de l'une ne change pas l'autre")
b_choisir(1) b_image() tourner(F, 1) verifie(F.etat() == "active", "avant active", F.etat())
F.arreter() b_choisir(1) verifie(not b_branchee(), "avant rendue seule") b_choisir(0) verifie(b_branchee(), "la boule continue")
F.demarrer(1, 2, V) F.viser(0, 0, 0, lieu) tourner(F, 1) M.arreter() verifie(not b_branchee(), "boule rendue seule") b_choisir(1) verifie(b_branchee(), "l'avant continue")
for i = 1, 200 do M.demarrer(2, 1) M.viser(i % 90, 0, 0) tourner(M, 1) if i % 2 == 0 then F.arreter() F.demarrer(1, 2, V) end F.viser(0, 0, 0, lieu) tourner(F, 1) M.arreter() end verifie(b_branchee(), "allumées et éteintes 200 fois")
-- témoin : resté d'un arrêt net du jeu, il coupe la caméra concernée seulement
local function existe(f) local x = io.open(f, "rb") if x then x:close() end return x ~= nil end
local temoin = journal.."Logs\\GlobalEyeCamera_avant.en_cours"
verifie(existe(temoin), "témoin posé") F.arreter() verifie(not existe(temoin), "témoin ôté à l'arrêt")
io.open(temoin, "w"):close() verifie(not F.demarrer(1, 2, V) and F.etat() == "coupee" and select(2, F.etat()):find("arrêté net"), "arrêt net : coupée", select(2, F.etat())) verifie(M.demarrer(2, 1), "arrêt net : l'autre marche") os.remove(temoin)
F.demarrer(1, 2, V) M.viser(0, 0, 0) tourner(M, 1) for _ = 1, 110 do F.viser(0, 0, 0, lieu) b_choisir(1) b_image() tourner(F, 1, 50) end verifie(not existe(temoin), "témoin ôté après cinq secondes d'image") b_choisir(0) verifie(b_branchee(), "les deux branchées à la fin")
-- ancien poste détruit après l'ouverture du nouveau : il ne rend pas la toile du nouveau (correction venue du Tigre)
M.arreter() F.arreter() M = neuf({palier = 4}) F = M.avant verifie(M.demarrer(2, 1) and F.demarrer(1, 2, V), "nouveau poste démarré", select(2, M.etat())) M.viser(0, 0, 0) F.viser(0, 0, 0, lieu) tourner(M, 1) tourner(F, 1)
for _ = 1, 3 do collectgarbage() end b_choisir(1) verifie(b_branchee(), "ancien poste fermé : l'avant continue") b_choisir(0) verifie(b_branchee(), "ancien poste fermé : la boule continue")
print(controles.." contrôles, "..fautes.." fautes") -- fin sans arreter() : le banc regarde si la toile est rendue
if fautes > 0 then error(fautes.." fautes") end
