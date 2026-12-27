-- Coordonnées du FMS : lecture et écriture en degrés-minutes (N 42 10.50) et en MGRS (38T KM 62345 67890). WGS84.
-- Conversion UTM : séries de Krüger, précises au millimètre dans une zone. Contrôle : luae outils/essai_fms.lua
-- Les lectures rendent soit la valeur, soit nil et un message court qui dit quoi corriger.
local C = {}
local sin, cos, tan, sqrt, rad, deg, floor = math.sin, math.cos, math.tan, math.sqrt, math.rad, math.deg, math.floor
local function sinh(x) return (math.exp(x) - math.exp(-x)) / 2 end
local function cosh(x) return (math.exp(x) + math.exp(-x)) / 2 end
local function atanh(x) return 0.5 * math.log((1 + x) / (1 - x)) end
local A, F, K0 = 6378137, 1 / 298.257223563, 0.9996
local E, N = sqrt(F * (2 - F)), F / (2 - F)
local R = A / (1 + N) * (1 + N ^ 2 / 4 + N ^ 4 / 64) * K0
local ALLER = {N / 2 - 2 / 3 * N ^ 2 + 5 / 16 * N ^ 3 + 41 / 180 * N ^ 4, 13 / 48 * N ^ 2 - 3 / 5 * N ^ 3 + 557 / 1440 * N ^ 4, 61 / 240 * N ^ 3 - 103 / 140 * N ^ 4, 49561 / 161280 * N ^ 4}
local RETOUR = {N / 2 - 2 / 3 * N ^ 2 + 37 / 96 * N ^ 3 - 1 / 360 * N ^ 4, 1 / 48 * N ^ 2 + 1 / 15 * N ^ 3 - 437 / 1440 * N ^ 4, 17 / 480 * N ^ 3 - 37 / 840 * N ^ 4, 4397 / 161280 * N ^ 4}
local BANDES, RANGS = "CDEFGHJKLMNPQRSTUVWX", "ABCDEFGHJKLMNPQRSTUV"
local COLONNES = {[1] = "ABCDEFGH", [2] = "JKLMNPQR", [0] = "STUVWXYZ"} -- selon la zone, modulo 3

function C.zone(lat, lon)
	if lat >= 56 and lat < 64 and lon >= 3 and lon < 12 then return 32 end -- sud de la Norvège
	if lat >= 72 and lon >= 0 and lon < 42 then return lon < 9 and 31 or lon < 21 and 33 or lon < 33 and 35 or 37 end -- Svalbard
	return floor((lon + 180) / 6) % 60 + 1
end
function C.vers_utm(lat, lon, zone)
	zone = zone or C.zone(lat, lon)
	local l, s = rad((lon - (zone * 6 - 183) + 180) % 360 - 180), sin(rad(lat))
	local t = sinh(atanh(s) - E * atanh(E * s))
	local xi, eta = math.atan2(t, cos(l)), atanh(sin(l) / sqrt(1 + t * t))
	local x, y = eta, xi
	for j, a in ipairs(ALLER) do x = x + a * cos(2 * j * xi) * sinh(2 * j * eta) y = y + a * sin(2 * j * xi) * cosh(2 * j * eta) end
	return zone, 500000 + R * x, R * y -- nord compté depuis l'équateur, négatif au sud
end
function C.depuis_utm(zone, est, nord)
	local xi, eta = nord / R, (est - 500000) / R
	local x, y = eta, xi
	for j, b in ipairs(RETOUR) do x = x - b * cos(2 * j * xi) * sinh(2 * j * eta) y = y - b * sin(2 * j * xi) * cosh(2 * j * eta) end
	local t0 = sin(y) / sqrt(sinh(x) ^ 2 + cos(y) ^ 2)
	local t = t0
	for _ = 1, 5 do -- latitude vraie à partir de la latitude conforme (Newton)
		local s = sinh(E * atanh(E * t / sqrt(1 + t * t)))
		local u = t * sqrt(1 + s * s) - s * sqrt(1 + t * t)
		t = t + (t0 - u) / sqrt(1 + u * u) * (1 + (1 - E * E) * t * t) / ((1 - E * E) * sqrt(1 + t * t))
	end
	return deg(math.atan(t)), (deg(math.atan2(sinh(x), cos(y))) + zone * 6 - 183 + 180) % 360 - 180
end

-- MGRS écrit : "38T KM 62345 67890", au mètre. Rend aussi les deux moitiés, pour les affichages sur deux lignes.
function C.ecrire_mgrs(lat, lon)
	if lat < -80 or lat > 84 then return "NO MGRS HERE", "NO MGRS", "POLAR AREA" end
	local z, e, n = C.vers_utm(lat, lon)
	e, n = floor(e + 0.5), floor(n + 0.5)
	local k = math.min(19, floor((lat + 80) / 8))
	local col, rang = floor(e / 100000), (floor(n / 100000) + (z % 2 == 0 and 5 or 0)) % 20
	local tete = string.format("%d%s %s%s", z, BANDES:sub(k + 1, k + 1), COLONNES[z % 3]:sub(col, col), RANGS:sub(rang + 1, rang + 1))
	local suite = string.format("%05d %05d", e % 100000, n % 100000)
	return tete.." "..suite, tete, suite
