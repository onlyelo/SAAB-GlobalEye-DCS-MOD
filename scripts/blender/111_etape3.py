# etape 3, 2026-12-24T11:45:58.690Z
import bpy
O=bpy.data.objects
o=O["CK_SEAT_G"];o.name="CK_CHAUFFAGE_SIEGES";o["clic"]="PTR_CHAUFFAGE_SIEGES"
O["CK_VISEUR_BRAS"]["clic"]="PTR_VISEUR_BRAS"
AM="ARRET|MARCHE";AAM="ARRET|AUTO|MARCHE";GAD="GAUCHE|AUTO|DROITE"
# nom : (type, positions, defaut)
T={"SECOURS_REGLAGE":("MOLETTE_P","CALAGE STANDARD",0),"BARO":("MOLETTE_P","CALAGE STANDARD",0),"MINIMA":("MOLETTE_P","RADIO/BARO",0),
"RADAR_METEO_MODE":("SELECTEUR","ARRET|VEILLE|ESSAI|METEO|TURBULENCE",0),"TCAS":("SELECTEUR","VEILLE|XPDR|ALT|TA|TA/RA",0),
"PA_CRS1":("MOLETTE_P","DIRECT",0),"PA_CRS2":("MOLETTE_P","DIRECT",0),"PA_SPD":("MOLETTE_P","IAS/MACH",0),"PA_HDG":("MOLETTE_P","SYNCHRO",0),"PA_ALT":("MOLETTE_P","PAS 100/1000",0),"RADIO_FREQ":("MOLETTE_P","PERMUTER",0),
"TRIM_DIRECTION":("ROTATIF_R","GAUCHE|NEUTRE|DROITE",0),"RADAR_METEO_SITE":("AXE_C","",0),
"AUTOBRAKE":("SELECTEUR","ARRET|FAIBLE|MOYEN|FORT",0),"REV_EICAS":("SELECTEUR",GAD,.1),"REV_MFD":("SELECTEUR",GAD,.1),"STAB_CANAL":("SELECTEUR","CANAL 1|AUTO|CANAL 2",.1),"NOSE_STEER":("SELECTEUR","ARRET|ARME",0),
"DEGIVRAGE_SOURCE":("SELECTEUR","GAUCHE|NORMAL|DROITE",.1),"DEGIVRAGE_MODE":("SELECTEUR",AAM,.1),"AIR_MOTEUR":("SELECTEUR",AAM,.1),"AIR_APU":("SELECTEUR",AAM,.1),"CONDITIONNEMENT":("SELECTEUR",AAM,.1),"INTERCOMMUNICATION":("SELECTEUR","FERMEE|AUTO|OUVERTE",.1),
"POMPE_CARB":("SELECTEUR",AAM,0),"TRANSFERT_CARB":("SELECTEUR","VERS GAUCHE|ARRET|VERS DROITE",.1),"POMPE_HYD_1B":("SELECTEUR",AAM,0),"POMPE_HYD_2B":("SELECTEUR",AAM,0),"POMPE_HYD_3A":("SELECTEUR",AAM,0),"POMPE_HYD_3B":("SELECTEUR",AAM,0),
"APU_MARCHE":("SELECTEUR_R","ARRET|MARCHE|DEMARRAGE",-1),"PRESSURISATION_MODE":("SELECTEUR","AUTO 1|AUTO 2|MANUEL",0),
"ESSUIE_GLACE":("BASCULE3","ARRET|LENT|RAPIDE",-1),"SIGNE_CEINTURE":("BASCULE3",AAM,-1),"SIGNE_FUMEE":("BASCULE3",AAM,-1),"ISSUES_SECOURS":("BASCULE3","ARRET|ARME|MARCHE",-1),
"PRESSURISATION_MANUEL":("BASCULE3R","DESCENTE|NEUTRE|MONTEE",0),"PRESSURISATION_SECOURS":("BASCULE2","NORMAL|SECOURS",0),"VANNE_1":("BASCULE2","FERMEE|OUVERTE",0),"VANNE_2":("BASCULE2","FERMEE|OUVERTE",0),
"TRIM_AILERON":("BASCULE3R","GAUCHE|NEUTRE|DROITE",0),"TRIM_STAB":("BASCULE3R","CABRER|NEUTRE|PIQUER",0),"TRIM_STAB_SECOURS":("BASCULE3R","CABRER|NEUTRE|PIQUER",0),"LAT_MICRO_MASQUE":("BASCULE2","CASQUE|MASQUE",0),
"VOLANT_TRIM":("BASCULE3R","PIQUER|NEUTRE|CABRER",0),"PORTE_POSTE_VERROU":("POUSSOIR","DEVERROUILLE|VERROUILLE",0),"EXTINCTEUR_BOUTEILLE":("BOUTON","",0),
"LEVIER_TRAIN":("LEVIER","SORTI|RENTRE",0),"LEVIER_VOLETS":("LEVIER","0|6|16|30",0),"LEVIER_SPOILERS":("LEVIER_AXE","",0),"MANETTE_GAZ":("LEVIER_AXE","",0),"INVERSEUR":("LEVIER","REPLIE|INVERSION",0),"FREIN_PARC":("LEVIER","DESSERRE|SERRE",0),
"VISEUR_BRAS":("LEVIER","DEPLOYE|RELEVE",0),"PARE_SOLEIL":("LEVIER_AXE","",0),"ACCOUDOIR_G":("LEVIER","BAISSE|RELEVE",0),"ACCOUDOIR_D":("LEVIER","BAISSE|RELEVE",0)}
for k in("APPEL_CABINE","APPEL_MISSION","ENREGISTREUR","CVR_ESSAI","CVR_EFFACER","DEMARRAGE","ALARME_TRAIN_MUTE"): T[k]=("BOUTON","",0)
W={"ECLAIRAGE":"éclairage","DEGIVRAGE":"dégivrage","GENERATEUR":"générateur","CARB":"carburant","HYD":"hydraulique","HYDRAULIQUE":"hydraulique","METEO":"météo","SECOURS":"secours","REV":"réversion","PA":"PA","FD":"FD","FD1":"FD 1","FD2":"FD 2","CRS1":"route 1","CRS2":"route 2","HDG":"cap","SPD":"vitesse","ALT":"altitude","AP":"AP","YD":"amortisseur de lacet","AT":"automanette","BRT":"luminosité","DEMARRAGE":"démarrage","OXYGENE":"oxygène","EQUIPAGE":"équipage","OPTRONIQUE":"optronique","LAT":"","APU":"APU","TCAS":"TCAS","GPWS":"GPWS","ELT":"balise ELT","CVR":"enregistreur CVR","IRS":"IRS","ADC":"ADC","EICAS":"EICAS","MFD":"MFD","RAT":"éolienne RAT","ACARS":"ACARS","SATCOM":"SATCOM","NOSE":"orientation","STEER":"roue avant","AC":"AC","DC":"DC","VOL":"volume","COM":"COM 1","COM2":"COM 2","NAV2":"NAV 2","ATC":"ATC 1","ATC2":"ATC 2","FREQ":"fréquence","NAV":"NAV","VNAV":"VNAV","FLC":"FLC","APPR":"approche","VS":"vitesse verticale","BANK":"demi-inclinaison","MAN":"manuelle","HOLD":"maintien","SEL":"sélection","SIEGES":"sièges","SITE":"site antenne","CK":"","CB":"","PLUS":"+","MOINS":"-","DEROGATION":"dérogation","ALLUMAGE":"allumage","CREMAILLERE":"","MEMOIRE":"mémoire","AR":"arrière","AV":"avant","BALISE":"balise","ECLAT":"à éclats","DERIVE":"dérive","ROULAGE":"roulage","SERVITUDE":"servitude","EXT":"extérieure","DELESTAGE":"délestage","SYNC":"synchro","PB":"pare-brise","ESSUIE":"essuie","REGLAGE":"réglage","MUTE":"silence","ACCOUDOIR":"accoudoir"}
CL=["MENU","FPL","LEGS","DEP/ARR","PERF","VNAV","NAVDATA","MSG","CLR","EXEC"]+list("ABCDEFG123HIJKLMN456OPQRSTU789VWXYZ/")+["ESPACE","+/-","0","."]
AU=["VHF1","VHF2","VHF3","UHF","HF","SATCOM","INTERPHONE","NAV1","NAV2","DME","MKR","ADF","HAUT-PARLEUR","MASQUE","EMISSION VHF1","EMISSION VHF2","EMISSION VHF3","EMISSION UHF","EMISSION HF","EMISSION SATCOM","EMISSION CABINE"]
SY=["RESUME","MOTEURS","ELEC AC","ELEC DC","HYDRAULIQUE","CARBURANT","AIR","DEGIVRAGE","COMMANDES DE VOL","PORTES","TRAIN","OXYGENE","APU","CNS","CHECKLIST","CARTE","PLAN DE VOL","METEO","TRAFIC","TERRAIN","CAMERA","RADAR MISSION","OPTRONIQUE","ESM","L16","AUTOPROTECTION","PAGE PRECEDENTE","PAGE SUIVANTE","VALIDER","ANNULER","RAPPEL ALARMES","EFFACER ALARMES"]
def titre(n):
    b=n.split("_")
    if b[1] in("CLAVIER","AUDIO"): return ("Clavier " if b[1]=="CLAVIER" else "Audio ")+("gauche " if b[2]=="G" else "droit ")+(CL if b[1]=="CLAVIER" else AU)[int(b[3])-1]
    if b[1]=="SYSTEME": return "Page "+SY[int(b[2])-1]
    s="";cote=""
    for i in range(1,len(b)):
        m=b[i]
        if m in("G","D"): cote+=" gauche" if m=="G" else " droite"
        elif m!="LAT" or True: s+=" "+W.get(m,m.lower())
    s=" ".join((s+cote).split())
    return s[0:1].upper()+s[1:]
