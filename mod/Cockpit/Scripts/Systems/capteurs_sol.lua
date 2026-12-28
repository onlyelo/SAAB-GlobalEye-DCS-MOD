-- Véhicules à l'arrêt : le radar ventral ne donne pas leur place, seulement une zone à fouiller, qui rétrécit tant qu'il les revoit.
-- Place exacte : la caméra (F dessus), Systems/mission.lua. Réglages : ZONES_SOL dans reglages_capteurs.lua. Repère : grille du jeu, mètres, secondes.
local NM = 1852
local Z = {cases = {}, groupes = {}}	-- groupes : cle -> {temps, vu, x, z, nombre, repos}
local function dedans(q, g) return math.abs(g.x - q.x) <= q.taille / 2 and math.abs(g.z - q.z) <= q.taille / 2 end
local function rang(temps) local r = 0 for k, s in ipairs(ZONES_SOL.temps) do if temps >= s then r = k end end return r end
local function borner(v, a, b) return math.max(a, math.min(b, v)) end
-- cadre du rang r autour du groupe : décalé au hasard, il contient toujours le groupe et reste dans le cadre d'avant
local function cadrer(q, g, r)
	local taille, avant = ZONES_SOL.tailles[r] * NM, q.taille
	for _, a in ipairs({"x", "z"}) do
		local v = g[a] + (math.random() * 2 - 1) * ZONES_SOL.decalage * taille
		if avant then local m = (avant - taille) / 2 v = borner(v, q[a] - m, q[a] + m) end
		q[a] = borner(v, g[a] - taille / 2, g[a] + taille / 2)
	end
	q.taille, q.rang = taille, r
end
-- un groupe arrêté revu à ce passage ; l : distance ; connu : on l'a vu rouler jusque-là, la zone part plus petite
function Z.entendre(d, l, duree, t, connu)
	local g = Z.groupes[d.cle]
	if not g then g = {temps = connu and ZONES_SOL.temps[2] or 0} Z.groupes[d.cle] = g end
	g.temps = math.min(ZONES_SOL.temps[#ZONES_SOL.temps], g.temps + duree * borner(ZONES_SOL.proche / math.max(l, 1), 0.4, 1.5))
	g.x, g.z, g.vu, g.nombre = d.x, d.z, t, d.nombre or 1
end
function Z.oublier(cle) Z.groupes[cle] = nil for k = 1, ZONES_SOL.max do local q = Z.cases[k] if q and q.cle == cle then Z.cases[k] = nil end end end
function Z.maj(t, moi)
	for cle, g in pairs(Z.groupes) do if t - g.vu > ZONES_SOL.oubli then Z.oublier(cle) end end
	local attend = {} -- groupes assez revus que nulle zone ne couvre, le plus proche de nous d'abord
	for cle, g in pairs(Z.groupes) do
		if rang(g.temps) > 0 and t >= (g.repos or 0) then
			local couvert for k = 1, ZONES_SOL.max do local q = Z.cases[k] couvert = couvert or q and (q.cle == cle or dedans(q, g)) end
			if not couvert then attend[#attend + 1] = {cle = cle, g = g, l = (g.x - moi.x) ^ 2 + (g.z - moi.z) ^ 2} end
		end
	end
	table.sort(attend, function(a, b) if a.l ~= b.l then return a.l < b.l end return a.cle < b.cle end)
	for k = 1, ZONES_SOL.max do
		local q = Z.cases[k]
		if q then
			local g = Z.groupes[q.cle]
			while q.rang < rang(g.temps) do cadrer(q, g, q.rang + 1) q.fin = q.rang == #ZONES_SOL.tailles and t or nil end
			-- finie et personne n'est allé voir : elle laisse sa place si un autre groupe attend
			if q.fin and t - q.fin > ZONES_SOL.tenue and #attend > 0 then g.repos, Z.cases[k] = t + ZONES_SOL.repos, nil end
		end
	end
	for _, a in ipairs(attend) do
		local libre, couvert
		for k = 1, ZONES_SOL.max do local q = Z.cases[k] if not q then libre = libre or k elseif dedans(q, a.g) then couvert = true end end
		if libre and not couvert then
			local q = {cle = a.cle}
			cadrer(q, a.g, 1) Z.cases[libre] = q
		end
	end
end
function Z.vider() for k = 1, ZONES_SOL.max do Z.cases[k] = nil end Z.groupes = {} end
return Z
