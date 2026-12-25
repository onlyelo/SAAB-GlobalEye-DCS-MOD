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
