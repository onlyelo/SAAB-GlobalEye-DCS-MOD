-- Boutons des écrans arrière en JSON, pour la démo web : luae outils/demo/boutons.lua > demo_arriere/boutons.json
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
dofile("mod/Cockpit/Scripts/Ecrans/reglages_operateur.lua")
local function j(v)
	local t = type(v)
	if t == "number" then return v ~= v and "null" or v > 1e8 and "1e9" or v < -1e8 and "-1e9" or (string.format("%.4f", v):gsub("%.?0+$", "")) end
	if t == "string" then return '"'..v:gsub('\\', '\\\\'):gsub('"', '\\"')..'"' end
	if t == "boolean" then return tostring(v) end
	if t ~= "table" then return "null" end
	local l = {}
	local n = 0 for _ in pairs(v) do n = n + 1 end
	if #v == n then for _, q in ipairs(v) do l[#l + 1] = j(q) end return "["..table.concat(l, ",").."]" end
	local c = {} for k in pairs(v) do c[#c + 1] = tostring(k) end table.sort(c)
	for _, k in ipairs(c) do local q = v[k] if q == nil then q = v[tonumber(k)] end l[#l + 1] = '"'..k..'":'..j(q) end
	return "{"..table.concat(l, ",").."}"
end
local G = {} for _, g in ipairs(OP.groupes) do G[#G + 1] = j({si = g.si, zone = g.zone, boutons = g.boutons}) end
io.write('{"groupes":[\n', table.concat(G, ",\n"), '\n],\n"radios":', j(OP.radios), ',\n"ecoutes":', j(OP.ecoutes), ',\n"lumieres":', j(OP.lumieres), ',\n"actions":', j(OP.actions), ',\n"categories":[')
for k, q in ipairs(OP.categories) do io.write(k > 1 and "," or "", string.format('{"nom":"%s","debut":%d,"fin":%d}', q[1], q.debut, q.fin)) end
io.write("]}\n")
