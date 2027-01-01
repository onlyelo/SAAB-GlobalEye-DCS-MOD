-- Pour SRS (DCS-SimpleRadioStandalone) : dit à SRS nos deux radios, l'interphone et notre transpondeur. SRS charge ce fichier tout seul
-- (Saved Games\DCS\Mods\aircraft\GlobalEye_FR\SRS\autoload.lua) ; sans SRS il ne sert à rien et ne gêne pas.
-- Il ne fait que lire les valeurs publiées par le poste (Systems/radio.lua) : il marche donc à toutes les places, même invitées.
-- Transpondeur : status 0 veille, 1 en marche, 2 IDENT ; modes 1 à 3 : code affiché, -1 coupé ; mode 4 : vrai s'il répond. SRS n'a pas de case pour le mode C.
local AVION = "GlobalEye_FR"
-- SRS 2.5.0.1 et après : le fichier tourne hors du poste, get_param_handle n'y existe plus, SRS prête SR.getParam. Avant : get_param_handle.
local outil
local function lire(nom, defaut)
	local ok, v = pcall(function() if outil and outil.getParam then return outil.getParam(nom) end return get_param_handle(nom):get() end)
	return ok and tonumber(v) or defaut
end
local function volume(v) return math.max(0, math.min(1, v)) end
local RADIOS = {{nom = "COM 1", garde = 121.5e6}, {nom = "COM 2", garde = 243e6}}

-- Interphone : dans SRS, il relie ceux qui ont le même numéro d'avion ; IntercomUnitId en donne un autre. Un numéro par cabine permet donc de parler à elle seule (SRS 2.5 ou plus récent).
local RESEAUX = {500000000, 600000000} -- 1 poste de pilotage, 2 cabine arrière ; ajoutés au numéro de l'avion
local ETEINTE = 3 -- modulation « pas de radio »

local function poste(d)
	local pret = lire("MB_SRS_PRET", 0) > 0.5 -- faux pendant le chargement : volumes pleins et choix de la radio laissé à SRS
	d.capabilities = {dcsPtt = pret, dcsIFF = true, dcsRadioSwitch = pret, intercomHotMic = false, desc = ""}
	d.control = pret and 1 or 0
	local r = d.radios[1]
	r.name, r.freq, r.modulation, r.freqMode, r.volMode, r.rtMode = "Intercom", 100, 2, 0, 0, 0
	r.volume = pret and volume(lire("MB_SRS_V0", 1)) or 1
	local avion, reseau, cabine = tonumber(d.unitId) or 0, lire("MB_SRS_RESEAU", 0), lire("MB_SRS_CABINE", 1)
	local function numero(k) return avion > 0 and RESEAUX[k] and avion + RESEAUX[k] or 0 end
	r.IntercomUnitId = pret and numero(reseau) or 0
	if pret and reseau < 0 then r.modulation = ETEINTE end
	local q = d.radios[4] -- écoute seule : ce qui se dit dans sa propre cabine, quel que soit le choix de l'interphone
	if q and pret and reseau >= 0 and numero(cabine) > 0 then
		q.name, q.freq, q.modulation, q.freqMode, q.volMode, q.rtMode = cabine == 2 and "Aft cabin" or "Cockpit", 100, 2, 0, 0, 0
		q.rxOnly, q.volume, q.IntercomUnitId = true, r.volume, numero(cabine)
	end
	for k, q in ipairs(RADIOS) do
		r = d.radios[k + 1]
		local f = math.floor(lire("RADIO"..k.."_ACTIVE", 0) * 1000 + 0.5) * 1000 -- kHz entiers, puis Hz
		local marche = lire("RADIO"..k.."_MARCHE", 0) > 0.5 and f >= 118e6 and f <= 399.975e6
		r.name, r.modulation, r.freqMode, r.volMode, r.rtMode = q.nom, 0, 0, 0, 0
		r.freqMin, r.freqMax, r.encMode, r.enc = 118e6, 399.975e6, 0, false
		r.freq, r.secFreq = marche and f or 1, marche and q.garde or 0 -- 1 : radio éteinte, comme dans les autres avions de SRS
		r.volume = pret and volume(lire("MB_SRS_V"..k, 1)) or 1
	end
	if pret and lire("MB_SRS_CASQUE", 1) < 0.5 then for i = 1, 4 do if d.radios[i] then d.radios[i].modulation = ETEINTE end end end -- casque posé : rien, même avec la touche de SRS
	if pret then d.selected, d.ptt = lire("MB_SRS_CHOIX", 1), lire("MB_SRS_PTT", 0) > 0.5 end
	local function mode(n) return math.floor(lire("XPDR_M"..n, -1) + 0.5) end
	d.iff = {status = math.floor(lire("XPDR_ETAT", 0) + 0.5), mode1 = mode(1), mode2 = mode(2), mode3 = mode(3), mode4 = lire("XPDR_M4", 0) == 1, control = 0, expansion = false, mic = -1}
	return d
end

local M = {}
function M.register(SR)
	outil = SR
	SR.exporters[AVION] = poste
end
return M
