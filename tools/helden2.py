"""Kit for all further figures: body, coat, skirt, cape, hairstyles. Every hero is a dictionary."""
from helden import *
def haarpony(F,L,p,H,H2,seed=0,d=.20):
    """L: (angle of the tip, height of the tip, width); p = angle of the parting"""
    for i,(t,e,b) in enumerate(L): F.haarteil([(p+(t-p)*.10,80,.010),(p+(t*1.12-p)*.66,57,.037),(p+(t*1.2-p)*.95,31,.044),(t*1.22,4,.035),(t*.94,e,.018)],b,H,seed=seed+i,d=b*d,voll=.40,start=.42,n=17)
    for i in range(len(L)-1): t=(L[i][0]+L[i+1][0])/2; e=max(L[i][1],L[i+1][1])+5; F.haarteil([(p+(t-p)*.1,80,.004),(p+(t-p)*.7,54,.022),(t,26,.026),(t*1.05,0,.020),(t*.95,e,.012)],.046,H2,seed=seed+20+i,d=.007,voll=.40,start=.45,n=14)
def seiten(F,H,H2,lang=-.10,b=.046,vor=-.040,innen=True):
    for sd in(1,-1):
        X=lambda x,y,z:(sd*x,y,z,0); F.haarteil([(sd*30,80,.010),(sd*74,50,.036),(sd*84,12,.034),X(.091,.050,-.028),X(.081,lang*.25,vor),X(.089,lang*.62,vor-.006),X(.079,lang,vor-.010)],b,H,seed=40+sd,d=.012,voll=.45,n=22); F.haarteil([(sd*44,78,.008),(sd*92,46,.030),(sd*97,8,.026),X(.092,.048,.000),X(.084,lang*.12,-.008),X(.095,lang*.46,-.012)],b*.9,H2,seed=44+sd,d=.010,voll=.40,n=18)
def kurz(F,H,H2,wild=1.,seed=70,tief=-52):
    """short, spiky, tousled hair"""
    r=np.random.default_rng(seed)
    for j,(e0,e1,n,l) in enumerate(((10,tief,11,.030),(38,-18,12,.042),(64,14,11,.050),(82,44,8,.048))):
        for i in range(n):
            az=72+(216)*(i+.5*(j%2))/(n-.5) if j<3 else 60+240*i/n; a2=az+r.uniform(-14,14); F.haarteil([(az,min(86,e0+20),.012),(az,e0,.034),(a2,(e0+e1)/2,.044+l*.35*wild),(a2+r.uniform(-8,8),e1,.026+l*wild*r.uniform(.7,1.25))],.062,(H if (i+j)%3 else H2),seed=seed+j*20+i,d=.014,voll=.36,start=.5,n=12)
    for i in range(6): az=[-28,22,60,-70,110,-118][i]; F.haarteil([(az*.5,84,.010),(az*.8,76,.040),(az*1.1,60,.066*wild+.012),(az*1.35,50,.070*wild+.018)],.044,H,seed=seed+90+i,d=.012,voll=.36,start=.5,n=11)
def bob(F,H,H2,lang=-.012,ein=.6,seed=70):
    for j,(n,ab,y) in enumerate(((13,.012,lang),(11,.022,lang+.022))):
        for i in range(n):
            az=70+220*(i+.5*(j%2))/(n-.5); a=np.radians(az); r=.100+ab*.6; F.haarteil([(az*.5+90 if False else az,82,.010),(az,50,.030+ab*.5),(az,14,.032+ab*.6),(np.sin(a)*r*1.03,.052,.010-np.cos(a)*r*1.08,0),(np.sin(a)*(r-.020*ein),y,.012-np.cos(a)*(r-.020*ein)*1.08,0)],.060,(H if (i+j)%3 else H2),seed=seed+j*20+i,d=.013,voll=.55,start=.42,n=16)
