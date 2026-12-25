-- la déclaration de l'avion se charge-t-elle avec seulement ce que le jeu fournit ?
_=function(x)return x end
FOURNIES={makeAirplaneCanopyGeometry=true,makeHelicopterCanopyGeometry=true,aircraft_task=true,add_aircraft=true,verbose_to_dmg_properties=true}
local D={} setmetatable(D,{__index=_G})
local f=loadfile("G:/DCS World/Scripts/Aircrafts/_Common/Damage.lua") setfenv(f,D) pcall(f)
local E={verbose_to_dmg_properties=D.verbose_to_dmg_properties} local inconnus={}
setmetatable(E,{__index=function(t,k) if _G[k]~=nil then return _G[k] end inconnus[k]=true
 return setmetatable({},{__index=function()return 0 end,__call=function(_,a) if not FOURNIES[k] then error("fonction que le jeu ne fournit pas : "..k, 2) end return a end}) end})
E.damage_cells=false
E.add_aircraft=function(a) print("avion",a.Name,#a.crew_members,"cellules",(function()local n=0 for _ in pairs(a.Damage) do n=n+1 end return n end)(),a.Damage.cell_indices and a.Damage.cell_indices.Line_MAIN) end
local g=assert(loadfile("mod/GlobalEye_FR.lua")) setfenv(g,E) local ok,err=pcall(g) print(ok and "declaration ok" or "FAUTE "..tostring(err)) if not ok then os.exit(1) end
for k in pairs(inconnus) do io.write(k," ") end print()
