"""Two original heroines: luna (night watch with a moon lantern), emi (windmill keeper with a tool belt). gaeste.py [name] -> assets/gen/fig_<name>.bin
Luna: ink-blue watch coat, half cape on the left, moon-gold lining, light trousers, high boots. Emi: shirt, green vest with four tails like windmill sails, neckerchief, baggy trousers, striped stockings."""
import sys,numpy as np
from kleid import *
import gasthaar
GO='#dcb458'; ME='#d9a441'                                          # moon gold, brass
ax=lambda P:np.abs(P[:,0]); hu=lambda W:W[:,ARMI].sum(1)
def armring(L,sd):
    """point around the right/left arm: t along, w angle (0 back, pi/2 top outside), r distance"""
    u=L.J['uarmR']; e2=np.cross([0,0,1.],A45); sp=np.array([sd,1,1])
    return lambda t,w,r,rz=1.:(u+A45*np.asarray(t,float)[...,None]+np.array([0,0,-.001])+np.cos(w)[...,None]*np.array([0,0,1.])*(np.asarray(r)*rz)[...,None]+np.sin(w)[...,None]*e2*np.asarray(r)[...,None])*sp
def haende(L,ab=.396): P,T,N,W=L.teil(lambda P,W:np.where(hu(W)>.3,L.armt(P)[0]-ab,-1.)); L.lege(P,T,N,W,L.rosig(P,N),HAUT)
def halshaut(L): P,T,N,W=L.teil(lambda P,W:P[:,1]-1.312-.03*ss(-.03,.03,P[:,2]),lambda P,W:.12-ax(P)); L.lege(P,T,N,W,L.rosig(P,N),HAUT)
def flaeche(K,arm=.3): m=(K[0][:,2]<0)&(hu(K[3])<arm); return LinearNDInterpolator(K[0][m][:,:2],K[0][m][:,2],fill_value=-.08)      # depth of the front at (x,y)
def sichel(L,o,n,r,farbe,bw,dick=.30,auf=.55,dreh=0.,line=.4):
    """crescent moon facing n"""
    n=einheit(np.asarray(n,float)); up=einheit(np.array([0,1.,0])-n*n[1]); a=np.cross(up,n); w=np.linspace(auf,2*np.pi-auf,44)+dreh; t=np.linspace(0,1,44); L.rohr(o+(a*np.cos(w)[:,None]+up*np.sin(w)[:,None])*r,np.maximum(.0005,r*dick*np.sin(np.pi*t)**.8),farbe,METALL,bw,n=8,m=60,line=line)
def ringe(L,K,sel,ys,r,farbe,mat=METALL):
    """trims around both legs at the heights ys"""
    for sd in(1,-1):
        for y in ys: kante(L,K,[lambda P,W:P[:,0]*sd-.002]+sel,lambda P,W,y=y:P[:,1]-(y(P) if callable(y) else y),lambda S:np.arctan2(S[:,0]*sd-.08,-(S[:,2]-.02)),r,farbe,mat=mat,ringsum=True)
def dicker(L,e): K=L.K; return (K[0]+K[2]*np.asarray(e(K[0]) if callable(e) else e).reshape(-1,1),)+tuple(K[1:])
def falten(K,d,glatt=4):
    """move the hull K outward by d, then calm the normals"""
    P,T,N,W=K; P=P+N*np.asarray(d)[:,None]; M=vnormals(P,T); M=M if (M*N).sum()>0 else -M; return P,T,einheit(glaetter(T,len(P))(M,glatt)),W
