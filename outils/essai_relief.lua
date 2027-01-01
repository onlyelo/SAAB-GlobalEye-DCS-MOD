-- Essai de la carte du relief sans le jeu, sur un sol inventé et lent à lire (comme un disque qui charge) : temps par pas, zooms, virage.     "G:/DCS World/bin/luae.exe" outils/essai_relief.lua
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P, T, lus = {}, 0, 0
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) CONTROLE(n, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
log = {INFO = 1, write = function(_, _, t) print("   "..t) P.FINIE = t:find("fine") end}
os.clock = function() T = T + 1e-6 return T end -- horloge simulée : seule la lecture du sol coûte
local COUT, vus = 0.00015, {} -- secondes par lecture, d'après le journal de Luke (30 s pour la portée de 320 NM)
local function lire(x, z) lus = lus + 1 local c = math.floor(x / 50) * 1e6 + math.floor(z / 50) T = T + (vus[c] and 1e-6 or COUT) vus[c] = true end
package.loaded.terrain = {GetHeight = function(x, z) lire(x, z) return math.max(0, 900 * math.sin(x / 9000) + 700 * math.cos(z / 7000)) end, GetSurfaceType = function(x, z) lire(x, z) return "sea" end}
local X, Z, CAP = 0, 0, 0.3
function get_base_data() return {getSelfCoordinates = function() return X, 3000, Z end, getHeading = function() return -CAP end} end
dofile("mod/Cockpit/Scripts/Ecrans/reglages_navigation.lua")
local carte = dofile("mod/Cockpit/Scripts/Systems/relief_carte.lua")
local fautes, essais = 0, 0
local function verifier(t, ok) essais = essais + 1 print((ok and "ok    " or "FAUTE ")..t) if not ok then fautes = fautes + 1 end end
local function rangees() local n = 0 for j = 1, RELIEF_CARTE.rangees do local v = P["RCP_"..j].v if type(v) == "string" and #v == RELIEF_CARTE.colonnes then n = n + 1 end end return n end
local PAS, pire = 0.05, 0
local function avancer(s, stop) -- avance de s secondes de vol ; rend le temps mis pour que stop() soit vrai
	for k = 1, s / PAS do
		X = X + 220 * PAS * math.cos(CAP) Z = Z + 220 * PAS * math.sin(CAP)
		local t = T carte(PAS, true, false) pire = math.max(pire, T - t)
		if stop and stop() then return k * PAS end
	end
end
local function visible() return P.RCP_M.v > 0 end
P.NAV_FOND = nil get_param_handle("NAV_FOND"):set(4)
for _, portee in ipairs(PORTEES) do
	get_param_handle("NAV_PORTEE"):set(portee) pire, P.FINIE = 0, nil
	carte(PAS, true, false)
	local t = visible() and 0 or avancer(120, visible)
	verifier(string.format("%d NM : première image en %.1f s, %d rangées", portee, t or -1, rangees()), t and t < 9 and rangees() == RELIEF_CARTE.rangees)
	avancer(200, function() return P.FINIE end) avancer(60)
	verifier(string.format("%d NM : %.1f ms au pire par pas", portee, pire * 1000), pire < 0.008)
end
X, Z = 300000, 300000 -- pays jamais vu : on zoome et dézoome sur place
get_param_handle("NAV_PORTEE"):set(40) P.FINIE = nil avancer(200, function() return P.FINIE end) avancer(120)
for _, portee in ipairs({80, 160}) do
	get_param_handle("NAV_PORTEE"):set(portee) local t = avancer(5, visible) P.FINIE = nil
	verifier(string.format("zoom arrière à %d NM : première image en %.2f s", portee, t or -1), t and t < 3.5) avancer(200, function() return P.FINIE end) avancer(60)
end
get_param_handle("NAV_PORTEE"):set(20) verifier("zoom avant de 160 à 20 NM", avancer(8, visible)) P.FINIE = nil avancer(200, function() return P.FINIE end)
for _, portee in ipairs({40, 80, 160, 40, 20}) do
	local avant = lus get_param_handle("NAV_PORTEE"):set(portee)
	local t = avancer(5, visible) avancer(1)
	verifier(string.format("retour à %d NM : %.2f s, %d lectures du sol", portee, t or -1, lus - avant), t and t <= 3 and lus - avant < 6000)
end
get_param_handle("NAV_PORTEE"):set(160) avancer(3) pire = 0
for _ = 1, 600 do CAP = CAP + 0.05 * PAS avancer(PAS) end
verifier(string.format("virage : %.1f ms au pire par pas, image toujours là", pire * 1000), pire < 0.008 and visible() and math.abs(P.RCP_R.v) < 0.2)
print(string.format("%d essais, %d faute(s)", essais, fautes))
