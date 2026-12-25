// Tous les systèmes de l'avion : rôle, méthode dans DCS, étape. dev = système déjà déclaré dans mod/Cockpit/Scripts/devices.lua (il reçoit ses boutons, son calcul reste à écrire).
export const ETAPES=['','Navigation','Vol','Énergie et cellule','Capteurs','Liaisons'];
export const SYSTEMES=[
{g:'Vol et navigation',l:[
 ['Centrales air et inertie','','air centrale radiosonde','Vitesses, altitude, cap, position, vent','get_base_data() en Lua',1],
 ['Gestion de vol (FMS)','NAVIGATION','fms','Route, points ajoutés en vol, circuit de patrouille, heures et carburant','Route lue dans la mission, puis table Lua modifiable',1],
 ['Radionavigation','','nav','VOR, ILS, TACAN','Balises de la carte DCS, écarts calculés en Lua',1],
 ['Pilote automatique et automanette','PILOTE_AUTO','pa','Cap, route, altitude, vitesse, approche','Modes et directeur de vol en Lua, gouvernes par l’EFM',2],
 ['Anticollision et alarme sol','','tcas','Trafic proche, relief devant l’avion','Relief lu en Lua ; trafic : même source que le radar',2],
 ['Radar météo','','meteo','Pluie et turbulence devant l’avion','Échos simulés d’après la météo de la mission',4],
 ['Transpondeur','','transpondeur','Code, altitude, réponse amie','Lua ; lien possible avec SRS',5]]},
{g:'Énergie et cellule',l:[
 ['Moteurs et APU','MOTEURS','mot apu','Régimes, températures, démarrage, inverseurs','Lua d’abord, vraie poussée par l’EFM',2],
 ['Électricité','ELECTRIQUE','elec','4 générateurs, APU, éolienne, batteries, délestage','Lua (le type tout fait ne gère que 2 générateurs)',3],
 ['Hydraulique','HYDRAULIQUE','hyd','3 circuits et leurs pompes','Lua',3],
 ['Carburant et masse','CARBURANT','carb masse','Réservoirs, transferts, centrage','Lua, puis EFM',3],
 ['Commandes de vol','COMMANDES_VOL','cdv','Volets, becs, spoilers, compensateurs','EFM',2],
 ['Train et freins','TRAIN','train','Train, trappes, freins, direction','Lua, puis EFM',2],
 ['Air, pressurisation, oxygène','AIR','cond oxy','Altitude cabine, température, masques','Lua',3],
 ['Antigivrage','DEGIVRAGE','degi','Ailes, capots, sondes, vitres','Lua',3],
 ['Incendie','FEU','feu','Détection et extincteurs','Lua ; dégâts réels par l’EFM',3],
 ['Alarmes','ALARMES','alerte','Messages, voyants, sons','Lua',2],
 ['Portes et cabine','CABINE','portes','Portes, trappes, passagers','Lua et pièces mobiles du modèle',3],
 ['Éclairage du poste','ECLAIRAGE','eclairage','Panneaux, écrans, plafond','Lua, script déjà écrit',3],
 ['Feux extérieurs','FEUX_EXT','','Navigation, atterrissage, formation','Lua, script déjà écrit',3]]},
{g:'Affichage',l:[
 ['Écrans, viseur et tablettes','ECRANS','heure','Page choisie sur chaque écran, curseur, heure','ccIndicator et pages Lua',1]]},
{g:'Mission',l:[
 ['Radar principal','MISSION','radarp','Avions et navires, 150° de chaque côté','Contacts du jeu, puis filtre latéral dans nos calculs',4],
 ['Radar ventral','','radarm','Navires tout autour, image du sol','Même source, fond tiré du relief',4],
 ['Interrogateur IFF','','iff','Ami ou inconnu','Lua, sur les pistes du radar',4],
 ['Écoute radar et autoprotection','','esm','Radars qui nous éclairent, alertes, leurres','avSimpleRWR pour l’écoute, type des leurres à choisir',4],
 ['Optronique','','opt','Caméra jour et infrarouge, suivi, photos','Vraie image par une DLL dont l’auteur doit donner son accord',4],
 ['Fusion des pistes','','calcul','Une seule piste par avion ou navire, toutes sources réunies','Lua, plus une petite DLL si besoin',4],
 ['Radios et interphone','RADIO','radio','VHF, UHF, HF, satellite, équipage','avDefaultLuaRadio et avIntercom',5],
 ['Liaisons 16 et 22, messages','','l16 l22','Partage des pistes avec la chasse et les navires','Simulées en Lua, vraie Liaison 16 en C++ plus tard',5],
 ['Consoles des opérateurs','OPERATEURS','','250 boutons des 5 postes, page de chaque poste','Lua, script déjà écrit',4]]}];
