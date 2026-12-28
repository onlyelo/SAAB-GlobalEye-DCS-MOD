-- Partitions de régimes stables, pour mesurer et écouter les bruits de cabine : luae outils/sons/regimes.lua <bruits.lua> <dossier de sortie> <secondes>. Voir mesurer.mjs.
local FICHIER, SORTIE, DUREE = arg[1], arg[2], tonumber(arg[3])
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P, S, siege, f, t = {}, {}, 0, nil, 0
function get_param_handle(k) P[k] = P[k] or {v = 0, get = function(s) return s.v end, set = function(s, v) s.v = v end} return P[k] end
function make_default_activity() end
function get_player_crew_index() return siege end
function create_sound_host() return {create_sound = function(_, nom) local s = {nom = nom:match("/(.+)"), lances = 0, haut = 1, vol = 0, saut_h = 0, saut_v = 0} S[#S + 1] = s
	function s:update(h, v) if self.joue then self.saut_h = math.max(self.saut_h, math.abs(h / self.haut - 1)) self.saut_v = math.max(self.saut_v, math.abs(v - self.vol)) end self.haut, self.vol = h, v end
	function s:play_continue() self.joue = true self.lances = self.lances + 1 end
	function s:stop() self.joue = nil end
	function s:play_once() if f and t >= 0 then f:write(string.format("C %.2f %s %.3f %.4f\n", t, self.nom, self.haut, self.vol)) end end
	return s end} end
log = {INFO = 0, write = function(_, _, m) error(m) end}
local function regime(nom, place, v)
	P, S, siege, f = {}, {}, place, nil math.randomseed(11) dofile(FICHIER) post_initialize()
	for k, x in pairs(v) do get_param_handle(k).v = x end
	t = -10 while t < -0.001 do update() t = t + 0.05 end t = 0
	for _, s in ipairs(S) do s.lances, s.saut_h, s.saut_v = 0, 0, 0 end
	f = io.open(SORTIE.."/"..nom..".txt", "wb") local relances, saut_h, saut_v = 0, 0, 0
	for i = 0, DUREE * 20 do t = i * 0.05 update() for j, s in ipairs(S) do if s.joue then f:write(string.format("B %.2f %s#%d %.5f %.5f\n", t, s.nom, j, s.haut, s.vol)) end end end
	f:close() for _, s in ipairs(S) do relances = relances + s.lances saut_h = math.max(saut_h, s.saut_h) saut_v = math.max(saut_v, s.saut_v) end
	print(string.format("%-20s boucles relancées %d ; plus grande marche : hauteur %.3f %%, volume %.4f", nom, relances, saut_h * 100, saut_v))
end
local function avec(n1, cas, plus) local v = {S_N1_G = n1, S_N1_D = n1, S_N2_G = 60 + (n1 - 24) * 0.46, S_N2_D = 60 + (n1 - 24) * 0.46, S_CAS = cas, S_SOL = cas, S_NZ = 1, S_PACK_G = 1, S_PACK_D = 1} for k, x in pairs(plus or {}) do v[k] = x end return v end
local train = {S_TRAIN1 = 1, S_TRAIN2 = 1, S_TRAIN3 = 1, S_VOLETS = 30}
regime("apu", 0, {S_APU = 100, S_SOL_VOL = 1, S_NZ = 1})
regime("ralenti", 0, avec(24, 0, {S_SOL_VOL = 1}))
regime("roulage", 0, avec(28, 20, {S_SOL_VOL = 1}))
regime("decollage", 0, avec(92, 135, {S_SOL_VOL = 1, S_VOLETS = 15}))
regime("montee", 0, avec(90, 290))
regime("croisiere", 0, avec(85, 270))
regime("croisiere_arriere", 3, avec(85, 270))
regime("finale", 0, avec(48, 140, train))
