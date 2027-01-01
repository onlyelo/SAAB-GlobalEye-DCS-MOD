-- Image radar du sol hors du jeu, sur un relief inventé : "/g/DCS World/bin/luae.exe" outils/radar_sol/apercu.lua [taille en milles, ou RBM, ou HRM] [n° de portée] [n° de côté] [secondes] [sens de l'écran, 1 ou 2] [km de plus entre l'avion et le relief] > image.pgm
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P = {}
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
local T = {GetTerrainConfig = function() return {{roadnet = "a"}} end, getRunwayList = function() return {{edge1x = 31000, edge1y = -1800, edge2x = 33000, edge2y = -500}} end}
local function mont(x, z, a, b, h, r) return h * math.exp(-((x - a) ^ 2 + (z - b) ^ 2) / r ^ 2) end
function T.GetHeight(x, z) return math.max(0, 200 + mont(x, z, 28000, 3000, 1500, 1800) + mont(x, z, 36000, -3500, 1800, 2500) + 60 * math.sin(x / 700) * math.cos(z / 900) + 25 * math.sin(x / 210 + z / 160)) end
function T.GetSurfaceType(x, z) return math.abs(z + 4500 - 900 * math.sin(x / 2500)) < 180 and "river" or x > 38000 and "sea" or "land" end
function T.getObjectsAtMapPoint(x, z) if (x - 32000) ^ 2 + (z - 1500) ^ 2 < 1500 ^ 2 and math.floor(x / 25) % 3 == 0 and math.floor(z / 18) % 3 == 0 then return {{rotation = 0.2}} end return {} end
package.loaded.terrain = T
local LOIN = (tonumber(arg[6]) or 0) * 1000
function get_base_data() return {getSelfCoordinates = function() return -LOIN, 10000, 0 end, getHeading = function() return 0 end} end
local faire = dofile("mod/Cockpit/Scripts/Systems/radar_sol.lua")
local mode = ({RBM = 1, GMT = 2, HRM = 3})[arg[1]]
dofile("mod/Cockpit/Scripts/Ecrans/reglages_operateur.lua")
for k, v in pairs({OPS2_SOL = 1, SOL_MARCHE = 1, SOL_PATCH = mode and 0 or 1, ORD_SOL_MODE = mode or 1, ORD_SOL_P = tonumber(arg[2]) or 3, ORD_SOL_AXE = tonumber(arg[3]) or 1, ORD_SOL_W = 1, ORD_SOL_ORI = tonumber(arg[5]) or 2, SOL_ZONE = 1, SOL_COTE = 1, SOL_X = 32000, SOL_Z = 0, SOL_L = (tonumber(arg[1]) or 10) * 1852, SOL_AX = -LOIN, SOL_AZ = 0, SOL_CAP = 90, SOL_ALT = 10000, SOL_N = 1, SOL_E1 = 240240, SOL_E2 = 300200}) do get_param_handle(k).v = v end
local pire, debut = 0, os.clock() for _ = 1, (tonumber(arg[4]) or 20) / RADAR_IMAGE.pas do local a = os.clock() faire(RADAR_IMAGE.pas, true) pire = math.max(pire, os.clock() - a) end
io.stderr:write(string.format("%.2f ms par pas, pire %.1f ms, reste %s s, antenne %s\n", (os.clock() - debut) / (tonumber(arg[4]) or 20) * RADAR_IMAGE.pas * 1000, pire * 1000, P.EOP_SOLT.v, P.EOP_SOLK.v))
local N, L, rang, o = mode and RADAR_IMAGE.lignes or RADAR_IMAGE.points, mode and RADAR_IMAGE.colonnes or RADAR_IMAGE.points, {}, {}
for k, c in ipairs(RADAR_IMAGE.lettres) do rang[c] = k - 1 end
for j = N, 1, -1 do local t = P[(mode and "EOP_SOL" or "EOP_SOI")..j].v for k = 1, L / 2 do local r = rang[t:byte(k)] o[#o + 1] = math.floor(r / 8) * 36 o[#o + 1] = r % 8 * 36 end end
io.write("P2\n", L, " ", N, "\n255\n", table.concat(o, " "), "\n")