def dev(n):
    for d,L in (("FEU",("EXTINCTEUR","ESSAI_FEU")),("FEUX_EXT",("FEU_","PHARE")),("ECLAIRAGE",("ECLAIRAGE","LAT_G_ECLAIRAGE","LAT_D_ECLAIRAGE","SIGNE","ISSUES","ESSAI_LAMPES")),("PILOTE_AUTO",("PA_","FD_")),("RADIO",("RADIO","AUDIO","LAT_G_M","LAT_D_M","LAT_G_H","LAT_D_H","SATCOM","CABINE_VOL","APPEL","ACARS","TCAS")),("DEGIVRAGE",("DEGIVRAGE","ESSUIE")),("AIR",("AIR_","CONDITION","INTERCOMM","PRESSU","TEMP","CHAUFFAGE","VANNE","MASQUES","OXYGENE","REFROID")),("CARBURANT",("POMPE_CARB","TRANSFERT","LARGAGE")),("HYDRAULIQUE",("POMPE_HYD","HYD")),("ELECTRIQUE",("SERVITUDE","BATTERIE","BUS","GENERATEUR","DELEST","RAT","DISJ")),("MOTEURS",("MOTEUR","DEMARR","ALLUM","VENTIL","APU","MANETTE","INVERSEUR","ESSAI_FUITE")),("COMMANDES_VOL",("TRIM","STAB","VOLANT","LEVIER_V","LEVIER_S","ESSAI_DEC")),("TRAIN",("LEVIER_TRAIN","NOSE","AUTOBRAKE","FREIN","TRAIN","ALARME_TRAIN")),("MISSION",("RADAR_MISSION","OPTRO","LIAISON","AUTOPRO")),("NAVIGATION",("RADAR","GPWS","CALAGE","REV_IRS","REV_ADC","SECOURS","BARO","MINIMA")),("ALARMES",("ALARME","ESSAI")),("ECRANS",("CLAVIER","SYSTEME","CURSEUR","BRT","REV","LAT","VISEUR"))):
        for p in L:
            if n[3:].startswith(p): return d
    return "CABINE"