def luna():
    L=Kleid(); L.haut=hx('#ddb291'); L.kopf=.955; L.kopf2(); B1,B2='#27366b','#182147'; B3='#31437f'; W1,W2='#f3ead6','#cdbfa3'; F1='#e9c873'; BR,BR2='#5b3d30','#3a2620'
    # ---- Upper coat: wrapped diagonally, stand-up collar, narrow sleeves
    K=huelle(L,lambda P,W,t,arm:(.0085+.0020*ss(1.10,1.16,P[:,1]))*(1-arm)+arm*(.0082+.0045*np.exp(-((t-.24)/.06)**2)),k=24); t0=lambda P:L.armt(P)[0]; oben=lambda P,W:1.425+.010*ss(-.03,.03,P[:,2])-P[:,1]; unten=lambda P,W:P[:,1]-.992; arm=lambda P,W:np.where(hu(W)>.3,.335-t0(P),1.)
    li=lambda y:np.interp(y,[.99,1.07,1.16,1.24,1.30,1.352,1.43],[.050,.046,.020,-.022,-.052,-.060,-.060]); schr=lambda P,W:np.where(P[:,2]<.01,li(P[:,1])-P[:,0],np.where(P[:,0]>0,-1.,1.)*.05)      # >0 = the left half is on top
    P,T,N,W=K; t=t0(P); aw=ss(.35,.75,hu(W)); wi=np.arctan2(L.armt(P)[1],P[:,2]); K=falten(K,.0030*grat(np.pi*(t/.036+.4*np.sin(wi)))**2*np.exp(-((t-.24)/.05)**2)*aw)
    kr=lambda P,W:P[:,1]-1.366+.010*ss(-.03,.03,P[:,2]); nkr=lambda P,W:-kr(P,W)
    lege(L,K,[oben,unten,arm,nkr],B1,falt=True); lege(L,K,[oben,kr],B2)
    Ku=huelle(L,lambda P,W,t,arm:.0125*(1-arm)+.008*arm,k=26); vo=lambda P,W:.0-P[:,2]; rumpf=lambda P,W:.30-hu(W); lege(L,Ku,[rumpf,nkr,unten,vo,lambda P,W:schr(P,W),lambda P,W:schr(P,W)*-1+.052],W1); lege(L,Ku,[rumpf,nkr,unten,vo,lambda P,W:schr(P,W)-.052,lambda P,W:.062-schr(P,W)],F1)      # light trim with a golden edge
    for q in(0.,.062): kante(L,Ku,[rumpf,nkr,unten,vo],lambda P,W,q=q:schr(P,W)-q,lambda S:S[:,1],.0015,GO)
    kante(L,K,[lambda P,W:P[:,1]-1.38],oben,wa,.0019,GO,ringsum=True); kante(L,K,[lambda P,W:P[:,1]-1.33,lambda P,W:.09-ax(P)],kr,wa,.0013,GO,ringsum=True); halshaut(L); haende(L); L.vorn=flaeche(Ku)
    # moon phases as buttons on the trim: crescent, half, full, half, crescent
    for i,y in enumerate((1.232,1.190,1.146,1.102,1.060)):
        x=float(li(y))-.027; o=np.array([x,y,float(L.vorn(x,y))-.002]); n=[-.12,.05,-1]
        if i==2: kugel(L,o,n,.0125,(GO,'#fbe7a8'),L.kw,flach=.35,rahmen=GO,rr=.16)
        else: L.knopf(o,np.array(n,float),.0105,B2,LEDER,.4); sichel(L,o+np.array([(-1 if i<2 else 1)*.0012,0,-.0022]),n,.0072 if i in(0,4) else .0060,GO,L.kw,dick=.24 if i in(0,4) else .52,auf=.7,dreh=0. if i<2 else np.pi)
    # cuffs: folded far back, light with a golden edge
    for sd in(1,-1):
        A=armring(L,sd); cu=lambda U,V:A(.375-.088*V,2*np.pi*U,.0385+.0125*V**.8+.0010*np.cos(2*np.pi*U*3)*V,1.02); L.bahn(cu,49,7,W1,F1,bw=lambda P,u,v:L.kw(P),dicke=.0034,um=True)
        for v in(0.,1.): L.rohr(cu(np.linspace(0,1,49),np.full(49,v)),.0021,GO,METALL,L.kw,n=6,m=90,line=.3)
        o=cu(np.array([.36]),np.array([.52]))[0]; n=einheit(o-A(np.array([.33]),np.array([2*np.pi*.36]),np.array([0.]))[0]); sichel(L,o+n*.004,n,.0125,GO,L.kw,dick=.26)
    # ---- Half cape over the left shoulder; the long part hangs free at the back
    e=lambda P,W,t,arm:(.0190*(1-arm)+arm*(.0140+.0190*ss(.03,.19,t))); Kc=huelle(L,e,k=34,taille=.0); P,T,N,W=Kc; wi=np.arctan2(L.armt(P)[1],P[:,2]); Kc=falten(Kc,.0046*np.cos(wi*9)*ss(.05,.19,t0(P))*ss(.35,.75,hu(W)))
    aw=lambda W:ss(.25,.75,hu(W)); saum=lambda P,W:aw(W)*(.195-t0(P))+(1-aw(W))*(P[:,1]-(1.262-.10*ss(.0,.06,P[:,2])-.35*np.maximum(0,ax(P)-.085))); lin=lambda P,W:-P[:,0]-.004-.052*ss(.02,-.04,P[:,2])+.0*P[:,1]; ob=lambda P,W:1.372-P[:,1]
    S=[lin,ob,saum]; lege(L,Kc,S,B3); P,T,N,W=stueck(Kc,*S); L.lege(P-N*.0030,T[:,::-1],-N,W,hx(F1),STOFF,.4)
    kante(L,Kc,[lin,ob,lambda P,W:.42-hu(W)],saum,wa,.0022,GO); kante(L,Kc,[lambda P,W:hu(W)-.6,lambda P,W:-P[:,0]],saum,lambda S:np.arctan2(L.armt(S)[1],S[:,2]),.0024,GO,ringsum=True); kante(L,Kc,[ob,saum,lambda P,W:-P[:,2]],lin,lambda S:S[:,1],.0018,GO)
    o=np.array([-.062,1.352,float(flaeche(Kc)(-.062,1.352))]); o[2]=min(o[2],-.052); kugel(L,o+[0,0,-.004],[-.35,.35,-1],.0150,('#8fa4e8','#f6efd8'),L.kw,flach=.6,rahmen=GO,rr=.24)
    vs=flaeche(Ku,2.); x=np.linspace(.098,-.030,30); q=np.linspace(0,1,30); [L.rohr(np.stack([x,y,[float(vs(a,b))-.005 for a,b in zip(x,y)]],1),.0021,GO,METALL,L.kw,n=6,m=60,line=.4) for h in(.030,.052) for y in[1.318-.056*q-h*np.sin(np.pi*q)]]; L.knopf(np.array([.098,1.320,float(vs(.098,1.320))-.002]),np.array([.35,.35,-1.]),.0095,GO,METALL,.5)      # cord from the right shoulder to the trim
    ys=np.array([1.330,1.24,1.14,1.03,.93,.83]); hr=lambda y,o:float(K[0][(np.abs(K[0][:,1]-y)<.012)&(np.abs(K[0][:,0]+.07)<.03)][:,2].max())+o; zb=np.array([hr(1.330,.006),max(hr(1.24,.016),hr(1.27,.014)),max(hr(1.24,.018),hr(1.14,.016)),.106,.140,.170]); zf=lambda y:pchip(ys[::-1],zb[::-1],y); ket=[(u,L.kette(f'cape{i}_','chest',np.stack([x+0*ys,ys,zb],1),steif=.30,luft=.55,schwer=1.25,rad=.012)) for i,(u,x) in enumerate(((.12,-.135),(.5,-.078),(.88,-.022)))]
    def cape(U,V): x=(-.118+.100*U)*(1-ss(0,.22,V))+(-.150+.146*U)*ss(0,.22,V)-.030*V*(1-U)+.010*V*U; y=1.335-.505*V-.050*V**2*(1-U)**1.5; return np.stack([x,y,zf(np.maximum(y,.83))-.022*np.clip((np.abs(x)-.09)/.07,0,1)**2*(1-V)+(.002+.013*V)*np.cos(U*13+.6)],-1)
    ab=len(L.parts); L.bahn(cape,45,30,B1,F1,ketten=ket,dicke=.0032,falt=1.,nach=[0,0,1.]); bemalt(L,ab,(.5,.5,1.,1.))
    bwc=lambda P:L.kettgew(P,ket[1][1],par=NAM.index('chest')); [L.rohr(cape(u,v)+[0,0,.001],.0022,GO,METALL,(lambda P,k=k:L.kettgew(P,ket[k][1],par=NAM.index('chest'))),n=6,m=90,line=.3) for u,v,k in((np.full(40,.995),np.linspace(0,1,40),2),(np.full(40,.005),np.linspace(0,1,40),0))]
    # ---- Coat tails: open at the front and back, lining folded out, moon phases along the hem (painted)
    R=Rock(L,[1.050,1.000,.96,.90,.80,.70,.60,.50],[.098,.118,.140,.166,.192,.210,.226,.236],[.072,.086,.104,.128,.158,.178,.194,.204],[-.030,-.017,-.008,.0,.004,.008,.012,.014],1.006,.540); un=lambda a:.553+.026*np.cos(a)
    we=lambda a,v:v**1.1*(.0100*np.cos(a*8.)+.003*np.cos(a*17+.8))
    for sd in(1,-1):
        vk=lambda v:sd*(.16+.34*v**.85); hk=lambda v:sd*(np.pi-.03-.10*v); q0,q1=1.62,1.60
        for l,r,feld,o in((vk,sd*q0,(0.,0.,.5,.5),.004),(sd*q1,hk,(.5,0.,1.,.5),.0)):
            ab=len(L.parts); R.lage(l,r,lambda a:1.012+0*a,un,o,B1,F1,nu=51,nv=26,welle=we,falt=1.); bemalt(L,ab,feld)
        v=np.linspace(0,1,50); [L.rohr(R.ort(f(v),1.010+(un(f(v))-1.010)*v,o+.003+we(f(v),v)),.0021,GO,METALL,R.bw,n=6,m=90,line=.3) for f,o in((vk,.004),(hk,.0))]; a=np.linspace(sd*.50,sd*(np.pi-.13),130); L.rohr(R.ort(a,un(a)+.002,.004+we(a,1.)),.0022,GO,METALL,R.bw,n=6,m=160,line=.3)
        R.lage(lambda v:sd*(.17+.34*v**.85),lambda v:sd*(.18+.34*v**.85+.36*v**1.4),lambda a:.965+0*a,lambda a:un(a)+.012,.010,F1,F1,nu=15,nv=20,welle=lambda a,v:we(a,v)+.004*np.sin(np.pi*v),line=.8)      # folded corner
    # leather belt, buckle as a full moon with a crescent
    R.lage(-np.pi,np.pi,lambda a:1.026+0*a,lambda a:.990+0*a,.0085,BR,BR2,nu=97,nv=4,line=.9); a=np.linspace(-np.pi,np.pi,121); [L.rohr(R.ort(a,y+0*a,.0112),.0014,GO,METALL,R.bw,n=5,m=140,line=.3) for y in(1.025,.991)]
    o=R.ort(0.,1.008,.0135); kugel(L,o,[0,0,-1],.0185,('#fff3cf','#e9c873'),R.bw,flach=.30,rahmen=GO,rr=.14); sichel(L,o+[0,0,-.004],[0,0,-1],.0290,GO,R.bw,dick=.17,auf=.8,dreh=-np.pi/2)
    # ---- Moon lantern at the left hip: handle, roof, cage, glowing sphere
    a=-1.02; o=R.ort(a,.988,.030); pk=o+np.stack([np.linspace(0,-.012,4),-np.array([0,.050,.105,.165]),np.linspace(0,-.004,4)],1); ids=L.kette('laterne','hips',pk,steif=.35,luft=.45,schwer=.80,rad=.020); kb=lambda P:L.kettgew(P,ids,par=1); w=np.linspace(0,2*np.pi,17)[:16]; M=pk[1]+[-.004,-.072,0]; rg=lambda r,y:np.stack([np.cos(w)*r,0*w+y,np.sin(w)*r],1)+M
    L.rohr(np.array([o+[0,.012,.0],o+[-.003,-.015,0],M+[0,.062,0]]),.0016,GO,METALL,kb,n=6,m=16,line=.3); v=np.linspace(-.35,np.pi+.35,30); L.rohr(M+np.stack([np.cos(v)*.020,.046+np.sin(v)*.018,0*v],1),.0017,GO,METALL,kb,n=6,m=40,line=.3)
    L.loft(np.array([rg(.030,.031),rg(.031,.034),rg(.021,.042),rg(.008,.050),rg(.004,.055)]),GO,METALL,kb,line=.6); L.loft(np.array([rg(.022,-.040),rg(.029,-.036),rg(.029,-.031),rg(.020,-.029)]),GO,METALL,kb,line=.6); L.loft(np.array([rg(.0225*np.sin(q),-.0225*np.cos(q)*1.15) for q in np.linspace(.08,np.pi-.08,11)]),'#fff0b8',GLUEH,kb,line=0.)
    for q in np.arange(6)*np.pi/3: d=np.array([np.cos(q),0,np.sin(q)]); L.rohr(np.array([M+d*.0275+[0,-.033,0],M+d*.0305,M+d*.0275+[0,.033,0]]),.0015,GO,METALL,kb,n=5,m=14,line=.3)
    # ---- Light trousers, high boots with cuffs
    Kh=huelle(L,lambda P,W,t,arm:.0058+.0035*np.exp(-((P[:,1]-.50)/.06)**2),k=16); lege(L,Kh,[lambda P,W:1.010-P[:,1],lambda P,W:P[:,1]-.36,rumpf],W1,falt=True)
    Schuh(L,[.066,.072,.0745,.0705,.0645,.0625,.0640,.0620,.0530,.0450,.0385,.0315,.0245,.0190],lambda P:np.where((P[:,1]<.006)[:,None],hx(BR2),hx(BR)),BR2,spitz=1.7,absatz=.012)
    y1=lambda P:.408+.030*ss(.0,-.05,P[:,2]); Kb=dicker(L,lambda P:.0068+.0050*ss(.14,.20,P[:,1])+.0060*ss(.32,.40,P[:,1])); lege(L,Kb,[lambda P,W:P[:,1]-.050,lambda P,W:.345-P[:,1]],BR,mat=LEDER); Ks=dicker(L,lambda P:.0170+.0050*ss(.33,.41,P[:,1])); lege(L,Ks,[lambda P,W:P[:,1]-.332,lambda P,W:y1(P)-P[:,1]],B1,mat=LEDER)
    sel=[lambda P,W:P[:,1]-.03,lambda P,W:.47-P[:,1]]; ringe(L,Ks,sel,[y1,.333],.0021,GO); ringe(L,dicker(L,.0140),sel,[.150],.0040,BR2,LEDER); P=L.K[0]
    for sd in(1,-1): fb=((NAM.index('lleg'+('R' if sd>0 else 'L')),0,0,0),(1,0,0,0)); m=(np.abs(P[:,0]-.083*sd)<.010)&(np.abs(P[:,1]-.375)<.012); o=np.array([.083*sd,.374,P[m][:,2].min()-.0255]); sichel(L,o,[0,.05,-1],.0165,GO,fb,dick=.26,dreh=np.pi/2)
    L.P=np.vstack([L.P,K[0],cape(*np.meshgrid(np.linspace(0,1,20),np.linspace(0,1,40))).reshape(-1,3)]); n0=len(K[0])+800; gasthaar.luna(L); L.P=L.P[:-n0]; L.koll=huellen(L)+[['hips',-.05,.90,.012,.05,.90,.012,.118]]; return L
