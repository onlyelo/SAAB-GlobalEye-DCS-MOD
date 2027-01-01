-- Rejoue hors jeu le dessin d'un écran du poste (fichiers Ecrans/*.lua) avec un état de l'avion, et sort la liste des formes en JSON.
-- luae.exe outils/ecrans/apercu_jeu.lua <fichier d'état> <sortie.json> <ECRAN> [PARAM=valeur …]
local etat, sortie, nom = arg[1], arg[2], arg[3]
local S, COMMUN = "mod/Cockpit/Scripts/", "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"
LockOn_Options = {script_path = S, common_script_path = COMMUN}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
dofile("outils/ecrans/lfs_faux.lua")
_ = function(s) return s end
local P = {}
for l in io.lines(etat) do local k, v = l:match("^(%S+)\t(.*)$") if k then P[k] = tonumber(v) or v end end
for i = 4, #arg do local k, v = arg[i]:match("^([^=]+)=(.*)$") P[k] = tonumber(v) or v end
local function lire(p) return P[p] or 0 end
SCALE = 1
function SetScale(s) SCALE = s end function SetCustomScale() SCALE = 3 end function GetAspect() return 0.75 end function GetScale() return SCALE end function GetHalfWidth() return 0.1 end function GetHalfHeight() return 0.1 end
function MakeMaterial(n, c) local i = type(n) == "string" and n:match("Textures/fond/(.+)%.dds$") if i then return {c[1], c[2], c[3], c[4], image = i} end return c end
function get_terrain_related_data(k) return k == "name" and "Caucasus" or nil end
local AFF -- chiffres à segments des fenêtres du bandeau : dessinés avec leurs propres polygones
function MakeFont(d, c) if type(d) == "table" and d.texture and d.texture:find("relief_%d") then return {c[1], c[2], c[3], c[4], relief = tonumber(d.texture:match("relief_(%d)"))} end if type(d) == "table" and d.texture and d.texture:find("afficheur") then AFF = AFF or dofile(S.."Ecrans/police_afficheur.lua") return {c[1], c[2], c[3], c[4], aff = true} end return c end
function CreateElement(t) return {type = t} end
local liste, parnom = {}, {}
function Add(e) e.ordre = #liste + 1 liste[#liste + 1] = e if e.name then parnom[e.name] = e end end
function dofile_local(f) return dofile(f) end
ECRAN = nom
local m = loadfile(S.."Ecrans/"..nom.."/init.lua")
m()
local nues = {} for _, p in ipairs(pages[init_pageID or 1]) do if p ~= BASE then nues[#nues + 1] = page_subsets[p] end end
for _, p in ipairs(nues) do ECRAN, HUD = nil, nil dofile(p) end
-- place chaque élément
local function mul(a, b) return {a[1] * b[1] + a[3] * b[2], a[2] * b[1] + a[4] * b[2], a[1] * b[3] + a[3] * b[4], a[2] * b[3] + a[4] * b[4], a[1] * b[5] + a[3] * b[6] + a[5], a[2] * b[5] + a[4] * b[6] + a[6]} end
local function rot(a) local c, s = math.cos(a), math.sin(a) return {c, s, -s, c, 0, 0} end
local JEU = HUD and 3000 or 1 -- viseur : le jeu déplace 3000 fois plus (gain mesuré, voir MOUV dans briques.lua)
local places, plats = {}, 0
local function placer(e)
	if places[e] then return places[e] end
	local mat, vu = {1, 0, 0, 1, 0, 0}, true
	if e.parent_element then local q = placer(assert(parnom[e.parent_element], "parent absent "..tostring(e.parent_element))) mat, vu = q[1], q[2] end
	local x, y, r, texte = e.init_pos and e.init_pos[1] or 0, e.init_pos and e.init_pos[2] or 0, e.init_rot and math.rad(e.init_rot[1]) or 0, e.value
	for _, c in ipairs(e.controllers or {}) do
		local n = e.element_params and e.element_params[(c[2] or 0) + 1]
		local v = lire(n)
		if c[1] == "move_left_right_using_parameter" then x = x + v * c[3] * JEU
		elseif c[1] == "move_up_down_using_parameter" then y = y + v * c[3] * JEU
		elseif c[1] == "rotate_using_parameter" then r = r + v * c[3]
		elseif c[1] == "parameter_in_range" then vu = vu and type(v) == "number" and v > c[3] and v < c[4]
		elseif c[1] == "opacity_using_parameter" then vu = vu and (n == "ECLAT_VTH" or type(v) == "number" and v > 0) -- voile de nuit, fonds de carte : transparents à zéro
		elseif c[1] == "text_using_parameter" then
			local f = e.formats[(c[3] or 0) + 1]
			if f:find("%%s") then if type(v) == "number" then v = P[n] and tostring(v) or "?"..n end texte = f:format(v) else texte = f:format(type(v) == "number" and v or 0) end
		elseif c[1] == "line_object_set_point_using_parameters" then e.vertices[c[2] + 1] = {lire(e.element_params[c[3] + 1]) * c[5] * JEU, lire(e.element_params[c[4] + 1]) * c[6] * JEU} end
	end
	mat = mul(mat, mul({1, 0, 0, 1, x, y}, rot(r)))
	places[e] = {mat, vu, texte}
	return places[e]
end
local o = {}
local function n(v) return string.format("%.6g", v) end
for _, e in ipairs(liste) do
	local q = placer(e)
	local t = {}
	for i = 1, 6 do t[i] = n(q[1][i]) end
	local c = e.material or {255, 0, 255, 255}
	local s = '{"t":"'..e.type..'","m":['..table.concat(t, ",").."],\"vu\":"..tostring(q[2])..',"r":'..(e.h_clip_relation or 0)..',"dessine":'..tostring(e.isvisible ~= false)..',"c":['..table.concat(c, ",").."]"
	if e.vertices then local v = {} for i, p in ipairs(e.vertices) do v[i] = "["..n(p[1])..","..n(p[2]).."]" end s = s..',"v":['..table.concat(v, ",").."]" end
	if c.image then s = s..',"img":"'..c.image..'"' end
	if e.indices then s = s..',"i":['..table.concat(e.indices, ",").."]" end
	if c.relief then s = s..',"rel":'..c.relief..',"s":"'..tostring(q[3] or "")..'","h":'..n(e.stringdefs[1])
	elseif e.type == "ceStringPoly" and c.aff then
		local t, x, v, ix = tostring(q[3] or ""), 0, {}, {}
		local k = e.stringdefs[1] / AFF.unites
		if e.alignment:find("^Right") then x = -#t * AFF.avance elseif e.alignment:find("^Center") then x = -#t * AFF.avance / 2 end
		for i = 1, #t do for _, p in ipairs(AFF.traces[t:byte(i)] or {}) do local b = #v for _, a in ipairs(p) do v[#v + 1] = "["..n((x + (i - 1) * AFF.avance + a[1]) * k)..","..n((AFF.unites / 2 - a[2]) * k).."]" end for j = 1, #p - 2 do ix[#ix + 1] = b ix[#ix + 1] = b + j ix[#ix + 1] = b + j + 1 end end end
		s = s..',"v":['..table.concat(v, ",")..'],"i":['..table.concat(ix, ",").."]"
	elseif e.type == "ceStringPoly" then s = s..',"s":"'..tostring(q[3] or ""):gsub('"', "'")..'","h":'..n(e.stringdefs[1] * (HUD and 1000 or 1))..',"a":"'..e.alignment..'"' end
	if e.type == "ceSimpleLineObject" then s = s..',"e":'..n(e.width) end
	o[#o + 1] = s.."}"
	plats = plats + 1
end
local f = io.open(sortie, "w")
f:write('{"ecran":"'..nom..'","l":'..n(DALLE_L or 0.307)..',"h":'..n(DALLE_H or 0.23)..',"formes":['..table.concat(o, ",\n").."]}")
f:close()
print(nom, plats.." pièces")
