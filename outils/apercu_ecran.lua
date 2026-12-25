-- Dessine une page d'écran hors du jeu (SVG), pour vérifier la mise en page avant de lancer DCS.
-- "G:/DCS World/bin/luae.exe" outils/apercu_ecran.lua rendus/essai_dcs/navigation.svg
local sortie = arg[1]
local vrai_print = print
print = function() end
dofile("outils/essai_dcs.lua") -- charge les fonctions du jeu simulées
print = vrai_print
AVION = {x = -290000, z = 670000, alt = 3000, cap = math.rad(20), v = 150}
local param = {}
function get_param_handle(nom) param[nom] = param[nom] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return param[nom] end
GetSelf = function() return {listen_command = function() end, performClickableAction = function() end} end
sur_commande, sur_temps = nil, nil
dofile("mod/Cockpit/Scripts/Systems/navigation.lua") post_initialize()
for i = 1, 40 do AVION.x = AVION.x + math.cos(AVION.cap) * 7.5 AVION.z = AVION.z + math.sin(AVION.cap) * 7.5 update() end
local E, nom = {}, {}
local d = dofile
dofile = function(f) if f:find("elements_defs") then return end return d(f) end
MakeMaterial = function(_, c) return c end MakeFont = function(_, c) return c end CreateElement = function(t) return {type = t} end
set_circle = function(e, r1, r2) e.r, e.larg = (r1 + r2) / 2, r1 - r2 end
Add = function(e) E[#E + 1] = e nom[e.name] = e end
d("mod/Cockpit/Scripts/Ecrans/navigation.lua")
local f = io.open(sortie, "w")
local K = 4000
local function n(x) return string.format("%.2f", x) end
local function val(e, i) return param[e.element_params[i + 1]].v end
local function transfo(e)
	local t = e.parent_element and transfo(nom[e.parent_element]) or ""
	local p, rot = e.init_pos or {0, 0}, e.init_rot and e.init_rot[1] or 0
	local x, y = p[1], p[2]
	for _, c in ipairs(e.controllers or {}) do
		if c[1] == "move_left_right_using_parameter" then x = x + val(e, c[2]) * c[3]
		elseif c[1] == "move_up_down_using_parameter" then y = y + val(e, c[2]) * c[3]
		elseif c[1] == "rotate_using_parameter" then rot = rot + math.deg(val(e, c[2])) * c[3] end
	end
	return t.."translate("..n(x * K).." "..n(-y * K)..") rotate("..n(-rot)..") "
end
local function visible(e)
	for _, c in ipairs(e.controllers or {}) do if c[1] == "parameter_in_range" then local v = val(e, c[2]) if v <= c[3] or v >= c[4] then return false end end end
	return true
end
f:write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="-614 -460 1228 920" width="1228" height="920"><rect x="-614" y="-460" width="1228" height="920" fill="#030609"/>\n')
for _, e in ipairs(E) do if visible(e) and e.material then
	local c = "rgb("..e.material[1]..","..e.material[2]..","..e.material[3]..")"
	local t = transfo(e)
	if e.r then f:write('<circle transform="'..t..'" r="'..n(e.r * K)..'" fill="none" stroke="'..c..'" stroke-width="'..n(e.larg * K)..'"/>\n')
	elseif e.type == "ceSimpleLineObject" then f:write('<line x1="'..n(val(e, 1) * K)..'" y1="'..n(-val(e, 2) * K)..'" x2="'..n(val(e, 3) * K)..'" y2="'..n(-val(e, 4) * K)..'" stroke="'..c..'" stroke-width="'..n(e.width * K)..'"/>\n')
	elseif e.type == "ceStringPoly" then
		local v = e.formats and string.format(e.formats[1], val(e, 0)) or e.value
		f:write('<text transform="'..t..'" fill="'..c..'" font-family="Consolas" font-weight="bold" font-size="'..n(e.stringdefs[1] * K * 1.35)..'" dominant-baseline="central" text-anchor="'..(e.alignment:find("^Left") and "start" or e.alignment:find("^Right") and "end" or "middle")..'">'..v..'</text>\n')
	else
		local p = {} for _, v in ipairs(e.vertices) do p[#p + 1] = n(v[1] * K)..","..n(-v[2] * K) end
		f:write('<polygon transform="'..t..'" fill="'..c..'" points="'..table.concat(p, " ")..'"/>\n')
	end
end end
f:write("</svg>\n") f:close()
print(#E.." elements")
