-- Charge les deux profils de touches hors du jeu et cherche les touches en double : luae outils/essai/profils.lua [liste]
local DCS = "G:/DCS World/"
local numeros, n = {}, 100000
local fautes = 0
local function env()
	local e = {}
	setmetatable(e, {__index = function(_, k) if _G[k] ~= nil then return _G[k] end if type(k) == "string" and k:find("^iCommand") then if not numeros[k] then n = n + 1 numeros[k] = n end return numeros[k] end end})
	e._ = function(t) return t end
	e.join = function(a, b) for _, v in ipairs(b) do a[#a + 1] = v end return a end
	e.log = {write = function() end, INFO = 1}
	return e
end
local par_defaut = {} -- touches par défaut du jeu, lues dans son fichier
local function charger(f, e)
	local c = assert(loadfile(f)) setfenv(c, e) return c()
end
local function profil(dossier, genre)
	local e = env()
	e.folder = "mod/"..dossier.."/"..genre.."/"
	e.external_profile = function(f) local e2 = env() e2.external_profile = e.external_profile e2.defaultDeviceAssignmentFor = e.defaultDeviceAssignmentFor e2.defaultFFB = function() end e2.MultiEngineDefaultDeviceAssignmentForThrust = function() end e2.folder = e.folder return charger(DCS..f, e2) end
	local ok, d = pcall(charger, DCS.."Scripts/Input/DefaultAssignments.lua", env())
	local table_defaut = ok and type(d) == "table" and d or {}
	e.defaultDeviceAssignmentFor = function(nom) par_defaut[nom] = true local t = table_defaut[nom] return t and (t.keyboard or t) or nil end
	return charger("mod/"..dossier.."/"..genre.."/default.lua", e)
end
for _, d in ipairs({"Input", "InputArriere"}) do
	for _, g in ipairs({"keyboard", "joystick"}) do
		local r, vu, doubles = profil(d, g), {}, 0
		for _, a in ipairs(r.keyCommands) do
			for _, c in ipairs(a.combos or {}) do if c.key then
				local l = {} for _, m in ipairs(c.reformers or {}) do l[#l + 1] = m end table.sort(l)
				local k = table.concat(l, "+").."+"..c.key
				if vu[k] and vu[k] ~= a.name then doubles = doubles + 1 print("  double "..d.."/"..g.." "..k.." : "..vu[k].." | "..a.name) end
				vu[k] = a.name
				if arg[1] == "liste" and g == "keyboard" and a.cockpit_device_id then print("  "..k, a.name) end
			end end
			if a.cockpit_device_id and not (a.down or a.pressed) then fautes = fautes + 1 print("FAUTE sans commande : "..tostring(a.name)) end
		end
		fautes = fautes + doubles
		print(string.format("%s/%s : %d commandes, %d axes, %d doubles", d, g, #r.keyCommands, #(r.axisCommands or {}), doubles))
	end
end
for nom, id in pairs(device_commands) do if type(id) == "number" and id > 3999 then fautes = fautes + 1 print("FAUTE numéro trop grand (DCS fausse la valeur) : "..nom.." "..id) end end
print(fautes.." faute(s)")