def windrad(L,o,n,r,farben,bw,dreh=.2):
    """paper pinwheel: four folded blades and a button"""
    n=einheit(np.asarray(n,float)); up=einheit(np.array([0,1.,0])-n*n[1]); a=np.cross(up,n); e=lambda w,q,h:o+(a*np.cos(w)+up*np.sin(w))*r*q+n*r*h
    for i in range(4):
        w=i*np.pi/2+dreh; F=hx(farben[i%len(farben)])
        for tri,c in(((e(w,0,.06),e(w,1.,.05),e(w+.72,.98,.16)),F),((e(w,0,.10),e(w+.72,.98,.17),e(w+.62,.42,.36)),F*.86+.0),((e(w,0,.16),e(w+.62,.42,.36),e(w+.10,.30,.30)),F*.95)):
            P=np.array(tri); m=einheit(np.cross(P[1]-P[0],P[2]-P[0])); m=m if m@n>0 else -m; T=np.array([[0,1,2]]) if np.cross(P[1]-P[0],P[2]-P[0])@n>0 else np.array([[0,2,1]]); L.add(P,T,np.array([m]*3),c,STOFF,*bw,line=.5); L.add(P-m*.0006,T[:,::-1],np.array([-m]*3),c*.8,STOFF,*bw,line=0.)
    kugel(L,o+n*r*.30,n,r*.17,(ME,'#ffe7a6'),bw,flach=.7,line=.4)
