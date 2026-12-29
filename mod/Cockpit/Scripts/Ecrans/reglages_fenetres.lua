-- Fenêtres des écrans avant : où elles sont et ce qu'elles montrent. Lu par Ecrans/fenetres.lua (dessin) et Systems/fenetres.lua (clics).
-- En pixels : 1360 x 1020 par écran. Grille de clic : 20 colonnes de 68, 17 rangées de 60 (mêmes nombres dans scripts/edm/ecran_clic.py et outils/generer_cockpit.mjs).
local F = {COLONNES = 20, RANGEES = 17, PAS_X = 68, PAS_Y = 60, FLECHE = 76}
F.REDUIT = 0.972 -- écrans 1 à 3 : le cadre cache 16 à 19 pixels sur chaque bord (mesuré sur le modèle), toute l'image est réduite autour du centre pour tenir dans l'ouverture
function F.vers_image(e, x, y) if e > 3 then return x, y end return (x - 680) / F.REDUIT + 680, (y - 510) / F.REDUIT + 510 end -- point de la dalle vers point du dessin
-- ce qu'une fenêtre peut montrer ; FEN_<écran>_<fenêtre> = numéro, 0 = la liste de choix
F.VUES = {"ENGINES", "FUEL", "ELECTRICAL", "HYDRAULICS", "CABIN", "FLT CONTROLS", "AIR DATA", "FLIGHT PLAN", "AIR PICTURE", "DEFENSE", "MAP"}
F.CARTE = 11 -- seulement dans une fenêtre haute : carte (Ecrans/navigation.lua, DEMI)
-- FEN_<écran> = disposition, 0 : écran entier. Pour chaque disposition : numéro de la fenêtre, x, y, largeur, hauteur, hauteur du titre ; titre : boutons toujours visibles dans le titre
local BAS_VOL = {{1, 0, 662, 680, 350, 58, titre = 2}, {2, 680, 662, 680, 350, 58, titre = 2}}
F.ECRANS = {
	[1] = {defaut = {9, 8, 11}, BAS_VOL, {{3, 680, 0, 680, 1020, 58, carte = true, titre = 1}}}, -- moitié-moitié : écran de vol en hauteur côté pilote, fenêtre de l'autre
	[2] = {defaut = {6}, {{1, 686, 569, 674, 443, 91, titre = 1}}},
	[3] = {defaut = {1, 2, 11}, BAS_VOL, {{3, 0, 0, 680, 1020, 58, carte = true, titre = 1}}},
	[4] = {defaut = {9, 8, 1, 2, 9, 8, 11, 8}, {{5, 990, 94, 370, 446, 86}, {6, 990, 540, 370, 480, 60}}, {{1, 0, 0, 680, 480, 60}, {2, 680, 0, 680, 480, 60}, {3, 0, 480, 680, 480, 60}, {4, 680, 480, 680, 480, 60}}, {{7, 0, 0, 680, 960, 60, carte = true}, {8, 680, 0, 680, 960, 60}}},
}
-- boutons du titre pendant le choix : nom, début et fin dans une fenêtre large ; une fenêtre étroite n'a que FULL et BACK
F.CHOIX = {{"BRT-", 0, 136}, {"BRT+", 136, 272}, {"FULL", 272, 476}, {"BACK", 476, 680}}
F.TITRE = {{"FULL", 80, 194}, {"SPLIT", 488, 600}} -- retour à l'écran entier, découpage suivant : les q.titre premiers, de part et d'autre du nom
function F.nombre(q) return q.carte and #F.VUES or #F.VUES - 1 end -- vues offertes par une fenêtre
function F.rangees(q) return math.ceil(F.nombre(q) / 2) end -- la liste est sur deux colonnes
F.CHOIX_ETROIT = {{"FULL", 0, 185}, {"BACK", 185, 370}}
function F.choix(l) return l < 600 and F.CHOIX_ETROIT or F.CHOIX end
-- boutons toujours là : écran, disposition (nil : toutes), page du bas (0 : carte, 1 : page système, nil : sans objet), geste, x, y, largeur, hauteur
F.BOUTONS = {}
local function b(e, d, p, geste, x, y, l, h) F.BOUTONS[#F.BOUTONS + 1] = {e = e, d = d, p = p, geste = geste, x = x, y = y, l = l, h = h} end
for _, e in ipairs({1, 3}) do b(e, 0, nil, "SPLIT", 6, 972, 124, 38) b(e, 0, nil, "1/2", 142, 972, 72, 38) b(e, 0, nil, "3D", 226, 972, 130, 38) b(e, 0, nil, "BRT-", 1096, 972, 124, 38) b(e, 0, nil, "BRT+", 1230, 972, 124, 38) end
for e, x in pairs({[1] = 0, [3] = 680}) do b(e, 2, nil, "FULL", x + 6, 972, 84, 38) b(e, 2, nil, "3D", x + 98, 972, 100, 38) b(e, 2, nil, "BRT-", x + 416, 972, 124, 38) b(e, 2, nil, "BRT+", x + 550, 972, 124, 38) end
b(2, 0, nil, "SPLIT", 1160, 586, 172, 34) b(2, nil, nil, "BRT-", 206, 794, 66, 34) b(2, nil, nil, "BRT+", 342, 794, 66, 34)
b(4, 0, 0, "SPLIT", 412, 14, 126, 64) b(4, 1, 0, "SPLIT", 412, 14, 62, 64) b(4, 1, 0, "FULL", 480, 14, 62, 64)
for d = 0, 1 do b(4, d, 0, "MENU", 276, 14, 126, 64) b(4, d, 0, "BRT-", 546, 14, 64, 64) b(4, d, 0, "BRT+", 616, 14, 64, 64) b(4, d, 0, "FOND", 6, 896, 192, 52) b(4, d, 0, "ZOOM -", 206, 896, 104, 52) b(4, d, 0, "ZOOM +", 318, 896, 104, 52) end -- FOND : dessiné par Ecrans/navigation.lua
for d = 2, 3 do b(4, d, 0, "MENU", 12, 961, 186, 44) b(4, d, 0, "SPLIT", 210, 961, 192, 44) b(4, d, 0, "FULL", 414, 961, 126, 44) b(4, d, 0, "BRT-", 1096, 961, 124, 44) b(4, d, 0, "BRT+", 1230, 961, 116, 44) end
b(4, nil, 1, "MAP", 890, 5, 124, 44) b(4, nil, 1, "MENU", 1026, 5, 124, 44)
F.MENU = {x = 170, y = 240, l = 340, h = 60, rangees = 9} -- choix des pages de l'écran du bas : trois colonnes de neuf
F.FOND = {y1 = 122, y2 = 184, y3 = 250, milieu = 130} -- fenêtre haute, à droite, hauteurs sous le titre : fond de carte, puis zoom - et + de part et d'autre de milieu (depuis le bord droit)
F.PORTEE = {x = 760, l = 220, h = 90} -- titre RANGE de la carte : portée suivante
dofile(LockOn_Options.script_path.."relief_carte.lua")
if not RELIEF_CARTE.vue_3d then for i = #F.BOUTONS, 1, -1 do if F.BOUTONS[i].geste == "3D" then table.remove(F.BOUTONS, i) end end end -- vue 3D coupée : pas de bouton 3D
F.PISTES, F.POINTS = 8, 8 -- lignes de AIR PICTURE et de FLIGHT PLAN
return F