def lang(F,H,H2,ende=-.62,breit=1.,n=22,seed=70,ab=0.):
    """long, loose hair with three chains; ende = length below the chin"""
    k=F.kk; K=[]; bahn=lambda az,e:np.array([F.S(az,30,.024),F.S(az,-18,.026)]+[np.array([np.sin(np.radians(az))*(.098+.030*u*breit),-.02+(e+.02)*u,-np.cos(np.radians(az))*(.100+.055*u*breit)+.014+ab*u])*k+F.kinn for u in(0.,.25,.5,.75,1.)])
    for q,az in enumerate((132,180,228)): c=bahn(az,ende)[1:]; K.append((az,F.kette(f'haar{q}_','head',c,steif=.34,luft=.26,schwer=.40,rad=.03)))
    r=np.random.default_rng(seed)
    for i in range(n):
        az=84+192*(i+.5)/n+r.uniform(-3,3); e=ende*(1-.22*r.random()-.24*abs(az-180)/96); Q=bahn(az,e); Q=np.concatenate([[F.S(az,82,.010),F.S(az,58,.028)],Q]); Q[-1]+=np.array([r.normal(0,.02),0,r.uniform(-.01,.04)]); C=spline(Q,24); m=C*[0,1,0]+np.array([0,0,.014*k+F.kinn[2]]); ids=min(K,key=lambda q:abs(q[0]-az))[1]; F.haarteil(list(Q),.056+.018*r.random(),(H if i%3 else H2),d=.014,knochen=ids,n=24,seed=seed+i,voll=.50,mitte=m,start=.38)
def zopf(F,H,H2,az=180,el=-34,ende=-.55,n=11,name='zopf',dick=1.,schwung=(0,.03,.05)):
    """braid from any spot; returns the base"""
    b=F.S(az,el,.020); s=np.array(schwung); c=np.array([b,b+s*.8+[0,.012,.012],b+s*1.4+[0,ende*.22,.02],b+s*1.5+[0,ende*.5,.025],b+s*1.3+[0,ende*.78,.02],b+s*1.35+[0,ende,.012]]); ids=F.kette(name,'head',c,steif=.32,luft=.28,schwer=.42,rad=.03); r=np.random.default_rng(int(abs(az))+3)
    for i in range(n):
        w=i*2.4; q=(.010+.034*np.sqrt(i/n))*dick; o=np.stack([np.array([np.cos(w)*q,np.sin(w)*q*.55,np.sin(w)*q])*k for k in(.25,.9,1.25,1.15,.95,.7)]); l=1-.35*r.random()*(i>2); Q=spline(c+o,40)[[int(k*(int(40*l)-1)) for k in np.linspace(0,1,7)]]; F.haarteil(list(Q),(.050+.018*r.random())*dick,(H if i%3 else H2),d=.013,knochen=ids,n=19,seed=200+i+int(abs(az)),voll=.40,mitte=spline(c,19),start=.35)
    return b
def zurueck(F,H,H2,b,n=9):
    """hair at the back of the head gathers at the point b"""
    for i,az in enumerate(np.linspace(96,264,n)): t=180; F.haarteil([F.S(az,-60+32*abs(az-180)/85,.008) if b[1]>F.kinn[1]+.12 else F.S(az*.6+72,80,.010),F.S(az,20,.026),F.S(az+(t-az)*.45,-4,.028),b],.066,(H2[0],H[0]) if i%2 else H,d=.012,seed=300+i,voll=.88,start=.40,n=14)
    for i,(az,e0) in enumerate(((-96,40),(-126,66),(96,40),(126,66),(180,78),(-62,72),(62,72))): z=(180-az) if az>0 else (-180-az); F.haarteil([F.S(az,e0,.012),F.S(az+z*.4,46,.030),F.S(az+z*.78,14,.030),b],.070,(H[0],H[0]),d=.012,seed=330+i,voll=.88,start=.5,n=14)
