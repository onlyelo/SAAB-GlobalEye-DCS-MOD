-- Essai hors jeu des effets sur la vue (Systems/vue.lua) : "/g/DCS World/bin/luae.exe" outils/essai_vue.lua
LockOn_Options = {script_path = "mod/Cockpit/Scripts/"}
local P, fautes, n = {}, 0, 0
function get_param_handle(k) P[k] = P[k] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[k] end
local function mettre(k, v) get_param_handle(k):set(v) end
local function voir(titre, bon, ...) n = n + 1 if not bon then fautes = fautes + 1 print("FAUTE "..titre, ...) end end
local pas = dofile("mod/Cockpit/Scripts/Systems/vue.lua")
local flash, avant, plus
local function jouer(nz, hyp, s, place) mettre("S_NZ", nz) mettre("S_HYPOXIE", hyp) flash, avant, plus = 0, 0, 0
	for i = 1, s / 0.02 do pas(0.02, place or 0) local q = P.MB_SAUT.v if q > 0 and avant == 0 then flash = flash + 1 end avant = q plus = math.max(plus, q)
		for _, k in ipairs({"TROUBLE", "BORD", "NOIR"}) do local v = P["MB_VUE_"..k].v if v ~= v or v < 0 or v > 1 then voir("borne "..k, false, v) end end end end
local function v(k) return P["MB_VUE_"..k].v end
jouer(1, 0, 5) voir("1 G : rien", v("TROUBLE") + v("BORD") + v("NOIR") + plus == 0)
jouer(1.6, 0, 5) voir("virage à 1,6 G : rien", v("TROUBLE") + v("BORD") + v("NOIR") + plus == 0)
jouer(2.1, 0, 5) voir("2,1 G : un peu trouble", v("TROUBLE") > 0.1 and v("TROUBLE") < 0.35 and plus == 0, v("TROUBLE"), plus)
jouer(2.6, 0, 20) voir("2,6 G : trouble, écrans qui sautent", v("TROUBLE") > 0.4 and v("NOIR") == 0 and flash >= 8 and flash <= 40, v("TROUBLE"), v("BORD"), flash)
jouer(5, 0, 10) voir("5 G : presque noir", v("NOIR") > 0.5 and v("BORD") > 0.9, v("NOIR"), v("BORD")) voir("jamais plus de deux sauts par seconde", flash <= 20, flash)
jouer(1, 0, 12) voir("retour au calme", v("TROUBLE") < 0.02 and v("NOIR") < 0.02 and P.MB_SAUT.v == 0, v("TROUBLE"), v("NOIR"))
local t0 = 0 for i, h in ipairs({0.1, 0.3, 0.6, 0.95}) do jouer(1, h, 8) voir("hypoxie "..h.." : de pire en pire", v("BORD") + v("NOIR") + v("TROUBLE") > t0, v("TROUBLE"), v("BORD"), v("NOIR")) t0 = v("BORD") + v("NOIR") + v("TROUBLE") print(string.format("hypoxie %.2f : trouble %.2f bords %.2f noir %.2f", h, v("TROUBLE"), v("BORD"), v("NOIR"))) end
mettre("CDE_OP1_OXYGENE", 0.1) jouer(1, 0.95, 30, 2) voir("opérateur à 100 % d'oxygène : voit clair", v("TROUBLE") < 0.02, v("TROUBLE"))
jouer(1, 0.95, 30, 3) voir("opérateur sans : non", v("NOIR") > 0.5)
print(n.." essais, "..fautes.." faute(s)")
