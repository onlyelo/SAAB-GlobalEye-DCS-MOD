-- Système OPERATEURS : les 5 postes de la cabine (touches exclusives, pages d'écran, chrono, lampes, essai voyants).
-- Paramètres fournis aux écrans et au modèle, pour chaque poste i :
--   PAGE_OPi (1 à 5, 0 = éteint), CHRONO_OPi (secondes), APPEL_OPi, LUM_OPi_<molette> (0 à 1).
SYSTEME = "OPERATEURS"
local moi = GetSelf()
local chrono, marche, appel, essai = {0, 0, 0, 0, 0}, {}, {}, {}
local page, liste, groupes = {1, 2, 3, 4, 5}, {}, {}
local MOLETTES = {"AUD_ECLAIR", "LUM_ECRAN", "RAD_LUM", "INT_LUM", "HAUT_LUM"}
local function h(nom) return get_param_handle(nom) end
local function lire_param(nom) return tonumber(h(nom):get()) or 0 end

function sur_commande(nom, v)
	local i, suf = tonumber(nom:sub(3, 3)), nom:sub(5)
	local c = liste[nom]
	if c.groupe then
		-- Une seule touche enfoncée par groupe, et toujours une.
		local autre = false
		for _, o in ipairs(groupes[c.groupe]) do
			if o.nom ~= nom and lire(o.nom) > 0.5 then
				if v > 0.5 then moi:performClickableAction(o.id, 0, true) else autre = true end
			end
		end
		if v > 0.5 then
			if c.page then page[i] = c.page end
		elseif not autre then moi:performClickableAction(c.id, 1, true) end
	elseif suf == "APPEL" and v > 0.5 then
		appel[i] = not appel[i]
		voyant(nom, appel[i])
		h("APPEL_OP"..i):set(appel[i] and 1 or 0)
	elseif suf == "CHRONO" and v > 0.5 then marche[i] = not marche[i]
	elseif suf == "CHRONO_RAZ" and v > 0.5 then chrono[i] = 0
	elseif suf == "AUD_ESSAI" then essai[i] = v > 0.5 end
end

function sur_temps(dt)
	local heure = (get_absolute_model_time() / 3600) % 24
	local jour = heure > 6.5 and heure < 20
	h("LUM_CABINE"):set(math.max(lire_param("ALIM_BARRE_1"), lire_param("ALIM_BARRE_2")) > 0.5 and (jour and 1 or 0.12) or 0) -- plafonnier de la salle de mission, baissé la nuit
	for i = 1, 5 do
		local p = "OP"..i.."_"
		if marche[i] then chrono[i] = chrono[i] + dt end
		h("CHRONO_OP"..i):set(math.floor(chrono[i]))
		h("RETRO_OP"..i):set(lire(p.."AUD_ECLAIR") * (math.max(lire_param("ALIM_BARRE_1"), lire_param("ALIM_BARRE_2")) > 0.5 and 1 or 0)) -- inscriptions de la console
		local alim = lire(p.."ALIM") > 0.5
		h("PAGE_OP"..i):set(alim and page[i] or 0)
		h("ALIM_OP"..i):set(alim and math.max(lire_param("ALIM_BARRE_1"), lire_param("ALIM_BARRE_2")) > 0.5 and 1 or 0)
		for _, m in ipairs(MOLETTES) do
			local n = lire(p..m)
			if m == "HAUT_LUM" then n = lire(p.."AUD_LAMPE") > 0.5 and n or 0 end
			if m == "LUM_ECRAN" and not alim then n = 0 end
			h("LUM_"..p..m):set(n)
		end
	end
	for nom, c in pairs(liste) do
		if c.lampe and essai[tonumber(nom:sub(3, 3))] then h("LAMPE_"..nom):set(1) end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
for id, c in pairs(COMMANDES) do
	if c.systeme == SYSTEME and c.typ then
		c.id = id
		if not liste[c.nom] then liste[c.nom] = c end
		if c.groupe then groupes[c.groupe] = groupes[c.groupe] or {}; table.insert(groupes[c.groupe], c) end
	end
end
