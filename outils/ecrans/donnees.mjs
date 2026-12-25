// Un seul état de l'avion pour toutes les pages. D('cle') lit une valeur et note quelle page s'en sert :
// la liste des paramètres à fournir par les systèmes sort de là, sans la tenir à la main.
const V={
'heure.utc':'14:26:41','heure.mission':'02:14:37','heure.date':'24/12/26',
'air.cas':250,'air.mach':.742,'air.tas':428,'air.alt':35000,'air.vs':0,'air.baro':'STD','air.sat':-54,'air.tat':-29,'air.aoa':2.4,'air.vmo':300,'air.vmin':196,
'centrale.assiette':2.4,'centrale.roulis':0,'centrale.cap':247,'centrale.route':243,'centrale.sol':395,'centrale.vent_dir':291,'centrale.vent':46,'centrale.pente':0,'centrale.lat':'N43 12,8','centrale.lon':'E007 48,1','centrale.gps1':9,'centrale.gps2':9,'centrale.irs':'NAV',
'radiosonde.haut':null,
'pa.cas':250,'pa.cap':247,'pa.alt':35000,'pa.vs':0,'pa.mode_gaz':'VITESSE','pa.mode_lat':'NAV','pa.mode_vert':'ALT','pa.etat':'PA1','pa.arme':'VNAV','pa.fd_a':2.4,'pa.fd_r':0,
'fms.suivant':'PATRL2','fms.dist':38.4,'fms.heure':'14:32','fms.route':243,'fms.source':'FMS1','fms.ecart':0,'fms.depart':'LFOA','fms.arrivee':'LFMI','fms.arrivee_heure':'20:10','fms.carb_arrivee':4620,'fms.altitude':350,'fms.vol':'FAF 4501',
'nav.vor1':'114,30','nav.vor1_id':'NIZ','nav.vor1_dist':41.6,'nav.vor2':'116,20','nav.vor2_id':'AJO','nav.vor2_dist':81,'nav.ils':'110,30','nav.ils_id':'IS','nav.ils_route':334,'nav.loc':.1,'nav.glide':-.15,'nav.mini':620,
'mot.n1_g':86.4,'mot.n1_d':86.6,'mot.n1_cible':86.5,'mot.itt_g':712,'mot.itt_d':718,'mot.n2_g':91.2,'mot.n2_d':91.3,'mot.debit_g':842,'mot.debit_d':848,'mot.huile_t_g':94,'mot.huile_t_d':95,'mot.huile_p_g':4.1,'mot.huile_p_d':4.0,'mot.huile_q_g':11.2,'mot.huile_q_d':11.4,'mot.vib_g':.2,'mot.vib_d':.3,'mot.mode':'CROISIERE','mot.inv_g':0,'mot.inv_d':0,
'apu.regime':0,'apu.egt':0,'apu.porte':'FERMEE','apu.huile':'NORMAL',
'elec.gen1':62,'elec.gen2':60,'elec.gen3':71,'elec.gen4':70,'elec.gen_v':115,'elec.gen_hz':[402,403,405,404],'elec.apu':0,'elec.rat':'RENTREE','elec.ext':0,'elec.tr1':118,'elec.tr2':121,'elec.tre1':64,'elec.tre2':61,'elec.dc_v':28.2,'elec.bat_av':27.9,'elec.bat_ar':27.8,'elec.bat_av_t':22,'elec.bat_ar_t':21,'elec.delestage':'AUTO','elec.liaison':'OUVERT',
'hyd.p1':207,'hyd.p2':206,'hyd.p3':207,'hyd.q1':78,'hyd.q2':81,'hyd.q3':76,'hyd.t1':54,'hyd.t2':56,'hyd.t3':49,'hyd.pompes':{'1A':1,'1B':0,'2A':1,'2B':0,'3A':1,'3B':0,RAT:0},
'carb.g':5120,'carb.d':5100,'carb.c':4100,'carb.ar':0,'carb.t':-18,'carb.brule':6130,'carb.transfert':1,'carb.cg':31.2,'carb.largage':0,
'cond.cabine_alt':3300,'cond.cabine_vs':0,'cond.dp':9.6,'cond.terrain':82,'cond.t_poste':21,'cond.t_mission':20,'cond.t_repos':22,'cond.t_arriere':20,'cond.air_g':1,'cond.air_d':1,'cond.p_g':2.9,'cond.p_d':2.9,'cond.pack_g':7,'cond.pack_d':8,
'oxy.pression':128,'oxy.equipage':'OK','oxy.passagers':'AUTO','oxy.reserve':'4 h 10',
'degi.ailes':0,'degi.capot_g':1,'degi.capot_d':1,'degi.parebrise':1,'degi.sondes':1,'degi.t_aile_g':18,'degi.t_aile_d':17,'degi.givre':'AUCUN',
'cdv.volets':0,'cdv.becs':'RENTRES','cdv.spoilers':0,'cdv.stab':-2.1,'cdv.trim_dir':0,'cdv.trim_ail':0,'cdv.ail_g':0,'cdv.ail_d':0,'cdv.prof':0,'cdv.dir':0,'cdv.lacet':'MARCHE',
'train.pos':['RENTRE','RENTRE','RENTRE'],'train.freins':[38,41,40,37],'train.pneus':[13.8,13.9,13.8,13.7],'train.autobrake':'ARRET','train.parc':'LIBRE',
'portes.etat':{PASSAGERS:1,'SOUTE ARRIERE':1,'ISSUE GAUCHE':1,'ISSUE DROITE':1,'BAIE AVANT':1,'BAIE ARRIERE':1,'TRAPPE OPTRONIQUE':0,PRISES:1},
'feu.mot_g':0,'feu.mot_d':0,'feu.apu':0,'feu.bouteilles':'PLEINES',
'alerte.liste':[['OPTRONIQUE SORTIE','c'],['RADAR EN EMISSION','v'],['LIAISON 16 ACTIVE','v'],['ANTIGIVRAGE AUTO','v'],['CEINTURES ARRET','v']],
'tcas.mode':'TA/RA','transpondeur.code':'4512','transpondeur.mode4':'VALIDE','transpondeur.mode5':'VALIDE','transpondeur.ident':'FAF4501','transpondeur.etat':'ALT','transpondeur.adsb':'ARRET',
'meteo.site':-1.2,'meteo.gain':'AUTO','meteo.mode':'AUTO',
'radio.vhf1':'131,725','radio.vhf1_a':'121,500','radio.vhf2':'121,500','radio.vhf2_a':'129,350','radio.vhf3':'DONNEES','radio.uhf1':'243,000','radio.uhf2':'311,450','radio.hf1':'8 971,0','radio.hf2':'11 176,0','radio.satcom':'CANAL 4','radio.chiffre':'TEK 07','radio.emission':'UHF 2',
'eclairage.planche':65,'eclairage.pylone':60,'eclairage.plafond':60,'eclairage.ecrans':'AUTO',
'masse.vide':27200,'masse.equipage':1050,'masse.max':45100,'masse.max_att':35650,
'radarp.etat':'EMISSION','radarp.mode':'AIR LONGUE PORTEE','radarp.portee':300,'radarp.secteur':[[338,38],[158,218]],'radarp.puissance':92,'radarp.t':34,'radarp.modules':98.6,'radarp.canal':'AGILE',
'radarm.etat':'EMISSION','radarm.mode':'VEILLE SURFACE','radarm.portee':120,'radarm.site':-2.5,'radarm.t':41,'radarm.houle':3,
'iff.etat':'MARCHE','iff.modes':{1:1,2:1,3:1,C:1,S:1,4:1,5:1},'iff.cle':'VALIDE JUSQU A 00:00','iff.portee':250,
'esm.etat':'VEILLE','esm.bande':'2 - 18 GHz','esm.leurres_ir':120,'esm.leurres_em':180,'esm.programme':'P2 AUTO','esm.missile':'AUCUN DEPART',
'opt.etat':'SUIVI AUTO','opt.voie':'IR','opt.champ':2.1,'opt.laser':'ARRET','opt.enregistre':'00:12:48','opt.t':-196,
'l16.etat':'SYNCHRO FINE','l16.reseau':'R-07','l16.numero':'04501','l16.membres':[['CDC','CENTRE DE CONTROLE',7],['RAPACE 11','CHASSE',7],['RAPACE 12','CHASSE',6],['FREGATE','SURFACE',7],['RAVIT 41','RAVITAILLEUR',3]],'l16.charge':38,
'l22.etat':'ACTIVE','l22.unites':[['FREGATE','CHEF DE RESEAU',98],['PATROUILLEUR','MEMBRE',91],['CENTRE MARINE','MEMBRE',87]],
'calcul.serveurs':[41,43,40,44],'calcul.charge':57,'calcul.stockage':34,'calcul.refroid_t':18,'calcul.refroid_debit':42,'calcul.conso':[['RADAR PRINCIPAL',62],['RADAR VENTRAL',9],['ECOUTE',5],['OPTRONIQUE',2],['CALCULATEURS',14],['CONSOLES',6]]};
let sur={};export const lus=new Set();
export const D=k=>{if(!(k in V))throw Error('donnée absente : '+k);lus.add(k);return k in sur?sur[k]:V[k]};
export const avec=(o,f)=>{sur=o;try{return f()}finally{sur={}}};
export const cles=Object.keys(V);
export const carbTotal=()=>D('carb.g')+D('carb.d')+D('carb.c')+D('carb.ar');
export const masse=()=>D('masse.vide')+D('masse.equipage')+carbTotal();
