-- Sites sol-air et navires reconnus à leur radar : radar entendu -> nom affiché, portée d'engagement (milles nautiques), nature.
-- Lu par Systems/mission.lua et Systems/capteurs_sites.lua. Portées de la version de DCS du 28/12/2026 ; un mod inconnu n'a pas de zone.
-- nature : "fixe" ne bouge pas, "mobile" peut repartir une fois son radar éteint, "mer". portee 0 : radar de veille, il ne tire pas.
-- Un radar de veille d'une batterie porte la zone de sa batterie, et « SR » après son nom.
ZONES_SAM = {
	{"SA-2", 23.2, "fixe", tir = {"SNR_75V"}, veille = {"RD_75"}, debut = {"S_75M"}},
	{"SA-3", 9.7, "fixe", tir = {"snr s-125 tr"}, veille = {"p-19 s-125 sr"}, debut = {"5p73"}},
	{"SA-5", 137.7, "fixe", tir = {"RPC_5N62V"}, veille = {"RLS_19J6", "P14_SR"}, debut = {"S-200"}},
	{"SA-6", 13.5, "mobile", tir = {"Kub 1S91 str"}, debut = {"Kub "}},
	{"SA-8", 5.6, "mobile", tir = {"Osa 9A33 ln"}, debut = {"Osa "}},
	{"SA-9", 2.3, "mobile", tir = {"Strela-1 9P31"}},
	{"SA-10", 64.8, "fixe", tir = {"S-300PS 40B6M tr", "S-300PS 5H63C 30H6_tr"}, veille = {"S-300PS 40B6MD sr", "S-300PS 64H6E sr"}, debut = {"S-300PS"}},
	{"SA-11", 27.0, "mobile", tir = {"SA-11 Buk LN 9A310M1"}, veille = {"SA-11 Buk SR 9S18M1"}, debut = {"SA-11 Buk"}},
	{"SA-13", 2.7, "mobile", tir = {"Strela-10M3"}},
	{"SA-15", 6.5, "mobile", tir = {"Tor 9A331"}, debut = {"Tor "}},
	{"SA-15", 8.6, "mobile", tir = {"CHAP_TorM2"}},
	{"SA-19", 4.3, "mobile", tir = {"2S6 Tunguska"}},
	{"SA-22", 10.8, "mobile", tir = {"CHAP_PantsirS1"}},
	{"HAWK", 24.3, "fixe", tir = {"Hawk tr"}, veille = {"Hawk sr", "Hawk cwar"}, debut = {"Hawk "}},
	{"PATRIOT", 54.0, "fixe", tir = {"Patriot str"}, debut = {"Patriot "}},
	{"NASAMS", 8.1, "fixe", tir = {"NASAMS_Radar_MPQ64F1"}, debut = {"NASAMS_"}},
	{"ROLAND", 4.3, "mobile", tir = {"Roland ADS"}, veille = {"Roland Radar"}},
	{"RAPIER", 3.7, "fixe", tir = {"rapier_fsa_blindfire_radar", "rapier_fsa_launcher"}, debut = {"rapier_"}},
	{"IRIS-T", 21.6, "fixe", tir = {"CHAP_IRISTSLM_STR"}, debut = {"CHAP_IRIST"}},
	{"HQ-7", 8.1, "mobile", tir = {"HQ-7_LN_SP"}, veille = {"HQ-7_STR_SP"}, debut = {"HQ-7_"}},
	{"ZSU-23", 1.3, "mobile", tir = {"ZSU-23-4 Shilka"}},
	{"GEPARD", 2.2, "mobile", tir = {"Gepard"}},
	{"VULCAN", 1.1, "mobile", tir = {"Vulcan"}},
	{"AVENGER", 2.4, "mobile", tir = {"M1097 Avenger"}},
	{"EWR 1L13", 0, "fixe", tir = {"1L13 EWR"}},
	{"EWR 55G6", 0, "fixe", tir = {"55G6 EWR"}},
	{"EWR FPS", 0, "fixe", tir = {"FPS-117", "FPS-117 Dome"}},
	{"DOG EAR", 0, "mobile", tir = {"Dog Ear radar"}},
}
-- navires : ils gardent leur nom du jeu
local NAVIRES = {PIOTR = 102.6, Type_052C = 81, PERRY = 54, TICONDEROG = 54, USS_Arleigh_Burke_IIa = 54, MOSCOW = 40.5, Type_054A = 24.3, Type_052B = 16.2, CVN_71 = 13.5, CVN_72 = 13.5, CVN_73 = 13.5, CVN_74 = 13.5, CVN_75 = 13.5, Stennis = 13.5,
	LHA_Tarawa = 10.8, REZKY = 8.6, ALBATROS = 8.6, KUZNECOW = 6.5, CV_1143_5 = 6.5, NEUSTRASH = 6.5, La_Combattante_II = 2.2, MOLNIYA = 1.1}

local index, debuts = {}, {}
for _, z in ipairs(ZONES_SAM) do
	local function noter(noms, suite) for _, n in ipairs(noms or {}) do index[n:lower()] = {nom = z[1]..suite, famille = z[1], portee = z[2], nature = z[3]} end end
	noter(z.tir, "") noter(z.veille, " SR")
	for _, n in ipairs(z.debut or {}) do debuts[#debuts + 1] = {n:lower(), {nom = z[1], famille = z[1], portee = z[2], nature = z[3]}} end
end
for n, p in pairs(NAVIRES) do index[n:lower()] = {famille = n, portee = p, nature = "mer"} end
-- nom du jeu, entier -> {nom, famille, portee, nature} ; nil : inconnu. nom absent : garder celui du jeu.
function ZONE_SAM(nom)
	nom = tostring(nom or ""):gsub("%s*#%d+$", ""):lower()
	if index[nom] then return index[nom] end
	for _, d in ipairs(debuts) do if nom:sub(1, #d[1]) == d[1] then return d[2] end end
end