def koerper(F,c,o):
    """SDF shells and cords. o: jacke bolero|lang (long)|zu (closed)|weste (vest), ausschnitt neckline, aermel sleeves glocke (bell)|eng (narrow)|ohne (none), stiefel boot height, handschuh glove from position"""
    m=F.m; T0=.0105; off0=o.get('aus',.030); saumh=o.get('saum',1.062); st_h=o.get('stiefel',.50); J_=lambda B:smin(B['torso']-T0,B['arm']-.0085,.022); S_=lambda B:smin(B['leg'],B['foot'],.02)-.0055; bein=o.get('bein',0.); H_=lambda B:B['leg']-.0045-bein*1.
    off=lambda y:off0+.16*np.maximum(y-1.13,0)+o.get('auf',.34)*np.maximum(1.13-y,0); saum=lambda z:saumh-.020*ss(-.02,.05,z); oben=lambda z:st_h+.045*ss(.03,-.05,z); al={'glocke':.60,'eng':.93,'ohne':.12,'kurz':.34}[o.get('aermel','eng')]; hs=o.get('handschuh',.70); offen=o.get('jacke')!='zu'
    def kl(F,p,B):
        q=B['q']; x,y,z=q[...,0],q[...,1],q[...,2]; at=B['at']; ax=B['ax']; vorn=z<0; T=B['torso']; b=B['body']; r={}
        r['haut']=sch(b,-np.maximum(zwischen(at,min(al,.9)-.10 if al<.9 else 2.,.90 if hs>.2 else 2.),ax-.07) if al>=.3 and False else y-1.425,-(y-.90),y-1.425)
        r['hose']=sch(smin(H_(B),T-.0045,.035),y-.985,-(y-.10)); r['hemd']=sch(T-.0050,zwischen(y,.955,1.292)); vk=np.where(vorn,off(y)-x,-1.) if offen else -1.+0*x
        r['jacke']=sch(J_(B),saum(z)-y,y-1.300-.05*ss(.045,.09,x),vk,at-al); r['glove']=np.minimum(sch(B['hand']-.0012,.99-at),sch(B['arm']-.0030,zwischen(at,hs,1.02)))
        r['guert']=sch(T-.0125,np.abs(y-.985-.10*z)-.0135); st=S_(B); r['stiefel']=sch(st,y-oben(z)); r['stulp']=sch(B['leg']-.0100,zwischen(y-oben(z),-.036,.003)); r['sohle']=sch(B['foot']-.0090,y-.016,-(y+.004)); r['absatz']=sch(cone(q,V(F.J['footR'][0]/F.g,.036,.040),V(F.J['footR'][0]/F.g,.0,.044),.021,.016),-(y+.004)); return r
    F.koerper(kl,{'haut':(F.haut,HAUT,.9),'hose':(c['hose'],STOFF,1),'hemd':(c['hemd'],STOFF,1),'jacke':(c['jacke'],STOFF,1),'glove':(c['hand'],LEDER,1) if hs<1.5 else (F.haut,HAUT,.9),'guert':(c['leder'],LEDER,.8),'stiefel':(c['stiefel'],LEDER,1),'stulp':(c['hemd'],STOFF,.8),'sohle':(c['leder'],LEDER,1),'absatz':(c['leder'],LEDER,1)},h=.0058,ziel=15500)
    F.kopfnetz(); g=F.g; jf=lambda p:J_(F.body(p))*g; gf=lambda p:(F.body(p)['torso']-.0125)*g; bf=lambda p:(F.body(p)['leg']-.0100)*g; GO=c['gold']
    if offen:
        for sx in(1,-1): y=np.linspace(saumh+.002,1.292,24); F.naht(jf,np.stack([sx*(off(y)+.001),y,0*y-.17],1)*g,[0,0,1.],.0034*g,GO)
    w0=np.degrees(np.arctan2(off(saumh),.075)) if offen else 0.; gurt(F,jf,lambda a:saum(-np.cos(np.radians(a))*.07)+.002,.0034,GO,(w0,360-w0),.17)
    for dy in(-.0135,.0135): gurt(F,gf,lambda a,dy=dy:.985-.10*np.cos(np.radians(a))*.075+dy,.0026,GO)
    lx=F.J['llegR'][0]/g if st_h>.42 else (F.J['llegR'][0]*.4+F.J['footR'][0]*.6)/g
    for sx in(1,-1):
        for dy,r in((-.036,.0024),(.002,.0032)): gurt(F,bf,lambda a,dy=dy:oben(-.008-np.cos(np.radians(a))*.045)+dy,r,GO,start=.068,c=(sx*lx,-.004 if st_h>.42 else .004),n=26)
    if o.get('kragen','steh')=='steh':
        r0=.040 if not m else .054; kg=lambda u,v:np.stack([np.sin(np.radians(24+312*u))*(r0+.017*v),1.286+.040*v+.010*v*np.cos(np.radians(24+312*u)),-np.cos(np.radians(24+312*u))*(r0+.017*v)*1.02+.017+.004*v],-1)*g; F.bahn(kg,34,7,c['jacke'],c['hemd'],bw=fix(3),borte=(GO,.16,.03,1),dicke=.004)
    z0=-.066 if not m else -.082; stern(F,np.array([0,1.262,z0])*g,.024*g,GO,2); F.form(lambda p:ell(p,(V(0,1.262,z0-.008)*g).astype(np.float32),V(.008,.008,.007)*g),[(-.02*g,.02*g),(1.24*g,1.285*g),((z0-.024)*g,(z0+.011)*g)],.0018,c['glanz'],GLUEH,2,ziel=240,line=.4); stern(F,np.array([0,.978,-.078 if not m else -.082])*g,.024*g,GO,0)
    if o.get('aermel')=='glocke': aermel(F,.535,.93,.0345 if not m else .044,.080 if not m else .088,c['jacke'],c['akzent'],(GO,.085,0,1),(c['akzent2'],.30,.98)); armring(F,.545,.0355 if not m else .045,.0030,GO)
    if o.get('aermel')=='eng': armring(F,.90,.0285 if not m else .034,.0040,GO); armring(F,.80,.0310 if not m else .038,.0026,GO)
    if o.get('aermel') in('kurz','ohne'): armring(F,al-.01,.0400 if not m else .0520,.0036,GO)
