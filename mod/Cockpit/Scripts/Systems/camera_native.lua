-- Pont vers bin/GlobalEyeCamera.dll (sources dans camera/) : vraie image TV ou infrarouge du jeu dans une toile du poste. Chargé par dofile, rend une table.
-- Voir docs/CAMERA_NATIVE.md. Rien ne sort en erreur : au moindre doute l'état dit pourquoi, et l'image reste au miroir.
-- La visée arrive par rapport à l'avion. Elle est tout de suite passée dans les axes du monde : la DLL peut alors lisser à chaque image sans que l'avion la secoue.
local M = {}
local VOIES = {TV = 0, IR_CHAUD_BLANC = 1, IR_CHAUD_NOIR = 2}
local rad, sin, cos = math.rad, math.sin, math.cos
local D, R, capteurs, raison, dossier, essai = nil, nil, nil, "pas démarrée", nil, 0

local function existe(f) local h = io and io.open and io.open(f, "rb") if h then h:close() return true end return false end
local function charger()
	if D then return true end
	dofile(LockOn_Options.script_path.."reglages_camera_native.lua")
	R = CAMERA_NATIVE
	dossier = tostring(LockOn_Options.script_path):gsub("[/\\]+$", ""):gsub("[/\\]Cockpit[/\\]Scripts$", "")
	if existe(dossier.."/camera_native.off") then raison = "fichier camera_native.off" return false, "coupee" end
	if (tonumber(R.palier) or 0) <= 0 then raison = "palier 0" return false, "coupee" end
	capteurs = get_base_data()
	local f, e = package.loadlib((dossier.."/bin/GlobalEyeCamera.dll"):gsub("/", "\\"), "luaopen_GlobalEyeCamera")
	if not f then raison = "DLL non chargée : "..tostring(e):sub(1, 80) return false, "absente" end
	local d = f()
	if type(d) ~= "table" then raison = "DLL refusée" return false, "absente" end
	D = d
	return true
end
local sans = "absente" -- état tant que la DLL n'est pas là

function M.demarrer(numero_mfd)
	local bon, oui, e = pcall(charger)
	if not bon then raison, sans = tostring(oui), "indisponible" return false end
	if not oui then sans = e return false end
	local _, lfs_ = pcall(require, "lfs")
	local racine = type(lfs_) == "table" and lfs_.writedir and lfs_.writedir() or lfs and lfs.writedir and lfs.writedir()
	local fait, marche = pcall(D.demarrer, {mfd = numero_mfd, palier = R.palier, version = R.version, ecran_tv = R.ecran_tv, ecran_ir_noir = R.ecran_ir_noir,
		format = R.format, proche = R.proche, loin = R.loin, essai_s = R.essai_s, retirer = R.retirer, journal = racine and racine.."Logs\\GlobalEyeCamera.log" or ""})
	return fait and marche == true
end
function M.arreter() if D then pcall(D.arreter) end end

-- axes de l'avion (avant, droite, haut) vers le monde (x nord, y haut, z est) ; getHeading tourne à l'envers
local function monde(a, d, h, c, q, r)
	d, h = d * cos(r) + h * sin(r), h * cos(r) - d * sin(r)
	a, h = a * cos(q) - h * sin(q), h * cos(q) + a * sin(q)
	return a * cos(c) - d * sin(c), h, a * sin(c) + d * cos(c)
end
function M.viser(azimut, site, roulis) -- roulis : degrés, positif vers la droite ; absent : horizon tenu droit
	if not D then return end
	local A, s = rad(azimut), rad(site)
	local c, q, r = -capteurs.getHeading(), capteurs.getPitch(), capteurs.getRoll()
	local x, y, z = capteurs.getSelfCoordinates()
	local dx, dy, dz = monde(cos(s) * cos(A), -cos(s) * sin(A), sin(s), c, q, r)
	local hx, hy, hz = 0, 1, 0
	if roulis or math.abs(dy) > 0.999 then
		local p = rad(roulis or 0) -- haut de l'image penché vers sa droite
		hx, hy, hz = monde(-sin(s) * cos(A) * cos(p) + sin(A) * sin(p), sin(s) * sin(A) * cos(p) + cos(A) * sin(p), cos(s) * cos(p), c, q, r)
	end
	local b, o = R.boule, R.oeil
	local bx, by, bz = monde(b[1], b[3], b[2], c, q, r)
	local ox, oy, oz = monde(o[1], o[3], o[2], c, q, r)
	D.viser(get_absolute_model_time(), x, y, z, dx, dy, dz, hx, hy, hz, bx, by, bz, ox, oy, oz)
end
function M.champ(degres) if D then D.champ(degres) end end
function M.voie(nom) return D ~= nil and VOIES[nom] ~= nil and D.voie(VOIES[nom]) == true end
function M.etat()
	if not D then return sans, raison end
	return D.etat()
end
function M.pas()
	if not D then return end
	local n = D.pas()
	if n ~= essai then
		essai = n
		if n > 0 and print_message_to_user then pcall(print_message_to_user, "CAMERA : essai du genre d'ecran "..n, 7) end
	end
end
return M
