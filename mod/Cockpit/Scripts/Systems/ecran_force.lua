-- Autoprotection affichée d'office quand on est verrouillé ou visé (CM_ECRAN, CM_ECRAN_N : Systems/contre_mesures.lua).
-- Rend une fonction à appeler à chaque pas. L'équipage garde la main : s'il change de page, on ne la lui reprend qu'à la menace suivante ; la page d'avant revient toute seule à la fin.
local montre, numero = get_param_handle("CM_ECRAN"), get_param_handle("CM_ECRAN_N")
return function(lire_page, mettre_page, cible)
	local avant, vu
	return function()
		local oui, n, page = (tonumber(montre:get()) or 0) > 0.5, tonumber(numero:get()) or 0, lire_page()
		vu = vu or n
		if page ~= cible then avant = nil end -- quelqu'un est parti ailleurs : on n'y revient pas
		if oui and n ~= vu and page ~= cible then avant = page mettre_page(cible)
		elseif not oui and avant then mettre_page(avant) avant = nil end
		vu = n
	end
end