def mantel(F,c,unten=.36,teile=((8,86),(94,172),(188,266),(274,352)),weit=(.215,.245),n=5,verlauf=True,oben=.984):
    """long coat tail made of several panels around the hips"""
    g=F.g; w=.012 if F.m else 0.
    for i,(a0,a1) in enumerate(teile):
        def r(u,v,a0=a0,a1=a1): a=np.radians(a0+(a1-a0)*u); y=oben-(oben-unten)*v-.09*v*(1-np.abs(2*u-1)); q=v**.8; f=.010*v**.7*np.cos(4*np.pi*u); return np.stack([np.sin(a)*(.103+w+(weit[0]-.10)*q+f),y,-np.cos(a)*(.087+w+(weit[1]-.09)*q+f)],-1)*g
        K=ketten_an(F,'mantel%d_'%i,r,(.1,.55,.95),n,steif=1.0,schwer=.8,luft=.4); F.bahn(r,20,24,c['jacke'],c['futter'],K,borte=(c['gold'],.024,.045,1),verlauf=(c['akzent'],.35,1.) if verlauf else None,falt=5.)
def faltenrock(F,c,lang=.795,weit=.18,lagen=2,falten=14):
    r=rock(F,.970,lang,(.092,.073),(weit,weit*.9),-180,180,falten,.0085); K=ketten_an(F,'rock',r,(0,.14,.27,.38,.5,.62,.73,.86,1),3 if lang>.7 else 5,steif=1.4,schwer=.7,luft=.5); F.bahn(r,113,9 if lang>.7 else 20,c['jacke'],c['futter'],K,borte=(c['gold'],.07 if lang>.7 else .03,0,1),verlauf=(c['akzent2'],.25,.95),um=True,dicke=.003,falt=14.)
    if lagen>1: k0=.50 if lang>.7 else .30; F.bahn(ueber(r,lambda u:k0+.20*np.abs(np.cos(3.5*2*np.pi*u))**.8,.0075),113,10,c['hemd'],c['futter'],K,borte=(c['gold'],.09,0,1),um=True,dicke=.003,falt=14.,verlauf=(c['hemd2'],.3,1.))
