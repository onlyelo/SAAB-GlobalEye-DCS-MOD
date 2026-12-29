-- Boutons des écrans arrière. Une seule liste, dessinée par Ecrans/operateur.lua et lue par les clics (Systems/ecran_clic.lua) : ce qui se voit est exactement ce qui répond.
-- Tout est posé sur la grille des zones de clic : 30 colonnes et 34 rangées, comptées depuis 0 (OP.CASE x OP.zone pixels).
-- Groupe : si = conditions de tout le groupe ; zone = {colonne, rangée, colonnes, rangées} : un clic à côté d'un bouton n'y fait rien. Les derniers groupes sont dessinés par-dessus les premiers.
-- Condition : {paramètre, mini, maxi}. Paramètre : "E:X" = EOPi_X, "O:X" = OPSi_X, "C:X" = CDE_OPi_X, "P" = page du poste, "N" = numéro du poste, sinon nom entier.
-- Bouton : c, r, l, h = place ; fait = {geste, …} (table FAIRE de Systems/ecran_clic.lua) ; t = texte ; e = {paramètre, {{texte, couleur, mini, maxi}, …}} ou v = {format, paramètre, couleur} = état écrit dessous ;
--   s = deuxième ligne fixe ; on = condition : choisi, bleu vif ; gris = condition : sans effet pour l'instant ; feu = {{paramètre, mini, maxi, couleur, texte}, …} : bouton entier coloré ; coul = couleur du texte ; muet = pas de dessin (lignes des listes).
local G = {}
local function groupe(si, zone) local g = {si = si, zone = zone, boutons = {}} G[#G + 1] = g return function(c, r, l, h, t, fait, plus) local b = plus or {} b.c, b.r, b.l, b.h, b.t, b.fait = c, r, l, h, t, fait g.boutons[#g.boutons + 1] = b return b end end
local function bas(p, k) return {p, k - 0.5, k + 0.5} end
local ALLUME = {{"OFF", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}}
local PAGE = {"P", 0.5, 5.5}
-- états écrits sur les boutons
local E_RADAR = {"ORD_RADAR_MODE", {{"AIR", "cyan", 0.5, 1.5}, {"SURF", "cyan", 1.5, 2.5}, {"MIXED", "cyan", 2.5, 3.5}}}
local E_VOIE = {"MB_CAM_IMAGE", {{"OFF", "gris", -0.5, 0.5}, {"DAY TV", "cyan", 0.5, 1.5}, {"IR WHITE", "cyan", 1.5, 2.5}, {"IR BLACK", "cyan", 2.5, 3.5}}}
local E_COTE = {"O:DCLT", {{"ALL", "gris", -0.5, 0.5}, {"LEFT", "ambre", 0.5, 1.5}, {"RIGHT", "ambre", 1.5, 2.5}}}
local E_FOND = {"O:FOND", {{"OFF", "gris", -0.5, 0.5}, {"DIM", "vert", 0.5, 1.5}, {"HIGH", "vert", 1.5, 2.5}}}
local E_SURF = {"O:SURF", {{"MIX", "vert", 0.5, 1.5}, {"SEA", "ambre", 1.5, 2.5}, {"GROUND", "ambre", 2.5, 3.5}}}
local E_CM = {"CM_MODE", {{"OFF", "gris", -0.5, 0.5}, {"MAN", "blanc", 0.5, 1.5}, {"SEMI", "cyan", 1.5, 2.5}, {"AUTO", "vert", 2.5, 3.5}}}
local E_SOL = {"EOP_SOLVUE", {{"RBM", "cyan", 0.5, 1.5}, {"GMT", "cyan", 1.5, 2.5}, {"HRM", "cyan", 2.5, 3.5}, {"IMAGE", "vert", 3.5, 4.5}}}
local E_LARGE = {"ORD_SOL_W", {{"FULL", "cyan", 0.5, 1.5}, {"HALF", "cyan", 1.5, 2.5}, {"QTR", "cyan", 2.5, 3.5}}}
local E_AXE = {"ORD_SOL_AXE", {{"NOSE", "cyan", 0.5, 1.5}, {"LEFT", "ambre", 1.5, 2.5}, {"RIGHT", "ambre", 2.5, 3.5}}}
local E_CAM = {"E:CAMS", {{"NOT YOURS", "gris", 0.5, 1.5}, {"YOURS", "vert", 1.5, 2.5}, {"ASKED", "ambre", 2.5, 3.5}}}
local F_ARME = {{"LAS_ETAT", 0.5, 4.5, "ambre", "LASER ARMED"}}
local F_TIR = {{"LAS_ETAT", 1.5, 4.5, "rouge", "LASER STOP"}}
local F_GEL = {{"ORD_SOL_FRZ", 0.5, 1.5, "ambre", "FROZEN"}}
local SANS_PISTE = {"E:D", -0.5, 0.5}
local PAS_CM = OP.poste_cm -- les autres postes ne commandent pas les contre-mesures : boutons gris

-- ---------------------------------------------------------------- menu ACTIONS : catégories, dans l'ordre de la table ACTIONS (Systems/operateurs.lua)
-- nom (celui de l'aide), texte du bouton, puis le reste d'un bouton
OP.categories = {
	{"TRACK", {"INTERROGATE IFF", "IFF", {gris = SANS_PISTE}}, {"SET FRIEND", "FRIEND", {coul = "bleu", gris = SANS_PISTE}}, {"SET HOSTILE", "HOSTILE", {coul = "rouge", gris = SANS_PISTE}}, {"SET NEUTRAL", "NEUTRAL", {coul = "vert", gris = SANS_PISTE}},
		{"SET UNKNOWN", "UNKNOWN", {coul = "jaune", gris = SANS_PISTE}}, {"NAME TRACK", "NAME", {gris = SANS_PISTE}}, {"IFF SECTOR", "IFF SECTOR"}, {"IFF AUTO ON / OFF", "IFF AUTO", {e = {"ORD_IFF_COUPE", {{"ON", "vert", -0.5, 0.5}, {"OFF", "gris", 0.5, 1.5}}}}},
		{"MARK / UNMARK", "MARK POINT"}, {"CLEAR ALL MARKS", "CLEAR MARKS"}, {"SET BULLSEYE", "SET BULLSEYE"}, {"MISSION BULLSEYE", "MISSION BULL"}},
	{"RADAR", {"RADAR MODE", "RADAR", {e = E_RADAR}}, {"RADAR SCREEN", "GROUND RADAR"}, {"RADAR MAP MODE", "MAP MODE", {e = E_SOL}}, {"RADAR IMAGE", "FINE IMAGE"},
		{"RADAR SCAN WIDTH", "SCAN WIDTH", {e = E_LARGE}}, {"RADAR FREEZE", "FREEZE", {feu = F_GEL}}, {"IMAGE SIZE SMALLER", "IMAGE SIZE -"}, {"IMAGE SIZE LARGER", "IMAGE SIZE +"},
		{"DECLUTTER SIDE", "SIDE", {e = E_COTE}}, {"NOSE UP / SIDE UP", "NOSE / SIDE UP"}, {"SURF MIX / SEA / GND", "SURFACE", {e = E_SURF}}, {"MAP BACKGROUND", "MAP", {e = E_FOND}}},
	{"CAMERA", {"SLAVE TURRET", "FOLLOW TRACK", {gris = SANS_PISTE}}, {"RELEASE TURRET", "RELEASE"}, {"ZOOM OUT", "ZOOM -"}, {"ZOOM IN", "ZOOM +"}, {"TURRET LEFT", "LEFT"}, {"TURRET RIGHT", "RIGHT"}, {"TURRET UP", "UP"}, {"TURRET DOWN", "DOWN"},
		{"NEXT SENSOR", "SENSOR", {e = E_VOIE}}, {"TAKE / GIVE CAMERA", "CAMERA", {e = E_CAM}}, {"CAMERA TO WAYPOINT", "TO WAYPOINT"}, {"CAMERA TO MARK", "TO MARK"}},
	{"IMAGE", {"CONTRAST DOWN", "CONTRAST -"}, {"CONTRAST UP", "CONTRAST +"}, {"BRIGHTNESS DOWN", "BRIGHT -"}, {"BRIGHTNESS UP", "BRIGHT +"}, {"PICTURE IN PICTURE", "SECOND PICTURE", {e = {"TUR_PIP", ALLUME}}}, {"SWAP PICTURES", "SWAP WHITE / BLACK"},
		{"CAMERA ON RADAR", "CAMERA ON RADAR"}, {"CAMERA WIDTH", "CAMERA WIDTH"}, {"CAMERA BY HAND", "CAMERA BY HAND"}},
	{"LASER", {"LASER ARM / SAFE", "LASER ARM", {feu = F_ARME}}, {"LASER FIRE / STOP", "LASER FIRE", {feu = F_TIR, gris = {"ORD_LAS_ARME", -0.5, 0.5}}}, {"LASER CODE DOWN", "CODE -", {v = {"%.0f", "ORD_LAS_CODE", "cyan"}}}, {"LASER CODE UP", "CODE +", {v = {"%.0f", "ORD_LAS_CODE", "cyan"}}}},
	{"DEFENCE", {"CM: RELEASE / CONF", "RELEASE"}, {"CM: NEXT MODE", "MODE", {e = E_CM}}, {"CM: NEXT PROGRAM", "PROGRAM", {v = {"%s", "CM_PROG_NOM", "cyan"}}}, {"CM: JAMMER ON / OFF", "JAMMER", {e = {"CM_BROUILLEUR", ALLUME}}}, {"CM: ONE FLARE", "ONE FLARE"}, {"CM: ONE CHAFF", "ONE CHAFF"}},
}
OP.actions = {}
for k, q in ipairs(OP.categories) do q.debut = #OP.actions + 1 for n = 2, #q do OP.actions[#OP.actions + 1] = q[n][1] end q.fin = #OP.actions end
OP.action = {} for n, t in ipairs(OP.actions) do OP.action[t] = n end -- numéro d'une action d'après son nom

-- ---------------------------------------------------------------- haut de l'écran
do
	local b = groupe({PAGE}, {0, 0, 30, 2})
	b(2, 0, 1, 2, "-", {"regler", "LUM_ECRAN", -0.1}) b(4, 0, 1, 2, "+", {"regler", "LUM_ECRAN", 0.1})
	for k, t in ipairs({"AIR", "SURF", "ESM", "EO", "L16"}) do b(3 + 2 * k, 0, 2, 2, t, {"page", k}, {on = bas("P", k)}) end
	b = groupe({bas("P", 2)}) b(15, 0, 3, 2, "SHOW", {"direct", 65}, {e = E_SURF})
end
-- ---------------------------------------------------------------- autour de la carte
do
	local b = groupe({bas("E:CARTE", 1)})
	b(0, 5, 2, 2, "RANGE", {"direct", 2}, {s = "-", grand = 34}) b(2, 5, 2, 2, "RANGE", {"direct", 1}, {s = "+", grand = 34})
	b(15, 2, 3, 2, "RADAR", {"direct", 17}, {e = {"E:RAD", {{"OFF", "ambre", -0.5, 0.5}, {"AIR", "cyan", 0.5, 1.5}, {"SURF", "cyan", 1.5, 2.5}, {"MIXED", "cyan", 2.5, 3.5}}}})
	b(0, 22, 2, 2, "CHART", {"direct", 33}, {e = E_FOND}) b(16, 22, 2, 2, "SIDE", {"direct", 29}, {e = E_COTE})
	b = groupe({bas("E:CARTE", 1), {"EOP_DZ_N", 0.5, 999}}) b(0, 24, 3, 2, "ZONES", {"zones"}, {e = {"O:DZ", {{"ON", "vert", -0.5, 0.5}, {"OFF", "gris", 0.5, 1.5}}}})
	b = groupe({bas("E:CARTE", 1), bas("P", 2)}) b(0, 7, 3, 2, "GROUND", {"action", "RADAR SCREEN"}, {s = "RADAR"})
end
-- ---------------------------------------------------------------- piste choisie, ou contre-mesures
do
	groupe({bas("E:DROITE", 1)}, {18, 2, 12, 10})
	local b = groupe({bas("E:DROITE", 1), {"E:D", 0.5, 4.5}}) b(22, 2, 2, 2, "NAME", {"nom"})
	for k, q in ipairs({{"IFF", 5}, {"FRIEND", 6, "bleu"}, {"HOSTILE", 7, "rouge"}, {"NEUT", 8, "vert"}, {"UNK", 9, "jaune"}, {"CAM", 10}}) do b(16 + 2 * k, 10, 2, 2, q[1], {"direct", q[2]}, {coul = q[3]}) end
	b = groupe({bas("E:DROITE", 2)}, {18, 2, 12, 10})
	for k, q in ipairs({{"RELEASE", 66}, {"FLARE", 67}, {"CHAFF", 68}, {"MODE", 69, {e = E_CM}}, {"PROG", 70, {v = {"%s", "CM_PROG_NOM", "cyan"}}}, {"JAM", 71, {e = {"CM_BROUILLEUR", ALLUME}}}}) do local plus = q[3] or {} plus.gris_sauf = PAS_CM b(16 + 2 * k, 10, 2, 2, q[1], {"direct", q[2]}, plus) end
end
-- ---------------------------------------------------------------- onglets de la colonne de droite
local ONGLETS = {{"LIST", "RAD_DATA", {"O:MENU", 1.5, 3.5}}, {"ACTIONS", "RAD_MENU", bas("O:MENU", 4)}, {"RADIO", "RAD_COM", bas("O:MENU", 1)}, {"STATION", "station", bas("O:MENU", 6)}}
local function onglets(b, c, r, l) for k, q in ipairs(ONGLETS) do b(c + (k - 1) * l, r, l, 2, l < 3 and ({"LIST", "ACT", "RADIO", "STN"})[k] or q[1], {"menu", q[2]}, {on = q[3]}) end end
-- liste
do
	local si = {bas("E:LARGE", 0), {"O:MENU", 1.5, 3.5}}
	local b = groupe(si, {18, 12, 12, 17}) onglets(b, 18, 12, 3)
	for r = 1, OP.lignes do groupe({si[1], si[2], {"E:L"..r, 0.5, 4.5}})(18, 12 + 2 * r, 12, 2, nil, {"ligne", r}, {muet = true}) end
	b = groupe({si[1], si[2], bas("E:BR", 0)}) b(18, 27, 4, 2, "PREVIOUS", {"direct", 4}) b(22, 27, 4, 2, "NEXT", {"direct", 3})
	groupe({si[1], si[2], bas("E:BR", 0), bas("E:DROITE", 1)})(26, 27, 4, 2, "DESELECT", {"aucune"}, {gris = SANS_PISTE})
	groupe({si[1], si[2], bas("E:BR", 0), bas("E:DROITE", 2)})(26, 27, 4, 2, "ITS TRACK", {"sa_piste"})
	groupe({si[1], si[2], bas("E:BR", 1)})(26, 27, 4, 2, "CLEAR BRAA", {"braa"})
end
-- ---------------------------------------------------------------- page de la caméra : colonne étroite
local function etroite(b, r) b(22, r, 2, 2, "NAME", {"nom"}, {gris = SANS_PISTE}) b(24, r, 2, 2, "MARK", {"direct", 31}) b(26, r, 2, 2, "TO", {"direct", 54}, {s = "MARK"}) b(28, r, 2, 2, "TO", {"direct", 53}, {s = "WPT"}) end
do
	local b = groupe({bas("P", 4)}, {21, 2, 9, 27})
	b(22, 2, 4, 2, "LASER ARM", {"direct", 39}, {feu = F_ARME}) b(26, 2, 4, 2, "LASER FIRE", {"direct", 40}, {feu = F_TIR, gris = {"ORD_LAS_ARME", -0.5, 0.5}})
	b(22, 8, 4, 2, "SENSOR", {"action", "NEXT SENSOR"}, {e = E_VOIE}) b(26, 8, 4, 2, "FOLLOW TRACK", {"direct", 10}, {feu = {{"TUR_MODE", 2.5, 3.5, "vert", "RELEASE"}}})
	b(22, 10, 2, 2, "ZOOM -", {"direct", 12}) b(24, 10, 2, 2, "ZOOM +", {"direct", 11}) b(26, 10, 2, 2, "PIP", {"action", "PICTURE IN PICTURE"}, {e = {"TUR_PIP", ALLUME}}) b(28, 10, 2, 2, "SWAP", {"action", "SWAP PICTURES"}, {gris = {"MB_CAM_IMAGE", -0.5, 1.5}})
	b(22, 12, 2, 2, "CONT -", {"direct", 24}, {v = {"%.1f", "TUR_CONTRASTE", "vert"}}) b(24, 12, 2, 2, "CONT +", {"direct", 23}, {v = {"%.1f", "TUR_CONTRASTE", "vert"}}) b(26, 12, 2, 2, "BRT -", {"direct", 26}, {v = {"%+.1f", "TUR_LUM", "vert"}}) b(28, 12, 2, 2, "BRT +", {"direct", 25}, {v = {"%+.1f", "TUR_LUM", "vert"}})
	onglets(b, 22, 14, 2) etroite(b, 16)
	for r = 1, OP.lignes_etroites do groupe({bas("P", 4), {"E:L"..r, 0.5, 4.5}})(22, 19 + r, 8, 1, nil, {"ligne", r}, {muet = true}) end
end
-- ---------------------------------------------------------------- écran du radar du sol : colonne étroite, sous la caméra
do
	local b = groupe({bas("E:IMAGE", 1)}, {22, 2, 8, 30})
	groupe({bas("E:IMAGE", 1), bas("E:CAM", 0)})(22, 2, 8, 12, nil, {"direct", 34}, {muet = true}) -- cadre vide de la caméra : la montrer
	b = groupe({bas("E:IMAGE", 1), {"E:CAM", -0.5, 1.5}})
	b(22, 14, 2, 2, "MODE", {"direct", 27}, {e = E_SOL}) b(24, 14, 2, 2, "IMAGE", {"direct", 28}) b(26, 14, 2, 2, "RANGE", {"direct", 2}, {s = "-", grand = 34}) b(28, 14, 2, 2, "RANGE", {"direct", 1}, {s = "+", grand = 34})
	b(22, 16, 2, 2, "LOOK", {"direct", 29}, {e = E_AXE}) b(24, 16, 2, 2, "WIDTH", {"action", "RADAR SCAN WIDTH"}, {e = E_LARGE}) b(26, 16, 2, 2, "FREEZE", {"direct", 32}, {feu = F_GEL}) b(28, 16, 2, 2, "EXIT", {"action", "RADAR SCREEN"}, {coul = "ambre"})
	b = groupe({bas("E:IMAGE", 1), bas("E:CAM", 2)}, {18, 2, 12, 18}) b(18, 18, 4, 2, "ZOOM -", {"direct", 12}) b(22, 18, 4, 2, "ZOOM +", {"direct", 11}) b(26, 18, 4, 2, "CURSOR BACK", {"direct", 36}, {coul = "ambre"})
	onglets(groupe({bas("E:IMAGE", 1), {"E:CAM", -0.5, 1.5}}), 22, 18, 2) etroite(groupe({bas("E:IMAGE", 1)}), 20)
	for r = 1, OP.lignes_etroites do groupe({bas("E:IMAGE", 1), {"E:L"..r, 0.5, 4.5}})(22, 23 + r, 8, 1, nil, {"ligne", r}, {muet = true}) end
end
-- ---------------------------------------------------------------- bas de l'écran : casque et interphone
do
	local b = groupe({PAGE, bas("E:IMAGE", 0)}, {0, 29, 30, 3})
	for k, q in ipairs(OP.ecoutes) do b(2 * k - 2, 30, 2, 2, q[2], {"bascule", q[1]}, {feu = {{"C:"..q[1], 0.5, 1.5, "vert", q[2]}}, coul = "gris"}) end
	b = groupe({PAGE}, {0, 32, 30, 2})
	for k, q in ipairs({{"STBY", "AUD_VEILLE"}, {"LISTEN", "AUD_ECOUTE"}, {"TRANSMIT", "AUD_EMISSION"}}) do b(3 * k - 3, 32, 3, 2, q[1], {"geste", q[2], 1}, {on = bas("E:MODE", k), feu = k == 3 and {{"E:MODE", 2.5, 3.5, "ambre", "TRANSMIT"}} or nil}) end
	for k, q in ipairs({{"AFT", 9, 2}, {"COCKPIT", 11, 3}, {"ALL", 14, 2}, {"OFF", 16, 2}}) do b(q[2], 32, q[3], 2, "ICOM", {"geste", "INT_L"..k, 1}, {s = q[1], on = bas("E:LIGNE", k)}) end
	b(18, 32, 3, 2, "CALL", {"appel"}, {feu = {{"APPEL_POSTE", 0.5, 1.5, "ambre", "ANSWER"}, {"APPEL_OP{N}", 0.5, 1.5, "ambre", "CALLING"}}})
	b(21, 32, 4, 2, "CAMERA", {"direct", 37}, {e = {"E:CAMS", {{"TAKE", "gris", 0.5, 1.5}, {"YOURS", "vert", 1.5, 2.5}, {"ASKED", "ambre", 2.5, 3.5}}}})
	b(25, 32, 5, 2, "OXYGEN", {"oxygene"}, {e = {"E:OXY", {{"NORMAL", "vert", -0.5, 0.5}, {"100 PERCENT", "cyan", 0.5, 1.5}, {"EMERGENCY", "ambre", 1.5, 2.5}}}, feu = {{"E:MASQUE", 0.5, 1.5, "rouge", "USE MASK"}}})
end
-- ---------------------------------------------------------------- menus, à la place de la liste ou par-dessus la caméra et le radar
local MENU = {18, 12, 12, 17}
do -- ACTIONS
	local b = groupe({PAGE, bas("O:MENU", 4)}, MENU) onglets(b, 18, 12, 3)
	for k, q in ipairs(OP.categories) do b(16 + 2 * k, 14, 2, 2, q[1] == "DEFENCE" and "CM" or q[1], {"categorie", k}, {on = {"O:ACTION", q.debut - 0.5, q.fin + 0.5}}) end
	for _, q in ipairs(OP.categories) do
		b = groupe({PAGE, bas("O:MENU", 4), {"O:ACTION", q.debut - 0.5, q.fin + 0.5}})
		for n = 2, #q do local k, plus = q.debut + n - 2, {} for a, x in pairs(q[n][3] or {}) do plus[a] = x end
			plus.on = bas("O:ACTION", k) if q[1] == "DEFENCE" then plus.gris_sauf = PAS_CM end
			b(18 + (n - 2) % 2 * 6, 17 + math.floor((n - 2) / 2) * 2, 6, 2, q[n][2], {"action", q[n][1]}, plus)
		end
	end
end
local function molette(b, c, r, nom, titre, lu, coul) -- moins, valeur, plus : deux colonnes chacun
	b(c, r, 2, 2, "-", {"regler", nom, -0.1}) b(c + 4, r, 2, 2, "+", {"regler", nom, 0.1})
	b(c + 2, r, 2, 2, titre, nil, {v = {"%.0f", lu, coul or "vert"}, plat = true})
end
do -- RADIO
	local b = groupe({PAGE, bas("O:MENU", 1)}, MENU) onglets(b, 18, 12, 3)
	for k, q in ipairs(OP.radios) do
		local c, r = 18 + (k - 1) % 2 * 6, 14 + math.floor((k - 1) / 2) * 3
		b(c, r, 6, 1, q[2], {"radio", k}, {on = bas("O:RADIO", k), cote = q[3] and {"%.3f", q[3], "vert"}})
		b(c, r + 1, 3, 2, "LISTEN", {"bascule", q[1]}, {feu = {{"C:"..q[1], 0.5, 1.5, "vert", "LISTEN"}}})
		b(c + 3, r + 1, 3, 2, "TALK", {"emettre", k}, {feu = {{"O:EMIS", k - 0.5, k + 0.5, "ambre", "TALK"}}})
	end
	molette(b, 18, 27, "RAD_VOL", "VOLUME", "E:VOL1") molette(b, 24, 27, "RAD_SQL", "SQUELCH", "E:VOL2")
end
do -- STATION : casque, lampes, chrono, oxygène
	local b = groupe({PAGE, bas("O:MENU", 6)}, MENU) onglets(b, 18, 12, 3)
	for k, q in ipairs({{"AUD_VOL", "HEADSET", 3}, {"AUD_SQL", "SQUELCH", 4}, {"INT_VOL", "ICOM", 5}, {"INT_MICRO", "MIC", 6}, {"INT_SONNERIE", "RINGER", 7}, {"HAUT_VOL", "JACKS", 8}}) do molette(b, 18 + (k - 1) % 2 * 6, 14 + math.floor((k - 1) / 2) * 2, q[1], q[2], "E:VOL"..q[3]) end
	for k, q in ipairs(OP.lumieres) do molette(b, 18 + (k - 1) % 2 * 6, 20 + math.floor((k - 1) / 2) * 2, q[1], q[2], "E:LUM"..k, "jaune") end
	b(18, 24, 3, 2, "TABLE LAMP", {"bascule", "AUD_LAMPE"}, {e = {"C:AUD_LAMPE", ALLUME}}) b(21, 24, 3, 2, "LAMP TEST", {"bascule", "AUD_ESSAI"}, {on = bas("C:AUD_ESSAI", 1)})
	b(24, 24, 3, 2, "CHRONO", {"coup", "CHRONO"}, {v = {"%.0f S", "CHRONO_OP{N}", "cyan"}}) b(27, 24, 3, 2, "RESET", {"coup", "CHRONO_RAZ"})
	for k, q in ipairs({{"NORMAL", 0}, {"100", 0.1}, {"EMERG", 0.2}}) do b(16 + 2 * k, 27, 2, 2, "OXYGEN", {"geste", "OXYGENE", q[2]}, {s = q[1], on = bas("E:OXY", k - 1)}) end
	b(24, 27, 6, 2, "GENERAL ALERT", {"alerte"}, {coul = "rouge", feu = {{"C:AUD_ALERTE", 0.5, 1.5, "rouge", "ALERT ON - STOP"}}})
end
do -- NAME : clavier
	local b = groupe({PAGE, bas("O:MENU", 5)}, MENU) onglets(b, 18, 12, 3)
	for r, t in ipairs(OP.lettres) do for k = 1, #t do b(16 + 2 * k, 13 + 2 * r, 2, 2, t:sub(k, k), {"lettre", t:sub(k, k)}, {grand = 30}) end end
	for k, t in ipairs(OP.touches_nom) do b(15 + 3 * k, 27, 3, 2, t, {"touche_nom", t}, {on = t == "SAVE" and PAGE or nil}) end
end
OP.groupes = G
-- nom complet d'un paramètre, pour le poste i
function OP.parametre(i, q)
	local s, n = q:match("^(%u):(.+)$")
	if s then return (s == "E" and "EOP"..i or s == "O" and "OPS"..i or "CDE_OP"..i).."_"..n end
	return q == "P" and "PAGE_OP"..i or (q:gsub("{N}", tostring(i)))
end
function OP.place(b) -- bords d'un bouton, en pixels : dans la partie de l'écran que le cadre ne cache pas
	local x1, x2, y1, y2 = b.c * OP.CASE + 2, (b.c + b.l) * OP.CASE - 2, b.r * OP.zone + 2, (b.r + b.h) * OP.zone - 2
	return math.max(x1, 24), math.max(y1, 6), math.min(x2, 1338), math.min(y2, 887)
end
