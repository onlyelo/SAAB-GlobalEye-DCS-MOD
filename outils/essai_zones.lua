-- Bullseye et dessins de l'éditeur, sans le jeu : vrai fichier Hooks (outils/passerelle/GlobalEyeZones.lua), vraie lecture au poste (Systems/dessins.lua).
-- "/g/DCS World/bin/luae.exe" outils/essai_zones.lua [mission extraite d'un .miz ...]
local fautes, essais = 0, 0
local function voir(t, ok) essais = essais + 1 if not ok then fautes = fautes + 1 print("FAUTE "..t) end end
local W = setmetatable({}, {__index = _G})
W.log = {INFO = 1, write = function() end} W.DCS = {setUserCallbacks = function(r) W.rappels = r end}
local c = assert(loadfile("outils/passerelle/GlobalEyeZones.lua")) setfenv(c, W) c()
local P = {} local function h(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
local function v(n) return P[n] and P[n].v or 0 end
local function poste() P = {} return dofile("mod/Cockpit/Scripts/Systems/dessins.lua")({h = h, mettre = function(n, x) h(n):set(x) end, lire_param = v, texte = function(s, n) return tostring(s):sub(1, n) end}) end
local function porter(D, l, n) -- comme les messages : morceaux dans le désordre
	local m = math.ceil(#l / 5) for k = math.max(1, m), 1, -1 do local t = {} for i = (k - 1) * 5 + 1, math.min(#l, k * 5) do t[#t + 1] = l[i] end D.lire(string.format("GEZ1|%d|%d|%d|", n or 1, k, math.max(1, m))..table.concat(t, ";")) end
end
local function o(t) t.mapX, t.mapY, t.visible = t.mapX or 0, t.mapY or 0, t.visible == nil or t.visible return t end
local M = {coalition = {blue = {bullseye = {x = 1000, y = -2000}}, red = {bullseye = {x = 5, y = 6}}}, drawings = {options = {hiddenOnF10Map = {Pilot = {Red = false, Blue = false}}}, layers = {
	{name = "Blue", visible = true, objects = {
		o{primitiveType = "Polygon", polygonMode = "rect", width = 20000, height = 10000, angle = 0, colorString = "0x0000ffff"},
		o{primitiveType = "TextBox", text = "ROZ;ALPHA|1\nsuite", colorString = "0xff0000ff", mapX = 3000, mapY = 4000},
		o{primitiveType = "Polygon", polygonMode = "arrow", angle = 11, colorString = "0x00ff00ff", points = {{x = 0, y = 0}, {x = 0, y = 10000}, {x = 500, y = 9000}}}}},
	{name = "Red", visible = true, objects = {o{primitiveType = "Line", points = {{x = 0, y = 0}, {x = 1, y = 1}}, colorString = "0xff0000ff"}}},
	{name = "Author", visible = true, objects = {o{primitiveType = "TextBox", text = "SECRET"}}},
	{name = "Common", visible = true, objects = {
		o{primitiveType = "Polygon", polygonMode = "circle", radius = 30000, colorString = "0xff0000ff"}, o{primitiveType = "Line", closed = false, points = {{x = -90000, y = 5000}, {x = 90000, y = 5000}}, colorString = "0xffff00ff"},
		o{primitiveType = "Line", points = {{x = 0 / 0, y = 0}, {x = "a", y = 2}}, colorString = "?"}, o{primitiveType = "TextBox", text = "CACHÉ", visible = false}}}}}}
local l = W.GLOBALEYE_ZONES(M, "blue") local tout = table.concat(l, "\n")
voir("bullseye du camp", l[1] == "B,1000,-2000") voir("rien du camp adverse ni de l'auteur", not tout:find("SECRET") and not tout:find("CACH") and #l == 6)
voir("rectangle : largeur d'est en ouest", tout:find("P,1,1,5000,-10000,5000,10000,-5000,10000,-5000,-10000", 1, true)) voir("texte nettoyé, première ligne", tout:find("T,2,3000,4000,ROZ ALPHA 1", 1, true))
voir("flèche tournée de 11 degrés : cap 101", tout:find("P,3,1,0,0,-1908,9816", 1, true))
voir("camp rouge : le sien", W.GLOBALEYE_ZONES(M, "red")[1] == "B,5,6") M.drawings.options.hiddenOnF10Map.Pilot.Blue = true voir("calque caché aux pilotes : respecté", #W.GLOBALEYE_ZONES(M, "blue") == 3)
voir("camp inconnu : calque commun seulement", #W.GLOBALEYE_ZONES(M, "") == 2) voir("mission sans dessin", #W.GLOBALEYE_ZONES({}, "blue") == 0)
local D = poste() porter(D, l)
voir("reçu : bullseye", v("EOP_BULL_ON") == 1 and v("EOP_BULL_X") == 1000 and v("EOP_BULL_Z") == -2000) voir("reçu : objets", v("EOP_DZ_N") == 5)
local function carte(i, x0, z0, portee, bord) D.carte(i, function(x, z) return (z - z0) / portee * 330, (x - x0) / portee * 330 end, bord or 330, x0, z0, portee) end
carte(1, 0, 0, 60000) voir("cercle entier", v("EOP1_D2_24") == 1 and v("EOP1_D2_25") == 0) voir("cercle : bon rayon", math.abs(math.sqrt(v("EOP1_D2_3X1") ^ 2 + v("EOP1_D2_3Y1") ^ 2) - 165) < 0.5) voir("texte", v("EOP1_DT1") == 2 and v("EOP1_DT1T") == "ROZ ALPHA 1" and math.abs(v("EOP1_DT1Y") - 16.5) < 0.1)
voir("ligne plus longue que la carte : coupée aux deux bouts", v("EOP1_D4_1") == 1 and math.abs(math.sqrt(v("EOP1_D4_1X1") ^ 2 + v("EOP1_D4_1Y1") ^ 2) - 330) < 0.5 and math.abs(math.sqrt(v("EOP1_D4_1X2") ^ 2 + v("EOP1_D4_1Y2") ^ 2) - 330) < 0.5)
carte(1, 0, 0, 5000) voir("carte à l'intérieur d'une zone : pas de trait", v("EOP1_D2_1") == 0) carte(2, 0, 0, 5000, {-300, -300, 300, 300}) voir("carte carrée : ligne au bord", v("EOP2_D4_1") == 0 or math.abs(v("EOP2_D4_1X1")) <= 300.01)
do local Q = poste() porter(Q, {"T,1,0,0,ALPHA", "T,1,100,100,BRAVO", "T,1,40000,0,CHARLIE"}, 3) Q.carte(1, function(x, z) return z / 60000 * 330, x / 60000 * 330 end, 330, 0, 0, 60000) voir("étiquettes superposées : une seule", v("EOP1_DT1T") == "ALPHA" and v("EOP1_DT2T") == "CHARLIE" and v("EOP1_DT3") == 0) end
D = poste() porter(D, l) carte(1, 0, 0, 60000)
D.carte(1) voir("page sans carte : effacé", v("EOP1_D1_1") + v("EOP1_D2_1") + v("EOP1_D4_1") + v("EOP1_DT1") == 0)
for _, m in ipairs({"", "GEZ1|", "GEZ1|9|1|99|B,1,1", "GEZ1|9|0|1|B,1,1", "GEZ1|10|1|1|P,9,1,1,1,2,2;B,x,1;T,1,1;;;P,1,1,5;Q,1", string.rep("9", 9000)}) do D.lire(m) end carte(1, 0, 0, 60000) voir("messages abîmés : sans effet", v("EOP_DZ_N") == 0)
for _, f in ipairs(arg or {}) do
	local E = {} local g = assert(loadfile(f)) setfenv(g, E) g()
	for _, camp in ipairs({"blue", "red"}) do
		local r = W.GLOBALEYE_ZONES(E.mission, camp) D = poste() porter(D, r)
		local b = E.mission.coalition[camp].bullseye
		local x, z = b and b.x or 0, b and b.y or 0
		local t0 = os.clock() for _ = 1, 40 do carte(1, x, z, 296000) end local ms = (os.clock() - t0) / 40 * 1000
		local n, t = 0, 0 for c, m in ipairs(D.PLACES) do for k = 1, m do n = n + v("EOP1_D"..c.."_"..k) end end for k = 1, 10 do t = t + (v("EOP1_DT"..k) > 0 and 1 or 0) end
		print(string.format("  %s, %s : %d objets, %d traits et %d textes sur la carte de 160 NM, %.2f ms", f:match("[^/\\]+$"), camp, #r, n, t, ms)) voir(f.." : lu", ms < 4)
		D.carte(7, function(a, c) return (c - z) / 296000 * 0.125, (a - x) / 296000 * 0.125 end, {-0.1097, -0.051, 0.1098, 0.145}, x, z, 500000)
		if camp == "blue" and v("EOP_DZ_N") > 5 then local s = io.open("efm/build/etats/zones_"..f:match("([^/\\]+)$")..".txt", "w") for nom, p in pairs(P) do if nom:find("^EOP[17]_D[%dT]") or nom == "EOP_DZ_N" then s:write(nom, "\t", tostring(p.v), "\n") end end s:close() end
	end
end
print(essais.." essais, "..fautes.." faute(s)")