def umhang(F,c,unten=.55,art='ganz',n=6):
    """cape from the shoulders: full (back) or half (left shoulder)"""
    g=F.g; b=1.2 if F.m else 1.; a0,a1=((102,258) if art=='ganz' else (196,330))
    def r(u,v): a=np.radians(a0+(a1-a0)*u); s=.066*b+(.082*b)*ss(0,.16,v)+.085*v; y=1.312-.035*ss(0,.14,v)-(1.27-unten)*v**1.05-.05*v*(1-np.abs(2*u-1)); f=.012*v**.6*np.cos(u*np.pi*7); return np.stack([np.sin(a)*(s*1.12+f),y,-np.cos(a)*(s*.95+f)+.020+.03*v],-1)*g
    K=ketten_an(F,'umhang',r,(.06,.35,.65,.94),n,'chest',steif=.9,schwer=.8,luft=.35); F.bahn(r,44,30,c['umhang'],c['futter'],K,borte=(c['gold'],.022,.022,1),verlauf=(c['akzent'],.45,1.),falt=7.)
def schulterplatte(F,c,seiten='RL',gr=1.):
    g=F.g
    for S in seiten:
        sh=F.J['uarm'+S]/g; sx=1 if S=='R' else -1; r=(.056 if F.m else .044)*gr
        for k in range(3): o=(sh+np.array([sx*(.014+.022*k),.012-.026*k,0]))*g; q=np.array([1.,.72,1.12])*r*(1-.10*k)*g; f=lambda p,o=o,q=q,sx=sx: np.maximum(np.maximum(ell(p,o.astype(np.float32),q.astype(np.float32)),-ell(p,(o-np.array([sx*.004,.008,0])*g).astype(np.float32),(q*.90).astype(np.float32))),o[1]-.006*g-p[...,1]); F.form(f,[(o[0]-r*1.3*g,o[0]+r*1.3*g),(o[1]-.02*g,o[1]+r*g),(o[2]-r*1.3*g,o[2]+r*1.3*g)],.0042*g,c['platte'] if k%2==0 else c['gold'],METALL,F.idx('uarm'+S),ziel=520)
def ohrring(F,farbe):
    for sd in(1,-1): e=np.array([sd*.088,.052,.010])*F.kk+F.kinn; F.form(lambda p:np.sqrt(((p-e)**2*[1,.25,1]).sum(-1))-.0045,[(e[i]-.014,e[i]+.014) for i in range(3)],.0022,farbe,GLUEH,4,ziel=120,line=.4)
def spange(F,az,el,farbe,gold,r=.022,n=4): o=F.S(az,el,.052); stern(F,o,r,gold,4,n=n); F.form(lambda p:np.sqrt(((p-o-[0,0,-.008])**2).sum(-1))-.0065,[(o[i]-.02,o[i]+.02) for i in range(3)],.002,farbe,GLUEH,4,ziel=120,line=.4)
from farben import FARB
def riku():
    F=Fig(True,1.06,'#f6d3bd'); c=FARB['riku']; koerper(F,c,dict(jacke='bolero',aus=.050,saum=1.03,aermel='eng',stiefel=.42,bein=.006)); mantel(F,c,.40,((34,100),(106,176),(184,254),(260,326))); schulterplatte(F,c,'L',1.1); H=('#3a2228','#d03a2a'); H2=('#2c1a20','#8a2426'); F.kappe('#38232a',vorn=40,seite=0,hinten=-60,off=.009,dunkel=1.); haarpony(F,[(-62,-34,.052),(-40,-24,.056),(-20,-30,.052),(2,-22,.054),(22,-30,.050),(42,-22,.056),(62,-36,.050)],-6,H,H2); seiten(F,H,H2,.02,.040); kurz(F,H,H2,1.25); ohrring(F,c['glanz']); return F
def yuna():
    F=Fig(False,.97,'#fff0ea'); c=FARB['yuna']; koerper(F,c,dict(jacke='bolero',aermel='glocke',stiefel=.46,saum=1.075)); faltenrock(F,c,.62,.205,2,16); umhang(F,c,.98,'ganz',3); H=('#c9c4ec','#eaf4ff'); H2=('#a9a6dc','#c8d8fa'); F.kappe('#c6c1ea',vorn=40,seite=0,hinten=-66,off=.009,dunkel=1.); haarpony(F,[(-66,-30,.050),(-48,-16,.054),(-30,-15,.056),(-11,-17,.054),(8,-15,.056),(27,-16,.056),(46,-15,.054),(65,-30,.050)],0,H,H2); seiten(F,H,H2,-.19,.050); lang(F,H,H2,-.66); [spange(F,a,30,c['glanz'],c['gold'],.026,6) for a in(64,)]; ohrring(F,c['glanz']); return F
