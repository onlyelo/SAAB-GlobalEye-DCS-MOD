-- Système ALARMES : boutons d'acquittement, et sons du poste (carillons, voix). Sons fabriqués par outils/sons/generer.mjs.
-- Le modèle de vol compte : SON_ROUGE et SON_AMBRE (nouvelles alertes), VOIX_COMPTE (nouvelle annonce) avec VOIX_NUMERO.
SYSTEME = "ALARMES"
dofile(LockOn_Options.script_path.."Systems/commun.lua")

local NUMEROS = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31}
local voix, rouge, ambre, en_cours = {}, nil, nil, nil
local suivi = {}
for _, n in ipairs({"SON_ROUGE", "SON_AMBRE", "VOIX_COMPTE", "CM_SON"}) do suivi[n] = {p = get_param_handle(n)} end
local numero, numero_cm = get_param_handle("VOIX_NUMERO"), get_param_handle("CM_SON_N")
local function nouveau(n) -- vrai quand le compteur a monté ; la première lecture ne compte pas
	local s = suivi[n]
	local v = s.p:get()
	local oui = s.v and v > s.v
	s.v = v
	return oui
end

local depart_commun, maj_commun = post_initialize, update
function post_initialize()
	depart_commun()
	local hote = create_sound_host("COCKPIT", "2D", 0, 0, 0)
	for _, n in ipairs(NUMEROS) do voix[n] = hote:create_sound("GlobalEye_FR/voix_"..n) end
	rouge, ambre = hote:create_sound("GlobalEye_FR/carillon_rouge"), hote:create_sound("GlobalEye_FR/carillon_ambre")
end
-- joués aussi aux places invitées, où sur_temps ne tourne pas
function update()
	maj_commun()
	local r, a, v = nouveau("SON_ROUGE"), nouveau("SON_AMBRE"), nouveau("VOIX_COMPTE")
	if r then rouge:play_once() elseif a then ambre:play_once() end
	local m = nouveau("CM_SON")
	if m and voix[numero_cm:get()] then v, m = false, voix[numero_cm:get()] if en_cours then en_cours:stop() end en_cours = m m:play_once() end -- un missile passe avant les autres annonces
	if v and voix[numero:get()] then
		if en_cours then en_cours:stop() end
		en_cours = voix[numero:get()]
		en_cours:play_once()
	end
end
