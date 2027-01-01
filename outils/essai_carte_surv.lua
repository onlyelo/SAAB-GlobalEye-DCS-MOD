-- Essai hors jeu de la carte des postes arrière (Systems/carte_surv.lua) au-dessus du Caucase, et état pour l'aperçu.
-- "/g/DCS World/bin/luae.exe" outils/essai_carte_surv.lua [état.txt] [portée] [page]
package.preload.terrain = function() return {GetTerrainConfig = function() local l = {} for _, q in ipairs({{"Sochi-Adler", -164500, 462000}, {"Gudauta", -196800, 516000}, {"Sukhumi-Babushara", -220500, 564400}, {"Senaki-Kolkhi", -281700, 647300}, {"Kutaisi", -284900, 684000}, {"Batumi", -355700, 617300}, {"Mineralnye Vody", -51200, 705700}, {"Nalchik", -125000, 760000}, {"Tbilisi-Lochini", -315700, 895600}, {"Krasnodar-Center", 11600, 367900}, {"Maykop", -26400, 458000}}) do l[#l + 1] = {display_name = q[1], reference_point = {x = q[2], y = q[3]}} end return l end, getRunwayList = function() return {} end} end
local texte = io.open("outils/essai_operateurs.lua"):read("*a")
local debut = texte:sub(1, texte:find("voir(\"menu au départ", 1, true) - 1)
AX, AZ, CONV = -250000, 640000, 6
debut = debut:gsub("OPE%.post_initialize%(%)", [[
function get_terrain_related_data(k) return k == "name" and "Caucasus" or nil end
function get_base_data() return setmetatable({getSelfCoordinates = function() return AX, 9000, AZ end, getHeading = function() return 0 end}, {__index = function() return function() return 0 end end}) end
%0]], 1):gsub("local OPE = charger", [[
function get_terrain_related_data(k) return k == "name" and "Caucasus" or nil end
function get_base_data() return setmetatable({getSelfCoordinates = function() return AX, 9000, AZ end, getHeading = function() return 0 end}, {__index = function() return function() return 0 end end}) end
OPE = charger]], 1):gsub("local function (%a+)", "function %1"):gsub("local (cmd)", "%1"):gsub("local fautes, essais, systemes", "fautes, essais, systemes")
assert(loadstring(debut))()
local I, S = 1, OPE.OP.surv
poser("PST_CONV", CONV)
poser("RTC1", 1) poser("RTC1_X", -300000) poser("RTC1_Z", 560000) poser("RTC1_NOM", "WP1") poser("RTC2", 2) poser("RTC2_X", -200000) poser("RTC2_Z", 700000) poser("RTC2_NOM", "STATION") poser("RTC3", 1) poser("RTC3_X", -120000) poser("RTC3_Z", 600000) poser("RTC3_NOM", "WP3")
local function mesure(k, id, cat, num, est, nord, alt, vit, rte, src, nom) piste(k, id, cat, num, est, nord, alt, vit, rte, src, nom) end
local function decor(t) -- t : secondes ; les pistes avancent
	local function p(k, id, cat, num, e, n, alt, vit, rte, src, nom) local d = vit * t / 3600 mesure(k, id, cat, num, e + d * math.sin(math.rad(rte)), n + d * math.cos(math.rad(rte)), alt, vit, rte, src, nom) end
	p(1, 1, 1, 101, 40, 0, 28000, 450, 270, 1, "UNK") p(2, 2, 1, 102, -30, -60, 22000, 420, 20, 9, "VIPER 1") p(3, 3, 1, 103, 110, 60, 31000 - t * 20, 510, 225, 5, "SU-27") p(4, 4, 2, 104, -90, -20, 0, 18, 90, 2, "TANKER") p(5, 1, 3, 105, 30, 20, 900, 25, 180, 2, "UNK")
	p(6, 2, 1, 106, -28, -62, 22500, 420, 20, 8, "VIPER 2") p(7, 3, 1, 107, 60, 95, 24000, 480, 200, 5, "MIG-29") p(8, 3, 1, 108, 63, 97, 24000, 480, 200, 5, "MIG-29") p(9, 2, 1, 109, 5, 35, 26000, 300, 90, 8, "TEXACO") p(10, 4, 1, 110, -120, 70, 35000, 440, 130, 1, "THY 423") p(11, 3, 3, 111, 70, 25, 900, 0, 0, 2, "SA-10")
	poser("PST_NB", 11)
end
decor(0) passer(1)
local temps = OPE.SURV.temps
for t = 10, 300, 10 do decor(t) passer(1) OPE.SURV.temps(9, {}) end
local function pixel(num) for k = 1, 44 do if v("EOP1_S"..k) and v("EOP1_S"..k) > 0 and v("EOP1_S"..k.."N") == num then return v("EOP1_S"..k.."X"), v("EOP1_S"..k.."Y"), k end end end
local function ordre(n) OPE.CLIC.FAIRE.direct(1, n) passer(0.3) end
local function grille_vers(x, z) local k = S.h / (v("OPS1_PORTEE") * 1852) return (z - v("EOP1_CE") * 1000) * k, -(x - v("EOP1_CN") * 1000) * k end
if not arg[1] then
	decor(0) passer(0.5)
	-- l'avion au centre, une piste à sa vraie place sur la grille du jeu
	voir("avion au centre", math.abs(v("EOP1_AX")) + math.abs(v("EOP1_AY")), 0)
	local c, s = math.cos(math.rad(CONV)), math.sin(math.rad(CONV))
	local x, y = pixel(101)
	local e = 40 * 1852 local gx, gy = grille_vers(AX + e * s, AZ + e * c)
	voir("piste sur la grille du jeu", math.abs(x - gx) + math.abs(y - gy) < 0.5, true)
	-- ce que montre un clic revient au même point du monde, quelle que soit la vue
	for _, portee in ipairs({20, 160, 320}) do poser("OPS1_PORTEE", portee) for _, q in ipairs({{100, -200}, {-300, 50}}) do
		for lib = 0, 1 do poser("OPS1_LIB", lib) poser("OPS1_GX", -180000) poser("OPS1_GZ", 700000) passer(0.2)
			local e, n = OPE.SURV.vers_monde(1, q[1], q[2]) local a, b = e * s + n * c, e * c - n * s local px, py = grille_vers(AX + a, AZ + b)
			voir("point de l'écran et retour, "..portee.." NM, vue "..lib, math.abs(px - q[1]) + math.abs(py - q[2]) < 0.1, true)
		end end end
	poser("OPS1_LIB", 0) poser("OPS1_PORTEE", 160) passer(0.3)
	-- déplacement
	poser("OPS1_SEL", 103) ordre(74) x, y = pixel(103) voir("CENTER TRACK : la piste au centre", math.abs(x) + math.abs(y) < 1, true) voir("CENTER TRACK : vue libre", v("OPS1_LIB"), 1) voir("l'autre poste ne bouge pas", v("OPS2_LIB"), 0)
	ordre(81) x, y = pixel(103) voir("N : la carte monte d'une demi-hauteur", math.abs(y - S.h / 2) < 1, true) ordre(83) x, y = pixel(103) voir("E : la carte part à droite", math.abs(x + S.h / 2) < 1, true)
	ordre(73) voir("CENTER ON US", v("OPS1_LIB") + math.abs(v("EOP1_AX")), 0)
	do -- curseur poussé contre le bord : la carte glisse
		poser("OPS1_CUR", 1) poser("OPS1_CX", 480) poser("OPS1_CY", 0) poser("OPS1_SEL", 0) local f = OPE.CLIC.FAIRE.direct for _ = 1, 8 do f(1, 14) passer(0.3) end
		voir("curseur au bord : la vue suit", v("OPS1_LIB") == 1 and v("OPS1_GZ") > AZ and v("OPS1_CX") < S.l, true) poser("OPS1_CUR", 0) ordre(73)
	end
	-- clic droit au bon endroit
	x, y = pixel(103) sur_ecran_1 = nil OPE.CLIC.zone(1, math.floor((S.y + y) / 26.25) * 30 + math.floor((S.x + x) / 45.3333) + 1) passer(0.3) voir("clic sur un hostile", v("OPS1_SEL"), 103)
	voir("ligne épaisse vers l'hostile choisi", v("EOP1_LH") * 10 + v("EOP1_LA"), 10) voir("lignes fines vers les trois autres", v("EOP1_LR1") + v("EOP1_LR2") + v("EOP1_LR3") + v("EOP1_LR4"), 3) voir("boîte de la ligne", v("EOP1_LB") == 1 and tostring(v("EOP1_LBT")):match("^%d%d%d/%d+$") ~= nil, true)
	ordre(77) voir("LINES OFF", v("EOP1_LH") + v("EOP1_LR1") + v("EOP1_LB"), 0) ordre(77) voir("LINES TRACK", v("EOP1_LH") * 10 + v("EOP1_LR1"), 10) ordre(77) voir("LINES HOSTILE", v("EOP1_LR1"), 1)
	-- étiquettes : aucune sur une autre
	for _, portee in ipairs({40, 80, 160, 240, 320}) do poser("OPS1_PORTEE", portee) passer(1)
		local b = {} for k = 1, 44 do local P = "EOP1_S"..k if (v(P) or 0) > 0 and (v(P.."L") or 0) > 0 then local l = math.max(#tostring(v(P.."T1")) * 17, #tostring(v(P.."T2")) * 15) * 0.62 b[#b + 1] = {v(P.."X") + v(P.."LX"), v(P.."Y") + v(P.."LY"), l, 34, v(P.."N")} end end
		local mal = 0 for i = 1, #b do for j = i + 1, #b do local p, q = b[i], b[j] if p[1] < q[1] + q[3] and p[1] + p[3] > q[1] and p[2] < q[2] + q[4] and p[2] + p[4] > q[2] then mal = mal + 1 end end end
		voir("étiquettes séparées à "..portee.." NM", mal, 0) voir("étiquettes présentes à "..portee.." NM", #b > 0, true)
	end
	poser("OPS1_PORTEE", 160) passer(0.5)
	-- filtres, propres au poste
	local n = v("EOP1_NB") ordre(85) voir("hostiles cachés", v("EOP1_NB"), n - 4) voir("cachés : comptés", v("EOP1_CACHES"), 4) voir("autre poste inchangé", v("OPS2_MASQ"), 0) ordre(85) voir("hostiles montrés", v("EOP1_NB"), n) ordre(90) voir("véhicules cachés", v("EOP1_NB"), n - 2) ordre(90)
	ordre(93) local a = v("OPS1_SEL") ordre(93) voir("NEXT HOSTILE : un autre", a ~= v("OPS1_SEL") and a > 0, true)
	-- route, traînées, lieux, courbe
	voir("route : point visé", v("EOP1_R2"), 2) voir("route : branche en cours depuis nous", v("EOP1_RLA2") == 1 and math.abs(v("EOP1_RL2X1")) + math.abs(v("EOP1_RL2Y1")) < 0.5, true) ordre(78) voir("route cachée", v("EOP1_R2") + v("EOP1_RL2"), 0) ordre(78)
	voir("traînées", v("EOP1_TP5"), 1) ordre(76) voir("traînées coupées", v("EOP1_TP1"), 0) ordre(76)
	voir("terrains", v("EOP1_AP1"), 1) voir("villes", v("EOP1_VI1"), 1) ordre(80) voir("lieux cachés", v("EOP1_AP1") + v("EOP1_VI1"), 0) ordre(80)
	poser("OPS1_SEL", 103) passer(0.5) voir("courbe d'altitude", v("EOP1_AL1") + v("EOP1_AL9"), 2)
	ordre(92) voir("bandeau audio ouvert", v("EOP1_BANDE"), 1) ordre(92) ordre(91) voir("panneau caché", v("OPS1_PANN"), 1) ordre(91)
	for k, p in pairs(P_()) do if k:match("^EOP%d_") and type(p.v) == "string" then local bon = p.v ~= "" and not tonumber(p.v) if not bon and not k:match("L%d+POS") then voir("texte sans danger "..k, p.v, "un texte") end end end
	local t = os.clock() for _ = 1, 4000 do OPE.update() end print(string.format("%.2f ms par passage", (os.clock() - t) / 4))
	print(essais.." essais, "..fautes.." faute(s)")
	return
end
decor(300) poser("OPS1_PORTEE", tonumber(arg[2]) or 160) poser("OPS1_SEL", 103) poser("PAGE_OP1", tonumber(arg[3]) or 1) if arg[3] == "2" then OPE.SetCommand(cmd.OP1_PAGE_MER, 1) end passer(1)
poser("NAV_CAP_TXT", 95) poser("S_ALT", 30000) poser("S_SOL", 420) poser("NAV_HEURE", "12:04:33") poser("ALIM_ECRAN_OP_1", 1)
local f = io.open(arg[1], "w") for k, p in pairs(P_()) do f:write(k, "\t", tostring(p.v), "\n") end f:close()
