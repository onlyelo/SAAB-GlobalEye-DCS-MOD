-- Panne vue en jeu (0.3.6, puis place arrière le 01/01/2027) : un script pose "305", DCS en fait le nombre 305, et l'écran qui l'écrit avec %s fait planter le jeu.
-- outils/textes_ecran.txt : toutes les valeurs écrites avec %s, liste refaite par outils/essai_dcs.lua. Chaque essai appelle ce contrôle à chaque valeur posée ; la première faute arrête l'essai.
local liste = {}
local f = io.open("outils/textes_ecran.txt")
if f then for l in f:lines() do liste[l] = true end f:close() end
return function(nom, v)
	local nombre = type(v) == "number" or type(v) == "string" and (tonumber(v) or v:match("^(.+) %-$") and tonumber(v:match("^(.+) %-$")))
	if liste[nom] and (nombre or v == "" or v == nil) then print("FAUTE : "..nom.." = "..tostring(v).." est ecrit avec %s, le jeu planterait") print(debug.traceback()) os.exit(1) end
end
