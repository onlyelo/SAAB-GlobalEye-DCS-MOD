-- Vue du joueur sous la charge et sans oxygène (appelé par Systems/corps.lua, à chaque place, sur chaque PC). Rend une fonction (dt, place).
-- Écrit MB_VUE_TROUBLE, _BORD, _NOIR (dessinés par Ecrans/VOILE_VUE) et MB_SAUT, MB_SAUT_BARRE, MB_SAUT_Y (écrans, Ecrans/commun_page.lua).
-- Le jeu ne permet pas de vrai flou à un mod : des taches sombres qui flottent, les bords qui se ferment, puis le noir.
-- S_NZ et S_HYPOXIE viennent du modèle de vol. Chez un équipier elles arrivent une à deux fois par seconde : elles sont lissées.
dofile(LockOn_Options.script_path.."reglages_vue.lua")
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function part(x, a, b) return math.max(0, math.min(1, (x - a) / (b - a))) end
local v = {nz = 1, trouble = 0, bord = 0, noir = 0, hypoxie = 0}
local function vers(k, but, monte, descend) v[k] = v[k] + (but - v[k]) * (1 - math.exp(-V_DT / (but > v[k] and monte or descend))) return v[k] end
local t, prochain, reste, fort = 0, 0, 0, 0
return function(dt, place)
	V_DT = dt t = t + dt
	local nz = vers("nz", lire("S_NZ"), 0.3, 0.3)
	local h = lire("S_HYPOXIE")
	if place and place >= 2 and lire("CDE_OP"..(place - 1).."_OXYGENE") > 0.05 then h = 0 end -- opérateur qui a mis son oxygène sur 100 % ou SECOURS
	h = vers("hypoxie", h, 1.5, 4) * VUE.hypoxie
	local g = VUE.charge
	-- la vue se trouble en une seconde et met plus longtemps à revenir
	local trouble = math.max(vers("trouble", part(nz, 1.9, 3.2), 0.8, 2.2) * g, part(h, 0.05, 0.6) * (0.85 + 0.15 * math.sin(t * 1.1)))
	local bord = math.max(vers("bord", part(nz, 2.4, 4), 1.2, 2) * g, part(h, 0.15, 0.8))
	local noir = math.max(vers("noir", part(nz, 4, 5.5), 1.5, 2.5) * g, part(h, 0.7, 1) * 0.97)
	P.MB_VUE_TROUBLE:set(math.min(0.85, 0.85 * trouble ^ 0.8)) P.MB_VUE_BORD:set(math.min(1, bord)) P.MB_VUE_NOIR:set(math.min(0.98, noir))
	P.MB_VUE_X:set(0.06 * math.sin(t * 0.9)) P.MB_VUE_Y:set(0.05 * math.sin(t * 0.63 + 1))
	-- écrans : coupures brèves et irrégulières, jamais plus de deux par seconde
	local f = part(nz, 2.3, 3.5) * VUE.ecrans
	if f > 0 then
		prochain, reste = prochain - dt, reste - dt
		if prochain <= 0 then prochain, reste, fort = 0.5 + math.random() * (1.6 - 0.9 * math.min(1, f)), 0.05 + 0.08 * math.random(), 0.45 + 0.5 * math.random() end
	else prochain, reste = 0, 0 end
	P.MB_SAUT:set(f > 0 and reste > 0 and math.min(0.95, fort * (0.6 + 0.4 * f)) or 0)
	P.MB_SAUT_BARRE:set(math.min(0.6, f > 0 and 0.2 + 0.35 * f or 0))
	P.MB_SAUT_Y:set(1 - 2 * ((t * 0.7) % 1)) -- la barre descend l'écran, 1 = haut
end
