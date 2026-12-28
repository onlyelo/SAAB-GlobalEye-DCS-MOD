-- Relief de la vision synthétique chez le copilote en multijoueur : le modèle de vol n'y tourne pas, on projette ici les crêtes trouvées sur place.
-- Mêmes formules et mêmes sorties que efm/src/relief.h (E_RL, E_RS, E_RB pour les écrans de vol ; H_RL, H_RS, H_RELIEF pour la VTH). Ces valeurs ne passent pas par le réseau.
local RAD, PXR, VTH, PFD = math.pi / 180, math.deg(15), 14, 23
local sin, cos, floor, min, sqrt, atan2 = math.sin, math.cos, math.floor, math.min, math.sqrt, math.atan2
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local function crete(c, s)
	local q = "RL"..c.."_"..s
	if P[q.."V"]:get() < 0.5 then return end
	return P[q.."X"]:get(), P[q.."Y"]:get(), P[q.."Z"]:get()
end
return function(x, alt, z, cap) -- cap vrai de la grille, en degrés
	local tang, roul = P.E_TANG:get(), P.S_ROULIS:get()
	local cg, sg, ct, st, cc, sc = cos(roul), sin(roul), cos(tang), sin(tang), cos(cap * RAD), sin(cap * RAD)
	local nez = floor(cap / 2 + 0.5)
	local vth = P.S_CAMERA:get() > 0.5 or P.S_CAMERA_D:get() > 0.5
	P.H_RELIEF:set(vth and 1 or 0)
	if vth then for c = 1, 3 do
		local avant = false
		for j = 0, 2 * VTH do
			local vu, kx, ky, kz = false, crete(c, (nez + j - VTH) % 180)
			if kx then
				local dx, dy, dz = kx - x, ky - alt, kz - z
				local loin, dr = dx * cc + dz * sc, dz * cc - dx * sc
				local av, ht = loin * ct + dy * st, dy * ct - loin * st
				if av > 300 then
					vu = true
					local a, b = dr / av * 1000, ht / av * 1000
					P["H_RL"..c.."_"..j.."X"]:set(a * cg - b * sg) P["H_RL"..c.."_"..j.."Y"]:set(a * sg + b * cg)
				end
			end
			if j > 0 then P["H_RS"..c.."_"..(j - 1)]:set(vu and avant and 1 or 0) end
			avant = vu
		end
	end end
	local function poser(px, py, az, el) local dv = el - tang P[px]:set((az * cg - dv * sg) * PXR) P[py]:set((az * sg + dv * cg) * PXR) end
	local avant, el0, az0 = false, 0, 0
	for j = 0, 2 * PFD do
		local el, az = -9, 0
		for c = 1, 3 do
			local kx, ky, kz = crete(c, (nez + j - PFD) % 180)
			if kx then
				local dx, dz = kx - x, kz - z
				local h = atan2(ky - alt, sqrt(dx * dx + dz * dz))
				if h > el then el, az = h, ((atan2(dz, dx) / RAD - cap + 180) % 360 - 180) * RAD end
			end
		end
		local vu = el > -8
		if vu then poser("E_RL"..j.."X", "E_RL"..j.."Y", az, el - 0.6 * RAD) end
		if j > 0 then
			local b, bas, m = "E_RB"..(j - 1), min(el, el0) - 0.1 * RAD, (az + az0) / 2
			local plein = vu and avant and bas > 0
			P["E_RS"..(j - 1)]:set(vu and avant and 1 or 0) P[b]:set(plein and 1 or 0)
			if plein then poser(b.."X1", b.."Y1", m, bas) poser(b.."X2", b.."Y2", m, -0.3 * RAD) end
		end
		avant, el0, az0 = vu, el, az
	end
end