def shin():
    F=Fig(True,1.07,'#fbdcc8'); c=FARB['shin']; koerper(F,c,dict(jacke='bolero',aus=.036,auf=.10,saum=.99,aermel='eng',stiefel=.44,bein=.004)); mantel(F,c,.34,((20,92),(98,176),(184,262),(268,340))); umhang(F,c,.86,'halb',4); schulterplatte(F,c,'R',1.15); H=('#e8b85a','#fbe9b0'); H2=('#c8923c','#e8c478'); F.kappe('#dcaa50',vorn=40,seite=0,hinten=-60,off=.009,dunkel=1.); haarpony(F,[(-60,-46,.052),(-42,-34,.058),(-22,-40,.056),(-2,-30,.050),(24,-14,.058),(46,-26,.056),(64,-42,.050)],26,H,H2); seiten(F,H,H2,-.06,.044); b=zopf(F,H,H2,180,-30,-.40,8,dick=.8); zurueck(F,H,H2,b); [F.haarteil([(a*.5,84,.010),(a,74,.044),(a*1.4,56,.060)],.034,H,seed=7+i,d=.010,voll=.36) for i,a in enumerate((-30,40,95,-100))]; ohrring(F,c['glanz']); return F
def mira():
    F=Fig(False,1.0,'#ffe9dd'); c=FARB['mira']; koerper(F,c,dict(jacke='zu',aermel='eng',stiefel=.54,saum=1.0,handschuh=.74)); faltenrock(F,c,.800,.172,1,18); umhang(F,c,.93,'halb',4); schulterplatte(F,c,'R'); H=('#6fb9e6','#d6f3ff'); H2=('#4f98d0','#9fd4f4'); F.kappe('#6ab2e0',vorn=40,seite=0,hinten=-60,off=.009,dunkel=1.); haarpony(F,[(-64,-36,.052),(-44,-22,.060),(-22,-15,.062),(2,-20,.058),(20,-32,.044),(44,-20,.060),(64,-36,.052)],-22,H,H2); seiten(F,H,H2,-.045,.048); bob(F,H,H2,-.030); spange(F,-58,26,c['glanz'],c['gold'],.024,6); ohrring(F,c['glanz']); return F
def taro():
    F=Fig(True,1.0,'#f0c6a4'); c=FARB['taro']; koerper(F,c,dict(jacke='bolero',aus=.044,saum=1.04,aermel='ohne',stiefel=.36,handschuh=.62,bein=.016)); mantel(F,c,.66,((120,176),(184,240)),(.19,.21),4); H=('#7a3f24','#f08a3a'); H2=('#5c2e1c','#b85a28'); F.kappe('#74402a',vorn=40,seite=0,hinten=-60,off=.009,dunkel=1.); haarpony(F,[(-60,-24,.050),(-38,-12,.054),(-16,-18,.052),(8,-10,.052),(30,-18,.052),(54,-14,.052)],10,H,H2); kurz(F,H,H2,1.55,80)
    a=np.radians(np.linspace(0,360,33)); F.rohr(np.stack([F.S(np.degrees(w),13+3*np.cos(w),.047) for w in a]),.0085,c['akzent'],STOFF,4,n=6,m=60)
    for k,x in enumerate((-.03,.02)):
        o=F.S(180,14,.052); en=lambda u,v,x=x,o=o:o+np.stack([x*(.3+2.2*v)+(u-.5)*.030,-.24*v**1.2,.012+.10*v+.012*np.sin(v*6)],-1); K=ketten_an(F,'stirn%d'%k,en,(.5,),5,'head',steif=.3,schwer=.35); F.bahn(en,5,12,c['akzent'],c['futter'],bw=lambda P,u,v,ids=K[0][1]:F.kettgew(P,ids,4),borte=(c['gold'],.08,0,1),dicke=.003)
    return F
