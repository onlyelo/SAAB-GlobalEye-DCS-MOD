-- Système CAMERA_TOILE : fait vivre la vraie caméra du jeu (Systems/camera_native.lua) et l'alimente avec la visée de la boule (Systems/boule.lua).
-- Elle dessine dans une toile vide (Ecrans/TOILE_CAMERA), lue par la page EO TURRET. Tourne sur chaque PC, d'après la visée partagée ; rien ici n'est envoyé aux autres (noms en MB_).
-- Elle n'est allumée que si une page la montre à la place du joueur, et s'éteint quelques secondes après : le reste du temps, elle ne coûte rien.
-- Tout appel passe par pcall. À la première erreur elle est abandonnée et le miroir reprend ; éteindre puis rallumer la tourelle (EO TURRET) la réessaie.
-- MB_CAM_NATIVE : voie de l'image prête à être montrée (1 TV, 3 et 4 infrarouge, 0 rien) ; MB_CAM_IR : infrarouge possible (1 chaud blanc seul, 2 les deux) ; MB_CAM_ETAT : voir ETATS ; MB_CAM_VIE : change à chaque pas.
local dt = 0.01
make_default_activity(dt)
dofile(LockOn_Options.script_path.."camera_boule.lua")
local ETATS = {absente = 1, coupee = 2, indisponible = 3, prete = 4, active = 5}
local VOIES = {"TV", nil, "IR_CHAUD_BLANC", "IR_CHAUD_NOIR"} -- LOW LIGHT reste au miroir
local GARDE, SONDE, STABLE, REPRISE = 3, 10, 0.3, 5 -- secondes : encore allumée après usage ; essai depuis LOW LIGHT ; active avant d'être montrée ; entre deux démarrages
local REFUS = 3 -- démarrages refusés de suite avant d'abandonner : chacun refait toutes les vérifications du module
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local dit = nil
local function noter(t) if t ~= dit then dit = t if log and log.write then log.write("GLOBALEYE", log.INFO, "caméra : "..t) end end end

local M, panne, tourne = nil, nil, false -- module ; erreur qui l'a fait abandonner ; démarrée
local garde, sonde, repos, active_t, perdue_t = 0, 0, 0, 0, 0
local voie, voie_t, vue, prouvee, marchait, vie = nil, 0, nil, false, false, 0
local sondee, ir, refus = false, 0, 0 -- infrarouge essayé depuis ce démarrage ; résultat (comme MB_CAM_IR) ; démarrages refusés de suite
do
	local bon, m = pcall(dofile, LockOn_Options.script_path.."Systems/camera_native.lua")
	if bon and type(m) == "table" then M = m else noter("module absent, image par miroir ("..tostring(m)..")") end
end
local function abandonner(pourquoi, arreter)
	panne, tourne = tostring(pourquoi), false
	if arreter and M then pcall(M.arreter) end
end
local function appel(f, ...)
	if not M or panne then return end
	local bon, a, b = pcall(M[f], ...)
	if bon then return a, b end
	abandonner(f.." : "..tostring(a), f ~= "arreter")
end
local function oublier() prouvee, sonde, active_t, perdue_t = false, 0, 0, 0 end

local function cycle()
	local marche, page, v = lire("TUR_MODE") > 1.5, lire("MB_IMAGE") > 0.5, math.max(1, math.min(4, lire("TUR_VOIE")))
	if marchait and not marche then panne, ir, refus, garde, repos = nil, 0, 0, 0, 0 oublier() end
	marchait = marche
	-- en LOW LIGHT elle ne sert pas : allumée seulement le temps de savoir si l'infrarouge est possible
	local sonder = v == 2 and not prouvee and sonde < SONDE
	local besoin = marche and page and (v ~= 2 or sonder)
	if besoin and sonder then sonde = sonde + dt end
	garde = besoin and GARDE or garde - dt
	repos = repos - dt
	if besoin and not tourne and repos <= 0 then
		tourne, voie, vue, sondee, repos, active_t, perdue_t = appel("demarrer", CAMERA_BOULE.toile) == true, nil, nil, false, REPRISE, 0, 0
		refus = tourne and 0 or refus + 1
		if refus >= REFUS and not panne then local _, r = appel("etat") abandonner("démarrage refusé : "..tostring(r)) end
	elseif tourne and garde <= 0 then appel("arreter") tourne = false end
	if tourne then
		appel("viser", lire("MB_CAM_AZ"), lire("MB_CAM_SITE"), lire("MB_CAM_ROULIS"))
		appel("champ", lire("MB_CHAMP"))
		-- le module n'accepte l'infrarouge qu'une fois active : départ en TV, puis chaque infrarouge est demandé une fois pour savoir ; l'image n'en change pas, la vraie voie suit aussitôt
		if not sondee and active_t >= STABLE then
			sondee, voie, ir = true, nil, appel("voie", VOIES[3]) ~= true and 0 or appel("voie", VOIES[4]) ~= true and 1 or 2
		end
		local w = v == 2 and (voie or 1) or v > 2 and (not sondee or ir == 0) and 1 or v == 4 and ir == 1 and 3 or v
		if w ~= voie then
			if appel("voie", VOIES[w]) == false and w > 2 then ir, w = 0, 1 appel("voie", "TV") end -- refusé après coup : on ne l'écrit pas
			voie, voie_t = w, 0.05
		end
	end
	appel("pas", dt)
	local etat, raison = appel("etat")
	if voie_t > 0 then voie_t = voie_t - dt elseif voie and (v < 3 or sondee) then vue = voie end -- infrarouge demandé : pas d'éclair en couleurs avant lui
	if tourne and etat == "active" then active_t, perdue_t = active_t + dt, 0 else active_t, perdue_t = 0, tourne and perdue_t + dt or 0 end
	if sondee and active_t >= STABLE then prouvee = true elseif perdue_t > 2 or etat == "indisponible" or etat == "absente" or panne then prouvee = false end
	P.MB_CAM_NATIVE:set(not panne and active_t >= STABLE and vue or 0)
	P.MB_CAM_IR:set(prouvee and ir or 0)
	P.MB_CAM_ETAT:set(panne and ETATS.indisponible or ETATS[etat] or M and ETATS.indisponible or ETATS.absente)
	if M then noter(panne and "abandonnée, image par miroir ("..panne..")" or tostring(etat)..(raison and raison ~= "" and " ("..tostring(raison)..")" or "")) end
end
function update()
	vie = (vie + 1) % 1000
	P.MB_CAM_VIE:set(vie)
	local bon, e = pcall(cycle)
	if bon then return end
	abandonner(e, true) oublier()
	P.MB_CAM_NATIVE:set(0) P.MB_CAM_IR:set(0) P.MB_CAM_ETAT:set(ETATS.indisponible)
	noter("abandonnée, image par miroir ("..tostring(e)..")")
end
function post_initialize() end
need_to_be_closed = false
