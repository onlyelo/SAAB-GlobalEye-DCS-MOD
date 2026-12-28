-- Remplace le module lfs du jeu quand on rejoue le poste hors jeu : liste seulement les fiches du mod.
package.preload["lfs"] = function()
	local function liste(d) local l, p = {}, io.popen('dir /b "'..d:gsub("/", "\\")..'" 2>nul') if p then for f in p:lines() do l[#l + 1] = f end p:close() end return l end
	return {
		writedir = function() return "absent/" end,
		attributes = function(d) return #liste(d) > 0 and {mode = "directory"} or nil end,
		dir = function(d) local l, i = liste(d), 0 return function() i = i + 1 return l[i] end end,
	}
end
get_terrain_related_data = get_terrain_related_data or function() return nil end
-- Prises réseau muettes : sinon un essai hors jeu parle au DCS ouvert sur le même PC (touches qui basculent avant/arrière). essai_capteurs et essai_reseau gardent les vraies.
local vrai_loadlib = package.loadlib
package.loadlib = function(f, n)
	if not tostring(f):find("lua%-socket") then return vrai_loadlib(f, n) end
	local function rien() end
	return function() return {gettime = os.clock, udp = function()
		return {settimeout = rien, close = rien, receive = rien, receivefrom = rien, setsockname = function() return 1 end, setpeername = function() return 1 end, send = function(_, m) return #m end, sendto = function(_, m) return #m end}
	end} end
end
