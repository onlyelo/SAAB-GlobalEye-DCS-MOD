-- Image radar du sol hors du jeu, sur un relief inventé : "/g/DCS World/bin/luae.exe" outils/radar_sol/apercu.lua [milles] > image.pgm
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P = {}
function get_param_handle(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
local T = {GetTerrainConfig = function() return {{roadnet = "a"}} end, getRunwayList = function() return {{edge1x = 31000, edge1y = -1800, edge2x = 33000, edge2y = -500}} end}
local function mont(x, z, a, b, h, r) return h * math.exp(-((x - a) ^ 2 + (z - b) ^ 2) / r ^ 2) end
function T.GetHeight(x, z) return math.max(0, 200 + mont(x, z, 28000, 3000, 1500, 1800) + mont(x, z, 36000, -3500, 1800, 2500) + 60 * math.sin(x / 700) * math.cos(z / 900) + 25 * math.sin(x / 210 + z / 160)) end
function T.GetSurfaceType(x, z) return math.abs(z + 4500 - 900 * math.sin(x / 2500)) < 180 and "river" or x > 38000 and "sea" or "land" end
function T.getObjectsAtMapPoint(x, z) if (x - 32000) ^ 2 + (z - 1500) ^ 2 < 1500 ^ 2 and math.floor(x / 25) % 3 == 0 and math.floor(z / 18) % 3 == 0 then return {{rotation = 0.2}} end return {} end
package.loaded.terrain = T
local faire = dofile("mod/Cockpit/Scripts/Systems/radar_sol.lua")
for k, v in pairs({SOL_X = 32000, SOL_Z = 0, SOL_L = (tonumber(arg[1]) or 10) * 1852, SOL_AX = 0, SOL_AZ = 0, SOL_ALT = 7000, SOL_N = 1, SOL_E1 = 80080, SOL_E2 = 81080}) do get_param_handle(k).v = v end
for _ = 1, 400 do faire(0.05) end
local N, rang, o = RADAR_IMAGE.points, {}, {}
for k, c in ipairs(RADAR_IMAGE.lettres) do rang[c] = k - 1 end
for j = N, 1, -1 do local t = P["EOP_SOL"..j].v for k = 1, N / 2 do local r = rang[t:byte(k)] o[#o + 1] = math.floor(r / 8) * 36 o[#o + 1] = r % 8 * 36 end end
io.write("P2\n", N, " ", N, "\n255\n", table.concat(o, " "), "\n")
for j = 79, 82 do io.stderr:write(j, " ", P["EOP_SOL"..j].v:sub(38, 43), "\n") end
