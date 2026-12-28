-- Tête du joueur, pour le mod GlobalEye (GlobalEye_FR) : dit au poste où regarde le pilote et de combien il s'est penché (souris, TrackIR, Tobii, casque de réalité virtuelle).
-- Ajouté à la suite de GlobalEyePasserelle.lua par outils/installer_passerelle.mjs. Le corps du pilote, dans le poste, suit (Systems/corps.lua).
-- Vers le poste (127.0.0.1:10321), 40 fois par seconde au plus : GET1|lacet|tangage|côté|avant|haut, en degrés (gauche et haut positifs) et en mètres depuis l'origine de l'avion (gauche positive).
-- Rien n'est reçu. N'agit que dans un GlobalEye, en vue du poste : vu de dehors, la caméra est loin et rien n'est envoyé.
local AVION, ADRESSE, PORT, PAS = "GlobalEye_FR", "127.0.0.1", 10321, 0.025
-- En vol, le jeu donne la caméra et l'avion à une image près : jusqu'à 2 m d'écart le long de la vitesse. On enlève cet écart en gardant l'œil à sa distance normale (YEUX) :
-- côté et hauteur restent justes, le penché vers l'avant n'est suivi qu'au sol (sous LENT, en m/s).
-- La place occupée vient de GlobalEyePasserelle.lua (GLOBALEYE_PLACE) ; seuls les deux pilotes et les postes arrière 1, 2 et 5 ont un corps.
-- Au poste arrière, face au côté : en vol, se pencher vers l'écran est suivi, se pencher de côté ne l'est pas.
local YEUX, LENT, DECALAGE = {[0] = 11.10, 11.10, 4.22, 3.17, [6] = 0.02}, 5, 0.08
local ok, socket = pcall(require, "socket")
local prise, prochain, verif, dedans, etat = nil, 0, 0, false, nil
local function dire(t) if etat ~= t then etat = t log.write("GLOBALEYE", log.INFO, "tête : "..t) end end
local function envoyer(t)
	local d, c = Export.LoGetSelfData(), Export.LoGetCameraPosition()
	if t >= verif then verif = t + 1 dedans = d and d.Name == AVION end
	if not dedans or not d or not c or not c.p or not d.Position then return end
	local ch, sh, cp, sp, cb, sb = math.cos(d.Heading), math.sin(d.Heading), math.cos(d.Pitch), math.sin(d.Pitch), math.cos(d.Bank), math.sin(d.Bank)
	-- axes de l'avion dans le monde (x nord, y haut, z est)
	local ax, ay, az = cp * ch, sp, cp * sh
	local hx, hy, hz = -sp * ch * cb - sh * sb, cp * cb, -sp * sh * cb + ch * sb
	local dx, dy, dz = -sh * cb + sp * ch * sb, -cp * sb, ch * cb + sp * sh * sb
	local px, py, pz = c.p.x - d.Position.x, c.p.y - d.Position.y, c.p.z - d.Position.z
	local avant, haut, droite = px * ax + py * ay + pz * az, px * hx + py * hy + pz * hz, px * dx + py * dy + pz * dz
	local OEIL = YEUX[GLOBALEYE_PLACE or 0]
	if not OEIL then return end
	local v = Export.LoGetVectorVelocity and Export.LoGetVectorVelocity()
	local le_long = v and v.x * ax + v.y * ay + v.z * az or 0
	if le_long > LENT then
		local k = (avant - OEIL) / le_long
		if math.abs(k) > DECALAGE then return end -- trop loin pour une image d'écart : vue de dehors
		avant, haut, droite = OEIL, haut - k * (v.x * hx + v.y * hy + v.z * hz), droite - k * (v.x * dx + v.y * dy + v.z * dz)
	end
	if math.abs(avant - OEIL) > 2 or math.abs(droite) > 1.6 or math.abs(haut) > 2.5 then return end -- vue de dehors
	local va, vh, vd = c.x.x * ax + c.x.y * ay + c.x.z * az, c.x.x * hx + c.x.y * hy + c.x.z * hz, c.x.x * dx + c.x.y * dy + c.x.z * dz
	prise:sendto(string.format("GET1|%.1f|%.1f|%.3f|%.3f|%.3f", math.deg(math.atan2(-vd, va)), math.deg(math.asin(math.max(-1, math.min(1, vh)))), -droite, avant, haut), ADRESSE, PORT)
	dire("suivie")
end
local rappels = {}
function rappels.onSimulationFrame()
	if not prise then return end
	local t = DCS.getRealTime()
	if t < prochain then return end
	prochain = t + PAS
	local bon, e = pcall(envoyer, t)
	if not bon then dire("erreur, arrêt : "..tostring(e)) prise:close() prise = nil end
end
function rappels.onSimulationStart() prochain, verif, dedans, etat = 0, 0, false, nil if not prise and ok then prise = socket.udp() if prise then prise:settimeout(0) end end end
function rappels.onSimulationStop() if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