def selene():
    F=Fig(False,1.05,'#ffeee6'); c=FARB['selene']; koerper(F,c,dict(jacke='bolero',aus=.034,aermel='glocke',stiefel=.52,saum=1.08)); faltenrock(F,c,.80,.165,2,12); mantel(F,c,.20,((64,170),(190,296)),(.235,.32),6); H=('#4a3480','#b98af0'); H2=('#34245e','#7a58c0'); F.kappe('#46327a',vorn=40,seite=0,hinten=-66,off=.009,dunkel=1.); haarpony(F,[(-64,-48,.054),(-44,-34,.062),(-24,-20,.060),(-6,-34,.042),(26,-16,.064),(48,-32,.060),(66,-50,.052)],10,H,H2); seiten(F,H,H2,-.24,.052); lang(F,H,H2,-.92,1.35,26,ab=.03); spange(F,50,34,c['glanz'],c['gold'],.032); spange(F,72,30,c['glanz'],c['gold'],.018); ohrring(F,c['glanz']); return F
def arion():
    F=Fig(True,1.10,'#fde3d4'); c=FARB['arion']; koerper(F,c,dict(jacke='zu',aermel='eng',stiefel=.50,saum=.985,bein=.003)); mantel(F,c,.50,((22,84),(96,172),(188,264),(276,338)),(.20,.22)); umhang(F,c,.34,'ganz',7); schulterplatte(F,c,'RL',1.2); H=('#dfeee6','#ffffff'); H2=('#a8d4c8','#d8f0e8'); F.kappe('#d6e8e0',vorn=40,seite=0,hinten=-66,off=.009,dunkel=1.); haarpony(F,[(-62,-50,.054),(-42,-40,.060),(-20,-28,.058),(4,-36,.046),(28,-18,.060),(48,-32,.058),(64,-48,.052)],14,H,H2); seiten(F,H,H2,-.17,.050); lang(F,H,H2,-.50,1.,22,ab=.02); ohrring(F,c['glanz']); return F
def mei():
    F=Fig(False,.98,'#ffe2cf'); c=FARB['mei']; koerper(F,c,dict(jacke='bolero',aermel='kurz',stiefel=.34,saum=1.06,handschuh=2.)); faltenrock(F,c,.52,.185,2,12); H=('#8a5a3a','#c48a56'); H2=('#6e4630','#9c6a44'); F.kappe('#84563a',vorn=40,seite=0,hinten=-66,off=.009,dunkel=1.); haarpony(F,[(-62,-34,.052),(-42,-20,.060),(-20,-16,.060),(4,-20,.056),(28,-16,.060),(52,-28,.056)],-10,H,H2); seiten(F,H,H2,-.05,.044); b=zopf(F,H,H2,-130,-28,-.34,8,'zopfl',.8,(-.03,.02,-.02)); b=zopf(F,H,H2,130,-28,-.34,8,'zopfr',.8,(.03,.02,-.02)); bob(F,H,H2,.040,.2); return F
def bram():
    F=Fig(True,1.03,'#eec2a2'); c=FARB['bram']; koerper(F,c,dict(jacke='bolero',aus=.050,saum=1.0,aermel='kurz',stiefel=.34,handschuh=2.,bein=.014)); mantel(F,c,.74,((30,100),(106,176),(184,254),(260,330)),(.17,.19),3,False); H=('#a8a29c','#dcd8d2'); H2=('#86807c','#b4aea8'); F.kappe('#a09a94',vorn=40,seite=0,hinten=-60,off=.009,dunkel=1.); haarpony(F,[(-58,-14,.050),(-34,-4,.054),(-10,-8,.054),(16,-4,.054),(42,-10,.054)],-20,H,H2); kurz(F,H,H2,.7,60); return F
ALLE.update(riku=riku,yuna=yuna,shin=shin,mira=mira,taro=taro,selene=selene,arion=arion,mei=mei,bram=bram)