end
-- 2 à 10 chiffres, avec ou sans espaces. Les chiffres absents valent zéro : c'est le coin sud-ouest du carré.
function C.lire_mgrs(s)
	local g1, g2 = s:match("(%d+) +(%d+) *$")
	local t = s:gsub("[ /%-]", "")
	local z, reste = t:match("^(%d+)(.*)$")
	if not z then return nil, "ZONE NUMBER FIRST: 38T" end
	if #z > 2 or tonumber(z) < 1 or tonumber(z) > 60 then return nil, "ZONE IS 1 TO 60, E.G. 38T" end
	z = tonumber(z)
	local b, carre, ch = reste:match("^(%a)(%a?%a?)(.*)$")
	if not b then return nil, "ADD ZONE LETTER: 38T" end
	local k = BANDES:find(b, 1, true)
	if not k then return nil, "ZONE LETTER "..b.." NOT VALID (C TO X)" end
	if b == "X" and (z == 32 or z == 34 or z == 36) then return nil, "ZONE "..z.."X DOES NOT EXIST" end
	if #carre < 2 then return nil, "ADD 2 SQUARE LETTERS: 38T KM" end
	local col, rang = COLONNES[z % 3]:find(carre:sub(1, 1), 1, true), RANGS:find(carre:sub(2, 2), 1, true)
	if not col or not rang then return nil, "SQUARE "..carre.." NOT IN ZONE "..z..b end
	if ch:find("%D") then return nil, "ONLY DIGITS AFTER "..carre end
	if ch == "" then return nil, "ADD DIGITS: "..carre.." 62345 67890" end
	if #ch > 10 then return nil, "10 DIGITS MAXIMUM" end
	if #ch % 2 == 1 or g1 and #g1 + #g2 == #ch and #g1 ~= #g2 then return nil, "SAME NUMBER OF DIGITS E AND N" end
	local m, p = #ch / 2, 10 ^ (5 - #ch / 2)
	local est = col * 100000 + tonumber(ch:sub(1, m)) * p
	local nord = ((rang - 1 - (z % 2 == 0 and 5 or 0)) % 20) * 100000 + tonumber(ch:sub(m + 1)) * p
	local bas = (k - 1) * 8 - 80
	local haut = b == "X" and 84 or bas + 8
	-- la lettre du rang revient tous les 2000 km : on garde celle qui tombe dans la bande
	for i = -5, 4 do
		local lat, lon = C.depuis_utm(z, est, nord + i * 2000000)
		if nord + i * 2000000 > -9.4e6 and nord + i * 2000000 < 9.4e6 and lat > bas - 1 and lat < haut + 1 then
			-- un carré peut mordre sur la bande ou la zone voisine, pas en être loin
			local ecart = math.abs((lon - (z * 6 - 183) + 180) % 360 - 180)
			if ecart > ((b == "V" or b == "X") and 9.5 or 3 + 1.1 / math.max(0.1, cos(rad(lat)))) then break end
			return {lat = lat, lon = lon}
		end
	end
	return nil, "SQUARE "..carre.." NOT IN ZONE "..z..b
end

-- Degrés et minutes. pos, neg : lettres ; n : chiffres des degrés ; maxi : 90 ou 180.
local function ecrire(v, pos, neg, n)
	local s = v < 0 and neg or pos
	local c = floor(math.abs(v) * 6000 + 0.5) -- centièmes de minute
	return string.format("%s%0"..n.."d %05.2f", s, floor(c / 6000), c % 6000 / 100)
end
function C.ecrire_lat(v) return ecrire(v, "N", "S", 2) end
function C.ecrire_lon(v) return ecrire(v, "E", "W", 3) end
local function lire(s, pos, neg, maxi, exemple)
	s = s:gsub("^ +", ""):gsub(" +$", "")
	local h, r = s:match("^(%a)[ /%-]*(.*)$")
	if h ~= pos and h ~= neg then return nil, "START WITH "..pos.." OR "..neg..": "..exemple end
	if r:find("%a") then return nil, "ONLY ONE LETTER: "..exemple end
	local d, m = r:match("^(%d+)[ /%-]+(%d+%.?%d*)$")
	if not d then d, m = r:match("^(%d+)(%d%d%.?%d*)$") -- tout collé : les deux derniers chiffres avant le point sont les minutes
		if d and not r:find("%.") and #r > (maxi == 90 and 4 or 5) then return nil, "ADD THE DECIMAL POINT: "..exemple end
	end
	if not d then
		if r:find("^%d+[ /%-]+%d+[ /%-]+%d") then return nil, "NO SECONDS, USE DECIMALS: "..exemple end
		return nil, r:find("^%d*$") and "ADD MINUTES: "..exemple or "FORMAT IS "..exemple
	end
	d, m = tonumber(d), tonumber(m)
	if m >= 60 then return nil, "MINUTES MUST BE BELOW 60" end
	if d + m / 60 > maxi then return nil, "DEGREES: "..maxi.." MAXIMUM" end
	return (d + m / 60) * (h == neg and -1 or 1)
end
function C.lire_lat(s) return lire(s, "N", "S", 90, "N 42 10.50") end
function C.lire_lon(s) return lire(s, "E", "W", 180, "E 042 24.30") end

-- Saisie rapide en une ligne. Rend nil sans message si ce n'est pas une position.
function C.lire_tout(s)
	if s:find("^ *%d%d? *%a *%a%a *%d") then return C.lire_mgrs(s) end
	local a, b = s:match("^([NS] ?%d[^EW]*)([EW] ?%d.*)$")
	if not a then return nil end
	local lat, m = C.lire_lat(a)
	if not lat then return nil, m end
	local lon, m2 = C.lire_lon(b)
	if not lon then return nil, m2 end
	return {lat = lat, lon = lon}
end
return C