def emi():
    L=Kleid(); L.haut=hx('#ffe6d6'); L.kopf=.965; L.kopf2(); J=L.J; H1,H2='#fbf3e2','#d8c9ae'; G1,G2='#4e8f63','#2f6247'; G3='#7fbf86'; S1,S2='#efb43e','#c98a26'; D1,D2='#3f5f7c','#2a4159'; BR,BR2='#8a5a38','#5b3823'
    rumpf=lambda P,W:.30-hu(W); t0=lambda P:L.armt(P)[0]
    # ---- Shirt: sleeves rolled up above the elbow
    K=huelle(L,lambda P,W,t,arm:.0062*(1-arm)+arm*(.0085+.0135*np.exp(-((t-.12)/.07)**2)),k=22); P,T,N,W=K; t=t0(P); aw=ss(.35,.75,hu(W)); wi=np.arctan2(L.armt(P)[1],P[:,2]); K=falten(K,(.0030*np.cos(wi*9)*np.exp(-((t-.03)/.03)**2)+.0036*np.cos(wi*10+1)*np.exp(-((t-.185)/.03)**2)+.0024*grat(np.pi*(t/.05+.4*np.sin(wi)))**2*np.exp(-((t-.12)/.05)**2))*aw,8)
    hoch=lambda P:1.360+.030*ss(-.030,.030,P[:,2]); lege(L,K,[lambda P,W:hoch(P)-P[:,1],lambda P,W:np.where(hu(W)>.3,.205-t0(P),1.),lambda P,W:P[:,1]-.992],H1,falt=True); halshaut(L); haende(L,.165)
    for sd in(1,-1):
        A=armring(L,sd)
        for i,(t1,r) in enumerate(((.182,.0455),(.198,.0475),(.213,.0455))): cu=lambda U,V:A(t1+.020*(V-.5)+.004*np.sin(2*np.pi*U+i),2*np.pi*U,r+.0040*np.sin(np.pi*V)+.0012*np.cos(2*np.pi*U*5+i*2),1.0); L.bahn(cu,49,6,H1,H2,bw=lambda P,u,v:L.kw(P),dicke=.0030,um=True,line=.8)
        # leather bracelet with a brass rivet
        cu=lambda U,V:A(.352+.040*V,2*np.pi*U,.0290-.0024*V+.0008*np.cos(np.pi*(2*V-1)),1.04); L.bahn(cu,41,5,BR,BR2,bw=lambda P,u,v:L.kw(P),dicke=.0034,um=True,mat=LEDER,line=.8)
        for u in(.30,.42): o=cu(np.array([u]),np.array([.5]))[0]; n=einheit(o-A(np.array([.372]),np.array([2*np.pi*u]),np.array([0.]))[0]); L.knopf(o+n*.0016,n,.0052,ME,METALL,.4)
    # ---- Vest: V-neck, armholes, mustard yellow trim
    Kv=huelle(L,lambda P,W,t,arm:.0125*(1-arm)+.007*arm,k=30,taille=.10); vau=lambda P,W:np.where(P[:,2]<.0,ax(P)-.62*(P[:,1]-1.225),1.); rand=lambda P,W:np.minimum(np.interp(P[:,1],[1.0,1.15,1.20,1.26,1.32,1.38],[.30,.22,.116,.098,.090,.076])-ax(P),(.28-hu(W))*.12); hin=lambda P,W:1.366+.022*ss(-.02,.03,P[:,2])-P[:,1]; un=lambda P,W:P[:,1]-1.000; V=[rumpf,vau,rand,hin,un]
    lege(L,Kv,V,G1,falt=True); lege(L,Kv,V+[lambda P,W:.024-ax(P)+.62*np.maximum(0,P[:,1]-1.225),lambda P,W:-P[:,2]],G2) if 0 else None
    for sd in(1,-1): kante(L,Kv,[rumpf,rand,hin,lambda P,W:P[:,0]*sd,lambda P,W:-P[:,2]-.004],vau,lambda S:S[:,1],.0026,S1,mat=STOFF); kante(L,Kv,[rumpf,un,hin,lambda P,W:P[:,0]*sd-.02,lambda P,W:P[:,1]-1.17],rand,lambda S:(lambda w:np.where(w<-np.pi/2,w+2*np.pi,w))(np.arctan2(S[:,1]-1.24,-S[:,2])),.0022,S1,mat=STOFF)
    L.vorn=flaeche(Kv); mitte=lambda y:float(L.vorn(0,y))
    y=np.linspace(1.225,1.035,24); L.rohr(np.stack([0*y+.004,y,[mitte(q)-.0006 for q in y]],1),.0012,G2,STOFF,L.kw,n=5,m=40,line=.4)
    for y in(1.205,1.158,1.112,1.066): L.knopf(np.array([-.008,y,mitte(y)-.0012]),np.array([0,0,-1.]),.0078,ME,METALL,.5)
    # patch pocket with a brush
    vz=lambda x,y,o:np.stack([x,y,L.vorn(x,y)-o],-1); L.bahn(lambda U,V_:vz(-.092+.052*U,1.205-.052*V_-.006*np.sin(np.pi*U)*V_,.0030),9,8,G2,G2,bw=lambda P,u,v:L.kw(P),dicke=.0030,line=.8); L.bahn(lambda U,V_:vz(-.094+.056*U,1.208-.016*V_-.007*np.sin(np.pi*U)*V_,.0064),9,5,S1,S2,bw=lambda P,u,v:L.kw(P),dicke=.0026,line=.8)
    p=vz(np.array([-.080,-.078,-.075]),np.array([1.200,1.232,1.262]),np.array([.004,.007,.012])); L.rohr(p,.0030,'#c98f58',LEDER,L.kw,n=7,m=12,line=.6); L.rohr(np.array([p[2],p[2]+[.0015,.010,-.0015],p[2]+[.003,.024,-.003]]),np.array([.0040,.0058,.0010]),'#f3e4c4',STOFF,L.kw,n=8,m=14,line=.6)
    # ---- Neckerchief: triangle on the back, knotted in front
    Kt=huelle(L,lambda P,W,t,arm:.0160+0*t,k=34,taille=0.); tb=lambda P,W:1.392+.020*ss(-.03,.03,P[:,2])-P[:,1]; dq=lambda P,W:ss(-.02,.02,P[:,2])*(P[:,1]-(1.200+1.72*ax(P)))+(1-ss(-.02,.02,P[:,2]))*(P[:,1]-(1.290+1.02*ax(P)))
    lege(L,Kt,[rumpf,dq,tb],S1,falt=True); kante(L,Kt,[rumpf,tb],dq,lambda S:np.arctan2(S[:,0],-(S[:,2]+.0)),.0020,H1,mat=STOFF,ringsum=True)
    top=lambda a:1.386+.022*ss(20,120,a); L.bahn(lambda U,V_:(lambda a,q:np.stack([q*np.sin(a),top(np.abs(np.degrees(a)))+.010*np.sin(np.pi*V_)-.026*V_+.002*np.cos(a*7),.001-q*np.cos(a)],-1))((2*U-1)*np.pi,.0465+.0200*V_**1.2),65,8,S1,S2,bw=lambda P,u,v:L.kw(P),dicke=.0050,um=True)      # roll around the neck
    zk=float(flaeche(Kt)(0,1.318))-.008; o=np.array([0,1.322,zk]); L.loft(np.array([o+np.stack([.0155*q*SG(np.cos(w),.8),.0130*q*SG(np.sin(w),.8),0*w+z],1) for w in[np.linspace(0,2*np.pi,18,endpoint=False)] for z,q in((.006,.7),(-.002,1.),(-.009,.85),(-.013,.3))]),S1,STOFF,L.kw)
    for sd in(1,-1):
        pk=o+np.array([[sd*(.007+.044*q),-.006-.058*q,-.002-.010*q] for q in(0,.5,1.)]); ids=L.kette('tuch'+('R' if sd>0 else 'L'),'chest',pk,steif=.55,luft=.45,schwer=.40,rad=.010)
        def zip_(U,V_): c=2*U-1; b=(.006+.021*V_)*(1-ss(.62,1.,V_)*(.5+.5*c*sd)); q=V_*1.12; return o+np.stack([sd*(.007+.044*q)+c*b,-.006-.058*q+.012*c*sd*V_,-.002-.012*q+.004*np.cos(c*3+V_*4)],-1)
        L.bahn(zip_,11,14,S1,S2,ketten=[(0.,ids),(1.,ids)],dicke=.0030)
    # ---- Baggy drill trousers, gathered at the knee
    Nk=L.K[2]; auss=lambda P:.40+.60*ss(-.35,.45,Nk[:,0]*np.sign(P[:,0])); Kh=huelle(L,lambda P,W,t,arm:.0075+.050*np.sin(np.pi*np.clip((P[:,1]-.420)/.55,0,1))**.62*auss(P)*np.interp(P[:,1],[.42,.52,.75,.97],[1.05,1.15,.70,.2]),k=20); P,T,N,W=Kh; sx=np.sign(P[:,0]); wb=np.arctan2(P[:,0]*sx-.085,-(P[:,2]-.01)); Kh=falten(Kh,.0050*np.cos(wb*9+sx)*(np.exp(-((P[:,1]-.500)/.040)**2)*ss(.445,.475,P[:,1])+.55*np.exp(-((P[:,1]-.90)/.07)**2)),3)
    lege(L,Kh,[lambda P,W:1.012-P[:,1],lambda P,W:P[:,1]-.432,rumpf],D1,falt=True); Kn=dicker(L,.0165); lege(L,Kn,[lambda P,W:P[:,1]-.405,lambda P,W:.446-P[:,1]],D2); ringe(L,Kn,[lambda P,W:P[:,1]-.36,lambda P,W:.48-P[:,1]],[.406],.0016,S1,STOFF)
    # ---- Four tails like windmill sails (lattice painted on), belt with pouches and hand brush
    R=Rock(L,[1.050,1.000,.96,.90,.80,.70,.60],[.106,.128,.152,.184,.214,.232,.244],[.078,.094,.114,.146,.176,.194,.206],[-.030,-.017,-.008,.0,.004,.006,.007],1.010,.640)
    for c0,b,yu in((.74,.50,.735),(-.74,.50,.735),(2.36,.58,.665),(-2.36,.58,.665)):
        sg=np.sign(c0); br=lambda v:b*(.66+.42*v); sa=lambda a,c0=c0,b=b,yu=yu,sg=sg:yu+.060*np.clip((a-c0)*sg/(b*1.08)*.5+.5,0,1); we=lambda a,v:.012*v+.006*v*np.cos((a-c0)*7); ab=len(L.parts); R.lage(lambda v:c0-sg*br(v),lambda v:c0+sg*br(v),lambda a:1.012+0*a,sa,.004,G1,S1,nu=33,nv=20,welle=we,falt=1.); bemalt(L,ab,(0.,0.,.75,1.))
        v=np.linspace(0,1,36); [L.rohr(R.ort(c0+s2*sg*br(v),1.012+(sa(c0+s2*sg*br(v))-1.012)*v,.006+we(c0+s2*sg*br(v),v)),.0024,S1,STOFF,R.bw,n=6,m=60,line=.5) for s2 in(1,-1)]; a=np.linspace(c0-br(1.),c0+br(1.),60); L.rohr(R.ort(a,sa(a)+.001,.006+we(a,1.)),.0024,S1,STOFF,R.bw,n=6,m=80,line=.5)
    R.lage(-np.pi,np.pi,lambda a:1.030+0*a,lambda a:.990+0*a,.0090,BR,BR2,nu=97,nv=4,mat=LEDER,line=.9)
    o=R.ort(0.,1.010,.0140); w=np.linspace(0,2*np.pi,33); L.rohr(o+np.stack([.021*SG(np.cos(w),.6),.0185*SG(np.sin(w),.6),0*w],1),.0030,ME,METALL,R.bw,n=7,m=60,line=.4); L.rohr(np.array([o+[-.002,.0,-.001],o+[.022,0,-.001]]),.0022,ME,METALL,R.bw,n=6,m=6,line=.3)
    def tasche(a,y,b,h,t):
        n=np.array([np.sin(a),0,-np.cos(a)]); q=np.array([np.cos(a),0,np.sin(a)]); o=R.ort(a,y,.012); w=np.linspace(0,2*np.pi,20,endpoint=False); pr=lambda z,s,f=BR:np.stack([o+q*(b*s*SG(np.cos(x),.5))+np.array([0,1.,0])*(h*s*SG(np.sin(x),.5)-(1-s)*0)+n*z for x in w]); L.loft(np.array([pr(-.004,.96),pr(t*.5,1.),pr(t*.92,.93),pr(t,.72)]),BR,LEDER,R.bw,line=.9)
        L.bahn(lambda U,V_:o+q*((2*U-1)*b*1.06)[...,None]+np.array([0,1.,0])*(h*1.04-h*(1.02-.30*(2*U-1)**2)*V_)[...,None]+n*((-.002+(t+.006)*ss(0,.22,V_)))[...,None],11,9,BR2,BR2,bw=lambda P,u,v:R.bw(P),dicke=.0030,mat=LEDER,line=.8); L.knopf(o+n*(t+.0065)-np.array([0,h*.02,0]),n,.0062,ME,METALL,.4,R.bw)
    tasche(1.32,.972,.030,.034,.026); tasche(1.86,.966,.026,.030,.024); tasche(-2.62,.972,.032,.030,.022)
    a=-1.22; o=R.ort(a,.990,.026); pk=o+np.array([[0,0,0],[-.006,-.060,0],[-.010,-.120,0],[-.012,-.180,0]]); ids=L.kette('besen','hips',pk,steif=.40,luft=.45,schwer=.70,rad=.016); kb=lambda P:L.kettgew(P,ids,par=1)      # hand brush
    L.rohr(np.array([o+[0,.016,.0],o+[-.004,.0,-.0],o+[-.004,-.016,0]]),.0018,BR2,LEDER,kb,n=5,m=8,line=.4); L.rohr(np.array([o+[-.003,-.008,0],pk[1]+[0,-.004,0],pk[1]+[-.003,-.030,0]]),np.array([.0052,.0062,.0078]),'#c98f58',LEDER,kb,n=9,m=14,line=.6)
    w=np.linspace(0,2*np.pi,22,endpoint=False); n=np.array([np.sin(a),0,-np.cos(a)]); q=np.array([np.cos(a),0,np.sin(a)]); bo=pk[1]+[-.003,-.028,0]; bue=lambda y,b,t,z=0.:np.stack([bo+q*(b*SG(np.cos(x),.7)*(1+z*np.cos(x*11)))+n*(t*SG(np.sin(x),.7))+np.array([0,y,0]) for x in w])
    L.loft(np.array([bue(.0,.010,.008),bue(-.008,.018,.011),bue(-.020,.020,.012)]),S2,STOFF,kb,line=.7); L.loft(np.array([bue(-.019,.019,.011),bue(-.045,.027,.014,.05),bue(-.075,.034,.016,.09),bue(-.082,.030,.013,.10)]),lambda P:hx('#ecd08c')*(1-.22*(np.cos((P-bo)@q*900)>.2))[:,None],STOFF,kb,line=.8)
    L.tuch['dick']=.022
    # ---- Striped stockings, lace-up boots with a folded rim
    P,T,N,W=L.teil(lambda P,W:.425-P[:,1],lambda P,W:P[:,1]-.08); L.lege(P+N*.0030,T,N,W,hx(H1),STOFF,uv=np.stack([.875+0*P[:,1],np.clip((P[:,1]-.05)/.40,0,1)],1),uv2=1.)
    sh=Schuh(L,[.070,.078,.0800,.0745,.0670,.0630,.0640,.0620,.0550,.0480,.0420,.0350,.0270,.0205],lambda P:np.where((P[:,2]<-.096)[:,None],hx(BR2),hx(BR)),'#3d2a20',spitz=1.0,absatz=.008)
    y1=lambda P:.176+.014*ss(-.02,.04,P[:,2]); lege(L,dicker(L,.0078),[lambda P,W:P[:,1]-.050,lambda P,W:.165-P[:,1]],BR,mat=LEDER); Ks=dicker(L,lambda P:.0130+.0060*ss(.15,.18,P[:,1])); lege(L,Ks,[lambda P,W:P[:,1]-.146,lambda P,W:y1(P)-P[:,1]],S1); ringe(L,Ks,[lambda P,W:P[:,1]-.12,lambda P,W:.22-P[:,1]],[.147],.0016,S2,STOFF)
    for sd in(1,-1):
        for z0,z1 in((-.060,-.068),(-.044,-.052),(-.074,-.082)): u=np.linspace(np.pi*.34,np.pi*.66,9); [L.rohr(sh.spann(np.linspace(z0,z1,9)[::s2],u,.0022)*[sd,1,1],.0017,H1,STOFF,sh.bw(sd),n=5,m=16,line=.3) for s2 in(1,-1)]
    L.P=np.vstack([L.P,Kt[0]]); gasthaar.emi(L); L.P=L.P[:-len(Kt[0])]; L.koll=huellen(L); return L
ALLE={'luna':(luna,dict(augen=[.0390,.0830,.0285,.1130],gr=1.14,fein=1.,rot=.30)),'emi':(emi,dict(augen=[.0385,.0820,.0280,.1120],gr=1.12,fein=1.,rot=.7))}
if __name__=='__main__':
    for n in sys.argv[1:] or ALLE: f,g=ALLE[n]; hebe(f(),n,**g)
