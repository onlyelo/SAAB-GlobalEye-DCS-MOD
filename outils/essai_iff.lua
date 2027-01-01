-- Essai hors jeu du transpondeur et de l'IFF : panneau radio, fichier donné à SRS, passerelle IFF (faux serveur SRS, deux joueurs), interrogation des pistes.
-- "/g/DCS World/bin/luae.exe" outils/essai_iff.lua
local S, NM = "mod/Cockpit/Scripts/", 1852
local fautes, essais = 0, 0
local function voir(titre, lu, attendu)
	essais = essais + 1
	local bon = type(lu) == "number" and type(attendu) == "number" and math.abs(lu - attendu) < 0.001 or lu == attendu
	if not bon then fautes = fautes + 1 end
	print((bon and "ok    " or "FAUTE ")..titre..(bon and "" or " : "..tostring(lu).." au lieu de "..tostring(attendu)))
end
local function parametres()
	local P = {}
	return P, function(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
end

print("--- transpondeur au panneau radio, et ce que SRS reçoit")
local place = 0
local function poste_radio()
	local P, poignee = parametres()
	local E = setmetatable({}, {__index = _G})
	E.P, E.sons = P, 0
	E.LockOn_Options = {script_path = S, common_script_path = "", init_conditions = {birth_place = "AIR_HOT"}}
	E.get_param_handle, E.make_default_activity = poignee, function() end
	E.get_player_crew_index = function() return place end
	E.messages = {}
	E.print_message_to_user, E.dispatch_action, E.get_aircraft_mission_data = function(m) E.messages[#E.messages + 1] = m end, function(_, c, v) E.ordre = {c, v} end, function() end
	local D = {listen_command = function() end}
	function D:performClickableAction(i, v) E.SetCommand(i, v) end
	E.GetSelf = function() return D end
	E.GetDevice = function() return setmetatable({}, {__index = function() return function() end end}) end
	E.create_sound_host = function() return {create_sound = function() return {play_once = function() E.sons = E.sons + 1 end, update = function() end} end} end
	E.dofile = function(f) local c = assert(loadfile(f)) setfenv(c, E) return c() end
	for _, k in ipairs({"ALIM_BARRE_SEC", "ALIM_BARRE_1", "ALIM_BARRE_2", "CDE_CASQUE_G", "CDE_CASQUE_D", "CDE_CASQUE_OP2"}) do poignee(k):set(1) end
	E.dofile(S.."Systems/radio.lua")
	E.post_initialize()
	function E.passer(s) for _ = 1, s * 20 do E.update() end end
	function E.appui(nom, s) E.SetCommand(E.device_commands[nom], 1) E.passer(s or 0.1) E.SetCommand(E.device_commands[nom], 0) E.passer(0.1) end
	function E.cran(n) for _ = 1, math.abs(n) do E.SetCommand(E.device_commands.RADIO_G_FREQ, n > 0 and 0.05 or -0.05) E.passer(0.2) end end
	function E.v(n) return P[n] and P[n].v end
	function E.regler(n, v) poignee(n):set(v) end
	return E
end
local function srs(E, ancien) -- faux SRS : même table de départ que son script d'export. Depuis la 2.5.0.1 il n'y a plus get_param_handle, seulement SR.getParam ; ancien : SRS d'avant
	local c = assert(loadfile("mod/SRS/autoload.lua")) setfenv(c, setmetatable({get_param_handle = ancien and E.get_param_handle or nil}, {__index = _G}))
	local SR = {exporters = {}, getParam = not ancien and function(n) return tonumber(E.get_param_handle(n):get()) or 0 end or nil} c().register(SR)
	local d = {unitId = 16778240, selected = 1, ptt = false, radios = {}, control = 0, iff = {status = 0, mode1 = 0, mode2 = -1, mode3 = 0, mode4 = 0, control = 1, expansion = false, mic = -1}}
	for i = 1, 6 do d.radios[i] = {name = "", freq = i == 1 and 100 or 0, modulation = 3, volume = 1, secFreq = 0, freqMin = 1, freqMax = 1, encKey = 0, enc = false, encMode = 0, freqMode = 0, guardFreqMode = 0, volMode = 0, expansion = false, rtMode = 2} end
	return SR.exporters.GlobalEye_FR(d)
end
print("--- interphone : à qui chacun parle, qui l'entend, casque")
do
	-- même règle que SRS : le paquet porte le numéro du réseau choisi (sinon celui de l'avion) ; on l'entend si c'est celui de l'avion ou d'une de ses radios d'interphone
	local function envoi(d) local r = d.radios[d.selected + 1] if not d.ptt or not r or r.modulation == 3 or r.rxOnly then return end return r.modulation == 2 and (r.IntercomUnitId > 0 and r.IntercomUnitId or d.unitId) or "radio "..d.selected end
	local function entend(d, n) for _, r in ipairs(d.radios) do if r.modulation == 2 and r.volume > 0 and (n == d.unitId or r.IntercomUnitId == n) then return true end end return false end
	local noms, E = {[0] = "G", "D", "OP1", "OP2", "OP3"}, {}
	for p, n in pairs(noms) do place = p E[p] = poste_radio() E[p].regler("CDE_CASQUE_"..n, 1) E[p].regler("ALIM_OP"..math.max(1, p - 1), 1) end
	local function donner(n, v) for _, e in pairs(E) do e.regler(n, v) end end -- valeurs partagées
	for q = 1, 5 do donner("CDE_OP"..q.."_INT_L3", 1) donner("CDE_OP"..q.."_INT_L1", 0) donner("CDE_OP"..q.."_INT_VOL", 0.6) donner("CDE_OP"..q.."_AUD_INT1", 1) end
	local function table_srs(p) place = p E[p].passer(0.1) return srs(E[p]) end
	local function qui(p) -- p tient sa touche « parler à l'interphone » : la liste de ceux qui l'entendent
		E[p].regler("MB_PARLER", 1) local n, l = envoi(table_srs(p)), "" E[p].regler("MB_PARLER", 0) table_srs(p)
		for a = 0, 4 do if a ~= p and n and entend(table_srs(a), n) then l = l..a end end
		return l
	end
	voir("pilote, tout l'avion", qui(0), "1234") voir("opérateur 1, tous", qui(2), "0134")
	donner("CDE_LAT_G_INTERCOM", 1) voir("pilote, pilotes seulement : l'arrière n'entend rien", qui(0), "1") voir("le copilote, resté sur tous", qui(1), "0234") voir("il entend toujours l'opérateur 1", qui(2), "0134")
	donner("CDE_OP2_INT_L3", 0) donner("CDE_OP2_INT_L1", 1) voir("opérateur 2, cabine arrière : pas les pilotes", qui(3), "24")
	donner("CDE_OP2_INT_L1", 0) donner("CDE_OP2_INT_L2", 1) voir("opérateur 2, poste de pilotage : les pilotes seulement", qui(3), "01") voir("et il entend les pilotes entre eux", qui(0), "13") voir("il entend encore sa cabine", qui(4), "0123")
	donner("CDE_OP2_INT_L2", 0) donner("CDE_OP2_INT_L4", 1) voir("coupé : ne parle pas", qui(3), "") voir("coupé : n'entend pas", qui(2), "014")
	donner("CDE_OP2_INT_L4", 0) donner("CDE_OP2_INT_L3", 1)
	-- casque posé
	E[3].regler("CDE_CASQUE_OP2", 0) voir("casque posé : ne parle pas", qui(3), "") voir("casque posé : n'entend pas", qui(2), "014") voir("rappel affiché", E[3].messages[#E[3].messages], "Casque posé : clique dessus pour entendre la radio et parler.")
	local d, n = table_srs(3), 0 for _, r in ipairs(d.radios) do if r.modulation ~= 3 then n = n + 1 end end voir("casque posé : aucune radio, même pour la touche de SRS", n, 0)
	E[3].regler("CDE_CASQUE_OP2", 1) voir("casque remis : tout revient", qui(3), "0124")
	-- la touche de l'interphone n'emmène pas la radio, et l'inverse
	d = table_srs(0) voir("au repos : COM 1 choisie, rien ne part", d.selected == 1 and envoi(d) == nil, true)
	E[0].regler("CDE_VOLANT_G_ALTERNAT", 1) voir("alternat du volant : COM 1", envoi(table_srs(0)), "radio 1") E[0].regler("CDE_VOLANT_G_ALTERNAT", 0) table_srs(0)
	for _, e in pairs(E) do e.regler("MB_EQUIPAGE", 1) end E[2].ordre = nil E[2].regler("CDE_VOLANT_G_ALTERNAT", 1) table_srs(2) voir("le pilote appuie : la radio de l'opérateur ne part pas", E[2].ordre, nil) E[2].regler("CDE_VOLANT_G_ALTERNAT", 0) table_srs(2)
	E[2].regler("OPS1_EMIS", 4) E[2].regler("MB_PARLER", 2) voir("opérateur : parler sur UHF 1", envoi(table_srs(2)), "radio 2") E[2].regler("OPS1_EMIS", 6) voir("HF : n'existe pas, rien ne part", envoi(table_srs(2)), nil) E[2].regler("MB_PARLER", 0)
	E[0].regler("CDE_CASQUE_G", 0) E[0].regler("CDE_VOLANT_G_ALTERNAT", 1) voir("pilote sans casque : l'alternat ne part pas", envoi(table_srs(0)), nil) E[0].regler("CDE_VOLANT_G_ALTERNAT", 0) E[0].regler("CDE_CASQUE_G", 1)
	place = 0 E[0].appui("AUDIO_G_07") voir("écoute interphone coupée au panneau audio", table_srs(0).radios[1].volume, 0) E[0].appui("AUDIO_G_07") voir("rallumée", table_srs(0).radios[1].volume, 1)
	place = 0
end
do
	local E = poste_radio() E.passer(1)
	voir("bouton TCAS au départ en vol : répond", E.v("XPDR_ETAT"), 1)
	local d = srs(E)
	local a = srs(E, true)
	for k = 2, 3 do voir("COM "..(k - 1).." reçue par SRS", d.radios[k].freq, E.v("RADIO"..(k - 1).."_ACTIVE") * 1e6) voir("COM "..(k - 1).." : vraie fréquence", d.radios[k].freq > 118e6, true) voir("COM "..(k - 1)..", SRS d'avant", a.radios[k].freq, d.radios[k].freq) end
	voir("SRS : en marche", d.iff.status, 1) voir("SRS : mode 3", d.iff.mode3, 2000) voir("SRS : mode 1 coupé", d.iff.mode1, -1) voir("SRS : mode 4", d.iff.mode4, true) voir("SRS : réglé depuis le poste", d.iff.control, 0)
	E.appui("RADIO_G_ATC2") voir("page IFF", E.v("RADIO_G_PAGE"), 6) voir("ligne du mode 4", E.v("XPDR_LIGNE"), 1) voir("ce que propose la molette", E.v("XPDR_ATT4"), 3)
	E.appui("RADIO_G_FREQ_APPUI") voir("HOLD", E.v("XPDR_SEL4"), 3) voir("HOLD : ne répond plus", srs(E).iff.mode4, false) voir("HOLD en vol : signalé", E.v("XPDR_ALERTE"), 2) voir("HOLD : clé gardée", E.v("XPDR_CLE"), 1)
	E.appui("RADIO_G_FREQ_APPUI") voir("ON", E.v("XPDR_M4"), 1) voir("plus d'alerte", E.v("XPDR_ALERTE"), 0)
	E.appui("RADIO_G_ATC2") E.cran(7) voir("mode 1 : 7 crans", E.v("XPDR_ATT1"), 13) voir("rien n'est envoyé avant l'appui", srs(E).iff.mode1, -1)
	E.appui("RADIO_G_FREQ_APPUI") voir("mode 1 envoyé", srs(E).iff.mode1, 13) E.appui("RADIO_G_FREQ_APPUI") voir("même code : coupé", srs(E).iff.mode1, -1) E.appui("RADIO_G_FREQ_APPUI")
	E.appui("RADIO_G_ATC2") E.cran(9) E.appui("RADIO_G_FREQ_APPUI") voir("mode 2", srs(E).iff.mode2, 11)
	E.appui("RADIO_G_ATC2") E.appui("RADIO_G_FREQ_APPUI") voir("mode 3 coupé", srs(E).iff.mode3, -1) E.appui("RADIO_G_FREQ_APPUI") voir("mode 3 remis", srs(E).iff.mode3, 2000)
	E.appui("RADIO_G_ATC2") voir("altitude donnée", E.v("XPDR_MC"), 1) E.appui("RADIO_G_FREQ_APPUI") voir("altitude coupée", E.v("XPDR_MC"), 0) E.appui("RADIO_G_FREQ_APPUI")
	E.appui("RADIO_G_FREQ_APPUI", 0.8) voir("IDENT : SRS", srs(E).iff.status, 2) voir("IDENT : poste", E.v("ATC_IDENT"), 1) E.passer(19) voir("IDENT fini", srs(E).iff.status, 1)
	E.appui("RADIO_G_ATC2") E.appui("RADIO_G_FREQ_APPUI") voir("détresse : 7700", srs(E).iff.mode3, 7700) voir("détresse : code du poste", E.v("ATC_CODE"), 7700)
	E.SetCommand(E.device_commands.TCAS, 0) E.passer(0.2) voir("la détresse répond même en veille", srs(E).iff.status, 1)
	E.appui("RADIO_G_FREQ_APPUI") voir("veille : ne répond plus", srs(E).iff.status, 0) voir("veille en vol : signalée", E.v("XPDR_ALERTE"), 2) E.SetCommand(E.device_commands.TCAS, 0.4) E.passer(0.2)
	E.regler("NB_XPDR_DEMANDE", 1) E.passer(0.2) voir("touche IDENT", srs(E).iff.status, 2) voir("demande consommée", E.v("NB_XPDR_DEMANDE"), 0) E.passer(19)
	E.regler("NB_XPDR_DEMANDE", 4) E.passer(0.2) voir("touche de la page", E.v("PAGE_BAS"), 27) E.regler("PAGE_BAS", 0)
	E.appui("ACARS") voir("ACARS : COM / NAV", E.v("PAGE_BAS"), 14) E.appui("ACARS") voir("ACARS : XPDR / IFF", E.v("PAGE_BAS"), 27) E.appui("ACARS") voir("ACARS : carte", E.v("PAGE_BAS"), 0)
	-- clé du mode 4
	E.appui("RADIO_G_ATC2") voir("retour à la première ligne", E.v("XPDR_LIGNE"), 1) E.cran(1) voir("ZERO se choisit exprès", E.v("XPDR_ATT4"), 4)
	E.appui("RADIO_G_FREQ_APPUI") voir("ZERO : clé effacée", E.v("XPDR_CLE"), 0) voir("puis propose ON", E.v("XPDR_ATT4"), 2)
	local s = E.sons
	E.appui("RADIO_G_FREQ_APPUI") voir("ON sans clé", E.v("XPDR_M4"), 2) voir("alarme", E.v("XPDR_ALERTE"), 1) voir("carillon, une fois", E.sons, s + 1) voir("SRS : pas de mode 4", srs(E).iff.mode4, false)
	E.passer(8) voir("en vol la clé ne se recharge pas", E.v("XPDR_CLE"), 0) E.regler("S_SOL_VOL", 1) E.passer(3) voir("au sol : chargement, plus d'alarme", E.v("XPDR_ALERTE"), 0) E.passer(3) voir("clé chargée", E.v("XPDR_M4"), 1)
	E.regler("S_SOL_VOL", 0) E.regler("ALIM_BARRE_SEC", 0) E.passer(2) voir("sans courant : muet", srs(E).iff.status, 0) E.regler("ALIM_BARRE_SEC", 1) E.passer(0.2) voir("coupure courte : clé gardée", E.v("XPDR_CLE"), 1)
	E.regler("ALIM_BARRE_SEC", 0) E.passer(5) E.regler("ALIM_BARRE_SEC", 1) E.passer(0.2) voir("coupure longue : clé perdue", E.v("XPDR_CLE"), 0) E.regler("S_SOL_VOL", 1) E.passer(6)
	E.regler("NB_XPDR_DEMANDE", 2) E.passer(0.2) voir("touche : HOLD", E.v("XPDR_SEL4"), 3) E.regler("ALIM_BARRE_SEC", 0) E.passer(5) E.regler("ALIM_BARRE_SEC", 1) E.passer(0.2) voir("HOLD garde la clé sans courant", E.v("XPDR_CLE"), 1)
end
do -- casque posé : ni radio ni parole, et un rappel
	local E = poste_radio() E.passer(1)
	voir("casque porté : COM 1 entendue", srs(E).radios[2].volume > 0, true) voir("casque porté : pas de rappel", #E.messages, 0)
	E.regler("CDE_CASQUE_G", 0) E.passer(0.2) local d = srs(E)
	voir("casque posé : COM 1 muette", d.radios[2].volume, 0) voir("casque posé : COM 2 muette", d.radios[3].volume, 0) voir("casque posé : interphone muet", d.radios[1].volume, 0) voir("casque posé : ne parle nulle part", d.selected, -1)
	E.ordre = nil E.regler("CDE_VOLANT_G_ALTERNAT", 1) E.passer(0.5) voir("casque posé : alternat sans effet", srs(E).ptt, false) voir("casque posé : rien au jeu non plus", E.ordre, nil) voir("en cherchant à parler : un rappel", #E.messages, 1)
	E.passer(5) voir("rappel : pas de rafale", #E.messages, 1)
	E.regler("CDE_CASQUE_G", 1) E.passer(0.2) d = srs(E) voir("casque remis bouton tenu : parle", d.ptt, true) voir("casque remis : COM 1", d.selected, 1) voir("casque remis : on entend", d.radios[2].volume > 0, true)
	E.regler("CDE_VOLANT_G_ALTERNAT", 0) E.passer(0.5)
	-- chaque place a le sien
	place = 1 E.passer(1) voir("copilote casqué : entend", srs(E).radios[2].volume > 0 or srs(E).radios[3].volume > 0, true)
	E.regler("CDE_CASQUE_D", 0) E.passer(0.2) voir("copilote sans casque : muet", srs(E).selected, -1) E.regler("CDE_CASQUE_G", 0) E.regler("CDE_CASQUE_D", 1) E.passer(0.2) voir("casque du pilote posé : sans effet sur le copilote", srs(E).selected >= 1, true)
	place = 4 local n = #E.messages E.passer(3) voir("opérateur assis : rappel après 4 s", #E.messages, n) E.passer(2) voir("opérateur sans casque : rappel", #E.messages, n + 1) E.passer(20) voir("une seule fois", #E.messages, n + 1)
	place = 0
end
do -- radios vues par SRS
	local E = poste_radio() E.passer(1)
	local d = srs(E)
	voir("interphone", d.radios[1].modulation, 2) voir("COM 1 : fréquence en hertz", d.radios[2].freq, math.floor(E.v("RADIO1_ACTIVE") * 1000 + 0.5) * 1000) voir("COM 2", d.radios[3].freq, math.floor(E.v("RADIO2_ACTIVE") * 1000 + 0.5) * 1000)
	voir("AM", d.radios[2].modulation, 0) voir("la quatrième écoute la cabine, sans émettre", d.radios[4].modulation == 2 and d.radios[4].rxOnly and d.radios[4].IntercomUnitId, 516778240) voir("la cinquième reste coupée", d.radios[5].modulation, 3) voir("volume de la molette", d.radios[2].volume, E.v("RADIO1_VOLUME")) voir("pilote : parle sur COM 1", d.selected, 1) voir("choix suivi", d.control, 1)
	E.regler("CDE_VOLANT_G_ALTERNAT", 1) E.passer(0.2) voir("alternat du volant", srs(E).ptt, true) E.regler("CDE_VOLANT_G_ALTERNAT", 0) E.passer(0.2) voir("relâché", srs(E).ptt, false)
	E.appui("AUDIO_G_18") voir("émission sur COM 2", srs(E).selected, 2) E.appui("AUDIO_G_21") voir("cabine : interphone", srs(E).selected, 0) E.appui("AUDIO_G_19") voir("HF : pas de radio", srs(E).selected, -1) E.appui("AUDIO_G_15")
	E.appui("AUDIO_G_02") E.appui("AUDIO_G_04") voir("écoute de COM 2 coupée", srs(E).radios[3].volume, 0)
	E.regler("ALIM_BARRE_2", 0) E.passer(0.5) voir("COM 2 sans courant : éteinte", srs(E).radios[3].freq, 1) E.regler("ALIM_BARRE_2", 1)
	-- copilote invité : ses propres choix, les valeurs partagées pour le reste
	place = 1 E.regler("INVITE", 1) E.passer(0.2) voir("copilote : parle sur COM 2", srs(E).selected, 2) voir("copilote : même transpondeur", srs(E).iff.mode3, 2000)
	-- opérateur 2
	place = 3
	for k, x in pairs({ALIM_OP2 = 1, OPS2_EMIS = 1, CDE_OP2_AUD_VHF1 = 1, CDE_OP2_AUD_UHF1 = 1, CDE_OP2_RAD_VOL = 0.5, CDE_OP2_AUD_VOL = 0.5, CDE_OP2_INT_VOL = 0.6, CDE_OP2_AUD_INT1 = 1, CDE_OP2_AUD_VEILLE = 1}) do E.regler(k, x) end
	E.passer(0.2) d = srs(E) voir("poste en veille : interphone seul", d.selected, 0) voir("son volume", d.radios[1].volume, 0.6) voir("radios muettes", d.radios[2].volume, 0)
	E.regler("CDE_OP2_AUD_VEILLE", 0) E.regler("CDE_OP2_AUD_EMISSION", 1) E.passer(0.2) d = srs(E) voir("émission : VHF 1 = COM 1", d.selected, 1) voir("volume : radio x casque", d.radios[2].volume, 0.25)
	E.regler("OPS2_EMIS", 4) E.passer(0.2) voir("UHF 1 = COM 2", srs(E).selected, 2) E.regler("OPS2_EMIS", 6) E.passer(0.2) voir("HF : pas de radio", srs(E).selected, -1)
	place = 0
	local vide = srs({get_param_handle = function() error("pas de poste") end}) voir("poste absent : pas d'erreur, radios éteintes", vide.radios[2].freq, 1) voir("et SRS garde la main", vide.control, 0)
end

print("--- passerelle IFF : faux serveur SRS, deux joueurs")
local heure, horloge = 100, 1000
local fichier = {date = 0, clients = {}}
local joueurs = {} -- numéro -> PC
local function pc(id, avions, moi_id, solo)
	local E = setmetatable({}, {__index = _G})
	E.envois, E.recus, E.journal, E.id = {}, {}, {}, id
	local prise = {settimeout = function() end, setsockname = function() return true end, close = function() end, receive = function() return table.remove(E.recus, 1) end, sendto = function(_, m) E.envois[#E.envois + 1] = m end}
	E.RPC = {method = {}, sendEvent = function(a, nom, ...) if joueurs[a] and joueurs[a].RPC.method[nom] then joueurs[a].RPC.method[nom](id, ...) end end}
	E.require = function(n) return n == "socket" and {udp = function() return prise end} or n == "RPC" and E.RPC or {attributes = function(f) return E.serveur_srs and f:find("Server") and fichier.date or nil end} end
	E.io = {open = function() return {read = function() return "json" end, close = function() end} end}
	E.os = {getenv = function() return "C:\\Program Files" end, time = function() return horloge end}
	E.log = {INFO = 1, write = function(_, _, l) E.journal[#E.journal + 1] = l end}
	E.net = {json2lua = function() return {Clients = fichier.clients} end, get_slot = function(q) return joueurs[q] and 2, joueurs[q] and tostring(q * 10) end, get_my_player_id = function() return id end, get_server_id = function() return 1 end, send_rpc_request = function() end}
	E.DCS = {isMultiplayer = function() return not solo end, getRealTime = function() return heure end, getUnitType = function(u) return joueurs[tonumber(u) / 10].avion or "GlobalEye_FR" end, setUserCallbacks = function(r) E.rappels = r end}
	E.Export = {LoGetPlayerPlaneId = function() return moi_id end, LoIsObjectExportAllowed = function() return E.refuse ~= true end, LoGetWorldObjects = function() return avions end,
		LoGetSelfData = function() local o = avions[moi_id] return {Name = "GlobalEye_FR", Position = o.Position, CoalitionID = o.CoalitionID} end}
	local c = assert(loadfile("outils/passerelle/GlobalEyeIFF.lua")) setfenv(c, E) c()
	E.rappels.onSimulationStart()
	return E
end
local function objet(nord, est, alt, camp, nom, genre) return {Position = {x = nord * NM, y = alt, z = est * NM}, CoalitionID = camp, UnitName = nom, Type = {level1 = genre or 1}} end
local function tourner(s) for _ = 1, s do heure, horloge = heure + 1, horloge + 1 if fichier.vivant then fichier.date = horloge end for _, E in pairs(joueurs) do if E.xpdr then E.recus[#E.recus + 1] = E.xpdr end E.rappels.onSimulationFrame() end end end
local function reponse(E, id) for i = #E.envois, 1, -1 do local r = E.envois[i]:match("[|;]"..id..",[^,]+,[^,]+,[^,]+,([^;]+)") if r then return r end end end
local AVIONS = {
	[16777472] = objet(0, 0, 9000, 2, "Pilote 1"), [16777728] = objet(5, 40, 9000, 2, "Pilote 2"),
	[501] = objet(0, 60, 8000, 2, "Viper @IFF:(12)[7384]7512FR"), [502] = objet(20, 60, 8000, 2, "Ford 1-1"), [503] = objet(-30, 60, 8000, 1, "Bandit #IFF:7001XX"),
	[504] = objet(40, 60, 8000, 2, "Joueur SRS"), [505] = objet(60, 60, 8000, 2, "Joueur muet"), [506] = objet(-60, 60, 8000, 1, "Joueur rouge"), [507] = objet(0, 90, 0, 2, "Fregate", 3), [508] = objet(0, 30, 0, 2, "Camion", 2), [509] = objet(0, 900, 9000, 2, "Trop loin")}
do
	local E = pc(1, AVIONS, 16777472, true) joueurs = {E}
	tourner(3) voir("le poste ne demande rien : rien n'est envoyé", #E.envois, 0)
	E.xpdr = "GIX1|1|-1|-1|2000|1|1" tourner(2)
	voir("nom de mission : tous les modes", reponse(E, 501), "1,4,1,12,7384,7512,1,1") voir("nom de mission : mauvaise clé", reponse(E, 503), "0,4,1,-1,-1,7001,2,1") voir("sans code : le jeu seulement", reponse(E, 502), "1,1,0,-1,-1,-1,0,-1")
	voir("navire compris", reponse(E, 507), "1,1,0,-1,-1,-1,0,-1") voir("pas les véhicules", reponse(E, 508), nil) voir("pas nous", reponse(E, 16777472), nil) voir("pas au-delà de la portée", reponse(E, 509), nil)
	fichier.vivant, E.serveur_srs = true, true
	fichier.clients = {{Seat = 0, RadioInfo = {unitId = 504, iff = {control = 0, status = 1, mode1 = 33, mode2 = -1, mode3 = 1234, mode4 = true}}}, {Seat = 0, RadioInfo = {unitId = 505, iff = {control = 1, status = 0, mode1 = 0, mode2 = -1, mode3 = 0, mode4 = false}}},
		{Seat = 1, RadioInfo = {unitId = 506, iff = {control = 0, status = 2, mode1 = -1, mode2 = -1, mode3 = 4321, mode4 = true}}}, {Seat = 0, RadioInfo = {unitId = 0}}, {Name = "spectateur"}}
	tourner(8) voir("SRS : codes d'un joueur", reponse(E, 504), "1,2,1,33,-1,1234,1,-1") voir("SRS : transpondeur éteint", reponse(E, 505), "1,2,0,0,-1,0,0,-1") voir("SRS : IDENT", reponse(E, 506), "0,2,2,-1,-1,4321,1,-1")
	fichier.vivant = false tourner(40) voir("serveur SRS arrêté : on n'invente plus", reponse(E, 504), "1,1,0,-1,-1,-1,0,-1")
	E.refuse = true E.envois = {} tourner(3) voir("export refusé par le serveur : rien", #E.envois, 0) voir("dit au journal", E.journal[#E.journal]:find("refusé") ~= nil, true)
end
local dernier -- messages envoyés au poste de l'hôte, pour la suite
do
	joueurs = {} local H, C = pc(1, AVIONS, 16777472), pc(2, AVIONS, 16777728) joueurs = {H, C}
	H.serveur_srs, fichier.vivant = true, true H.xpdr, C.xpdr = "GIX1|1|13|-1|2000|1|1", "GIX1|2|-1|11|4501|0|1"
	tourner(12)
	voir("l'hôte connaît l'autre GlobalEye", reponse(H, 16777728), "1,3,2,-1,11,4501,0,1") voir("le client connaît l'hôte", reponse(C, 16777472), "1,3,1,13,-1,2000,1,1") voir("le client reçoit les codes de SRS", reponse(C, 504), "1,2,1,33,-1,1234,1,-1")
	C.RPC.method.GlobalEyeIFFListe(7, "502,2,1,-1,-1,1111,1,-1;") tourner(1) voir("liste refusée si elle ne vient pas du serveur", reponse(C, 502), "1,1,0,-1,-1,-1,0,-1")
	H.RPC.method.GlobalEyeIFFAnnonce(2, 502, "1,2,3") H.RPC.method.GlobalEyeIFFAnnonce(2, 502, "9,-1,-1,1111,1,1") tourner(1) voir("annonce mal formée ignorée", reponse(H, 502), "1,1,0,-1,-1,-1,0,-1")
	tourner(2) C.avion = "F-16C_50" H.RPC.method.GlobalEyeIFFAnnonce(2, 502, "1,-1,-1,1111,1,1") tourner(2) voir("annonce d'un autre avion refusée", reponse(H, 502), "1,1,0,-1,-1,-1,0,-1") C.avion = nil
	tourner(4) H.envois = {} tourner(1) dernier = H.envois
	voir("aucune erreur", (function() for _, E in ipairs({H, C}) do for _, l in ipairs(E.journal) do if l:find("erreur") then return l end end end return "aucune" end)(), "aucune")
end

print("--- interrogation des pistes")
do
	local P, poignee = parametres()
	local E, t = setmetatable({}, {__index = _G}), 0
	local recus = {}
	local prise = {settimeout = function() end, setsockname = function() return true end, close = function() end, receive = function() return table.remove(recus, 1) end, sendto = function(_, m) if m:find("^GIX1") then E.annonce = m end end}
	E.LockOn_Options, E.get_param_handle, E.make_default_activity = {script_path = S, common_script_path = ""}, poignee, function() end
	E.dofile = function(f) if f:find("brique_reseau") then return {udp = function() return prise end} end local c = assert(loadfile(f)) setfenv(c, E) local a, b = c() if f:find("reglages_capteurs") then E.JOURNAL_CAPTEURS = false end return a, b end
	local D = {listen_command = function() end} function D:performClickableAction(i, v) E.SetCommand(i, v) end
	E.GetSelf = function() return D end
	local relief = {GetHeight = function() return 0 end, GetSurfaceType = function() return "land" end, isVisible = function(_, _, _, x) return not E.montagne or x < 30 * NM end}
	E.require = function(n) return n == "terrain" and relief or require(n) end
	E.get_base_data = function() return {getSelfCoordinates = function() return 0, 9000, 0 end, getHeading = function() return 0 end} end
	E.lo_to_geo_coords = function(x, z) return {lat = 42 + x / 111120, lon = 42 + z / 111120 / math.cos(math.rad(42))} end
	E.SOURCE_CAPTEURS = {maj = function() end, emetteurs = function() return {} end, contacts = function(t)
		local l = {} for id, o in pairs(AVIONS) do if o.Type.level1 == 1 and id ~= 16777472 and id ~= 509 then l[#l + 1] = {cle = id, x = o.Position.x, z = o.Position.z, alt = o.Position.y, t = t, ami = o.CoalitionID == 2, cat = 1, vrai_nom = "avion"} end end return l end}
	for k, x in pairs({MISSION_ALIM = 1, ALIM_BARRE_SEC = 1, XPDR_CLE = 1, XPDR_ETAT = 1, XPDR_M1 = -1, XPDR_M2 = -1, XPDR_M3 = 2000, XPDR_M4 = 1, XPDR_MC = 1}) do poignee(k):set(x) end
	for _, k in ipairs({"ORD_IFF", "ORD_IFF_PISTE", "ORD_IFF_COUPE", "ORD_IFF_SECT", "ORD_IFF_AZ", "ORD_IFF_DEMI"}) do poignee(k) end
	E.math = setmetatable({random = function() return 0 end}, {__index = math}) -- chaque passage du radar voit tout
	E.dofile(S.."Systems/mission.lua") E.post_initialize()
	for i, c in pairs(E.COMMANDES) do if c.nom == "RADAR_MISSION" then E.SetCommand(i, 1) end if c.nom == "LIAISON_16" then E.SetCommand(i, 0) end end
	local passer_messages = true
	local function voler(s) for k = 1, s * 20 do t = t + 0.05 if passer_messages and k % 20 == 1 then for _, m in ipairs(dernier) do recus[#recus + 1] = m end end E.update() end end
	local function piste(id) local o = AVIONS[id] for k = 1, 32 do if P["PST"..k.."_ID"].v > 0 and math.abs(P["PST"..k.."_X"].v - o.Position.z) < 1500 and math.abs(P["PST"..k.."_Y"].v - o.Position.x) < 1500 then return "PST"..k end end end
	local function v(id, c) local q = piste(id) return q and P[q.."_"..c].v end
	voler(20)
	voir("notre état part vers la passerelle", E.annonce, "GIX1|1|-1|-1|2000|1|1") voir("codes des autres équipages : reçus", P.IFF_SOURCE.v, 2)
	voir("mission : mode 4 valide = ami", v(501, "ID"), 2) voir("mission : modes 1 et 2", v(501, "M12"), 14 * 10000 + 7386) voir("mission : mode 3", v(501, "M3"), 7514) voir("mission : résultat", v(501, "IFF"), 4121)
	voir("joueur avec mode 4 : ami", v(504, "ID"), 2) voir("SRS : altitude inconnue", v(504, "IFF"), 2101)
	voir("ami au transpondeur éteint : reste inconnu", v(505, "ID"), 1) voir("aucun mode ne répond", v(505, "IFF"), 2211) voir("ses codes ne sont pas lus", v(505, "M3"), 1)
	voir("autre camp avec son mode 4 : pas de réponse", v(506, "IFF"), 2205) voir("mais son mode 3 se lit", v(506, "M3"), 4323) voir("jamais hostile pour autant", v(506, "ID"), 1)
	voir("mauvaise clé : mauvaise réponse", v(503, "IFF"), 4321) voir("reste inconnu", v(503, "ID"), 1)
	voir("avion sans code : le camp donné par le jeu", v(502, "IFF"), 1101) voir("classé ami", v(502, "ID"), 2)
	voir("GlobalEye sans mode 4 : les autres modes et IDENT", v(16777728, "IFF"), 3225)
	-- un ami coupe son transpondeur
	local avant = dernier
	dernier = {} for i, m in ipairs(avant) do dernier[i] = m:gsub("1,4,1,12,7384,7512,1,1", "1,4,0,-1,-1,-1,0,-1") end
	voler(10) voir("il se tait une fois : encore ami", v(501, "ID"), 2) voler(26) voir("trois silences : redevient inconnu", v(501, "ID"), 1) dernier = avant voler(10) voir("il répond : ami", v(501, "ID"), 2)
	-- sur demande seulement, puis un secteur
	P.ORD_IFF_COUPE.v = 1 dernier = {} for i, m in ipairs(avant) do dernier[i] = m:gsub("7512", "7500") end
	voler(20) voir("automatique coupé : rien de neuf", v(501, "M3"), 7514) voir("état de l'interrogateur", P.IFF_MARCHE.v, 2)
	P.ORD_IFF_PISTE.v = P[piste(502).."_NUM"].v P.ORD_IFF.v = 1 voler(1) voir("une autre piste demandée : pas celle-ci", v(501, "M3"), 7514)
	P.ORD_IFF_AZ.v, P.ORD_IFF_DEMI.v, P.ORD_IFF_SECT.v = 90, 10, 1 voler(1) voir("secteur : piste relue", v(501, "M3"), 7502) voir("compte rendu", P.IFF_S_REP.v, 1) voir("pistes dans le secteur", P.IFF_S_N.v, 2) voir("dont mode 4 valide", P.IFF_S_AMIS.v, 1)
	P.ORD_IFF_DEMI.v, P.ORD_IFF_SECT.v = 180, 2 voler(1) voir("tout autour", P.IFF_S_N.v, 7)
	-- empêchements
	P.XPDR_CLE.v = 0 P.ORD_IFF_SECT.v = 3 voler(1) voir("notre clé manque", math.floor(v(501, "IFF") / 100) % 10, 4) voir("les autres modes se lisent", v(501, "M3"), 7502) P.XPDR_CLE.v = 1
	E.montagne = true P.ORD_IFF_SECT.v = 4 voler(1) voir("relief entre les deux", v(504, "IFF") % 10, 4) voir("les autres répondent", v(501, "IFF") % 10, 1) E.montagne = false
	-- sans passerelle
	passer_messages, P.ORD_IFF_COUPE.v = false, 0 voler(20) voir("passerelle absente : le jeu", v(504, "IFF"), 1101) voir("dit au poste", P.IFF_SOURCE.v, 0)
	local maxi = 0 for k = 1, 32 do for _, c in ipairs({"IFF", "M12", "M3"}) do maxi = math.max(maxi, P["PST"..k.."_"..c].v) end end voir("sept chiffres au plus, pour le partage", maxi < 1e7, true)
end
print(essais.." essais, "..fautes.." faute(s)")