L=sorted([o for c in("COCKPIT_0","CABINE_0") for o in bpy.data.collections[c].all_objects if "clic" in o],key=str)
nb={}
sans=[]
for o in L:
    n=o.name;g=o["genre"];b=n[3:]
    k=b
    if k not in T:
        for s in("_G","_D"):
            if k.replace(s,"",1) in T: k=k.replace(s,"",1);break
            if k.endswith(s) and k[:-2] in T: k=k[:-2];break
    if n.startswith("CB_TABLETTE"): t=("LEVIER","DEPLOYEE|REPLIEE",0)
    elif n.startswith("CB_FAUTEUIL"): t=("LEVIER_AXE","",0)
    elif k in T: t=T[k]
    elif g=="KORRY": t=("POUSSOIR",AM,0)
    elif g=="FEU": t=("POUSSOIR","NORMAL|TIRE",0)
    elif g=="GARDE": t=("CACHE","FERME|OUVERT",0)
    elif g in("PB","TCH","WARN","CAUT"): t=("BOUTON","",0)
    elif g=="TOG": t=("BASCULE2",AM,0)
    elif g in("ROT","GROS"): t=("AXE","",0)
    else: t=("?","",0);sans.append(n)
    y,p,d=t;np=len(p.split("|")) if p else 0
    o["typ"]=y;o["noms"]=p;o["defaut"]=float(d);o["titre"]=titre(n);o["systeme"]=dev(n)
    vmin,vmax,pas=0.,1.,1.
    if y in("BASCULE3","BASCULE3R","SELECTEUR_R","ROTATIF_R","AXE_C"): vmin=-1.
    if y=="SELECTEUR": vmax=round((np-1)*.1,3);pas=.1
    if y=="LEVIER": pas=1./(np-1)
    if y in("AXE","AXE_C","MOLETTE_P","LEVIER_AXE"): pas=.05
    o["vmin"]=vmin;o["vmax"]=vmax;o["pas"]=pas
    if g=="TOG": o["deg"]=(-36. if o.data.name=="BT_TOG_PLAFOND" else 36.);o["cles"]=[vmin,-.5,vmax,.5]
    if y=="SELECTEUR": o["deg"]={2:-60.,3:-90.,4:-120.,5:-144.}[np];o["cles"]=[vmin,-.5,vmax,.5]
    if y=="SELECTEUR_R": o["deg"]=-90.;o["cles"]=[-1.,-.5,1.,.5]
    if y=="ROTATIF_R": o["deg"]=-70.;o["cles"]=[-1.,-.5,1.,.5]
    if y in("AXE","AXE_C"): o["deg"]=-270.;o["cles"]=[vmin,-.5,1.,.5]
    if y=="MOLETTE_P": o["deg"]=-360.
    if b.startswith("VOLANT_") and b.endswith("TRIM"):
        o["axe"]=[0.,1.,0.];o["deg"]=30.;o["cles"]=[-1.,-.5,1.,.5]
        if "glisse" in o: del o["glisse"]
    if g in("KORRY","WARN","CAUT","FEU") or n.startswith("CK_PA_") and g=="PB": o["lampe"]=o["arg"]+2000
    if "pos" in o: del o["pos"]
    nb[y]=nb.get(y,0)+1
print(nb,sans)
s={}
for o in L: s.setdefault(o["systeme"],[]).append(o.name[3:])
for k in s: print(k,len(s[k]),s[k][:9])
print([o["titre"] for o in L if o["genre"]!="TCH"][::6])
