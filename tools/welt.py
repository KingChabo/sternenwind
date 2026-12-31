"""Maps on a 1 m grid: heights, regions, paths, places, plants, contents. welt.py haupt (5120 m) -> assets/world/, welt.py selun | solmar (2048 m) -> assets/world/<name>/"""
import numpy as np, json, zlib, os, sys, time, heapq
from numba import njit, prange
from scipy import ndimage as ni
ART=sys.argv[1] if len(sys.argv)>1 else 'haupt'; WELT={'haupt':0,'selun':1,'solmar':2}[ART]; OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','world',*([] if WELT==0 else [ART])); os.makedirs(OUT,exist_ok=True); N=[5120,2048,2048][WELT]; HALF=N/2.
T0=time.time(); log=lambda *a:print('%5.1f s'%(time.time()-T0),*a,flush=True)
@njit(fastmath=True,cache=True)
def hsh(i,j,s): n=(i*374761393+j*668265263+s*1274126177)&0xffffffff; n=((n^(n>>13))*1274126177)&0xffffffff; return ((n^(n>>16))&0xffffff)/16777215.
@njit(fastmath=True,cache=True)
def vn(x,y,s):
    i=int(np.floor(x)); j=int(np.floor(y)); f=x-i; g=y-j; f=f*f*f*(f*(f*6-15)+10); g=g*g*g*(g*(g*6-15)+10); a=hsh(i,j,s); b=hsh(i+1,j,s); c=hsh(i,j+1,s); d=hsh(i+1,j+1,s); return (a+(b-a)*f+(c-a)*g+(a-b-c+d)*f*g)*2-1
@njit(fastmath=True,cache=True)
def fbm(x,y,s,o):
    r=0.;a=.5
    for k in range(o): r+=a*vn(x,y,s+k*17); q=x*1.6-y*1.2; y=x*1.2+y*1.6; x=q+3.1; a*=.5
    return r
@njit(fastmath=True,cache=True)
def ridge(x,y,s,o):
    r=0.;a=.5;w=1.
    for k in range(o): n=1-abs(vn(x,y,s+k*17)); n=n*n*w; r+=a*n; w=min(1.,n*1.6); q=x*1.6-y*1.2; y=x*1.2+y*1.6; x=q+7.3; a*=.5
    return r
@njit(fastmath=True,cache=True)
def sst(a,b,x): t=min(1.,max(0.,(x-a)/(b-a))); return t*t*(3-2*t)
@njit(fastmath=True,cache=True)
def zellen(x,y,s):
    """rock needles: nearest cell core -> distance, random value"""
    i=int(np.floor(x)); j=int(np.floor(y)); b=9.; r=0.
    for u in range(-1,2):
        for v in range(-1,2):
            p=i+u+.2+.6*hsh(i+u,j+v,s); q=j+v+.2+.6*hsh(i+u,j+v,s+5); d=(p-x)**2+(q-y)**2
            if d<b: b=d; r=hsh(i+u,j+v,s+9)
    return np.sqrt(b),r
def P(x,z):
    """main map: the valley stays, everything further out moves outward (makes room for new things)"""
    if WELT: return x,z
    q=np.hypot(x,z); u=min(1.,max(0.,(q-620)/630)); f=1+.25*u*u*(3-2*u); return round(x*f,1),round(z*f,1)
FERN=9e5      # this area does not exist in this world
CEN=[np.array([P(60.,380.),P(1180.,420.),P(-1170.,300.),P(-330.,-1080.),P(1080.,-900.)]),np.array([[30.,420.],[-440.,-190.],[FERN,FERN],[440.,-250.],[FERN,FERN]]),np.array([[440.,-150.],[FERN,FERN],[-20.,420.],[FERN,FERN],[-440.,-250.]])][WELT]     # Linden Rose Gold Frost Ember
@njit(fastmath=True,cache=True)
def stufe(h,st,k):
    """terraces: flat steps, steep edges"""
    q=h/st; f=np.floor(q); t=q-f; return (f+t*(1-k)+k*sst(.62,.94,t))*st
@njit(parallel=True,fastmath=True,cache=True)
def gelaende(N,WELT,CEN,VUL):
    H=np.zeros((N,N),np.float32); R=np.zeros((N,N,5),np.float32); HALF=N/2.; wa=230. if WELT==0 else 110.; wb=620. if WELT==0 else 180.; rad=2140. if WELT==0 else 850.; rf=420. if WELT==0 else 190.
    for j in prange(N):
        for i in range(N):
            x=i-HALF; z=j-HALF; wx=x+fbm(x/420,z/420,3,4)*wa+fbm(x/1100,z/1100,5,2)*wb; wz=z+fbm(x/420,z/420,31,4)*wa+fbm(x/1100,z/1100,35,2)*wb; w=np.zeros(5); m=1e9
            for k in range(5): w[k]=np.hypot(wx-CEN[k,0],(wz-CEN[k,1])*(1.0)); m=min(m,w[k])
            t=0.
            for k in range(5): w[k]=np.exp(-(w[k]-m)/62.); t+=w[k]
            for k in range(5): w[k]/=t; R[j,i,k]=w[k]
            # coast
            a=np.arctan2(z,x); rr=np.hypot(x,z); k=rad+fbm(np.cos(a)*2.2+5+WELT*9,np.sin(a)*2.2,77,4)*rf+fbm(x/120,z/120,78,3)*46; land=sst(k,k-(300. if WELT==0 else 170.),rr); strand=sst(k+20,k-70,rr)
            b=fbm(x/330,z/330,11,5); c=fbm(x/90,z/90,12,4)
            if WELT==0:
                h0=30+b*42+c*7; h0=stufe(h0,13.,.75*sst(.05,.35,fbm(x/210,z/210,14,3)+.15))
                h1=58+b*62+fbm(x/170,z/170,21,4)*34; h1=stufe(h1,17.,.88)
                d,rn=zellen(wx/118,wz/118,41); hoch=sst(.36,.20,d+.05*fbm(x/22,z/22,43,3)); nad=(58+120*rn)*hoch*(rn>.30); nad*=1-.12*sst(.2,.0,d)*(vn(x/16,z/16,44)); h2=24+b*24+c*6+nad+max(0.,fbm(x/260,z/260,45,4))*70; h2=max(h2,stufe(h2,24.,.55))
                g=ridge(x/520,z/520,51,6); h3=95+g*g*560*sst(-640,-1110,z)+g*110+b*40; h3=stufe(h3+fbm(x/150,z/150,53,4)*46,43.,.40)
                vd=np.hypot(x-VUL[0],z-VUL[1]); kegel=330*np.exp(-(vd/330.)**1.35)-150*sst(130,60,vd); h4=46+ridge(x/240,z/240,61,5)*74+kegel+b*20; h4=stufe(h4,15.,.6*sst(330,520,vd))
            elif WELT==1:      # Selun: crater meadows, dream hills, crystal needles
                d,rn=zellen(wx/210,wz/210,141); tief=.20+.10*rn; ring=np.exp(-((d-tief)/.055)**2)*(9+13*rn)-(7+9*rn)*sst(tief,tief*.45,d); h0=34+b*26+c*5+ring*(rn>.25)
                h1=62+b*58+fbm(x/150,z/150,121,4)*30; h1=stufe(h1,15.,.86); h2=h0
                d3,r3=zellen(wx/84,wz/84,143); na3=(26+92*r3)*sst(.33,.16,d3+.05*fbm(x/18,z/18,145,3))*(r3>.38); h3=58+b*34+c*8+na3+max(0.,fbm(x/210,z/210,146,4))*60; h3=stufe(h3,19.,.45); h4=h0
            else:              # Solmar: table mountains, canyons, oasis
                q=fbm(x/270,z/270,161,5)+.05*fbm(x/40,z/40,162,3); tafel=54*sst(.03,.085,q)+46*sst(.20,.245,q)+38*sst(.34,.375,q); d,rn=zellen(wx/96,wz/96,163); nad=(44+76*rn)*sst(.24,.14,d+.05*fbm(x/20,z/20,164,3))*(rn>.55); h2=30+b*16+c*5+max(tafel,nad)
                q4=abs(fbm(x/230,z/230,171,5)); h4=112+b*26-84*sst(.115,.045,q4)+c*4; h4=stufe(h4,16.,.55); h0=24+b*22+c*6; h0=stufe(h0,11.,.5); h1=h0; h3=h0
            h=h0*w[0]+h1*w[1]+h2*w[2]+h3*w[3]+h4*w[4]
            H[j,i]=(h*(.12+.88*land)+2.5)*strand-42*(1-strand)
    return H,R
log('terrain'); VUL=P(900.,-930.); H,R=gelaende(N,WELT,CEN,np.array(VUL))
X=np.arange(N)-HALF
def fl(x,z,r=6): i,j=int(x+HALF),int(z+HALF); return float(H[max(j-r,0):j+r+1,max(i-r,0):i+r+1].mean())
def kreis(x,z,r):
    i0,i1=int(max(x+HALF-r,0)),int(min(x+HALF+r+1,N)); j0,j1=int(max(z+HALF-r,0)),int(min(z+HALF+r+1,N)); s=np.s_[j0:j1,i0:i1]; return s,np.hypot(X[i0:i1][None]-x,X[j0:j1][:,None]-z)
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
FEST=np.zeros((N,N),np.float32)      # nothing big grows here
def platz(x,z,r,rand,y=None,frei=1.):
    y=fl(x,z,int(r*.7)) if y is None else y; s,d=kreis(x,z,r+rand); w=sm(r+rand,r,d); H[s]=H[s]*(1-w)+y*w; FEST[s]=np.maximum(FEST[s],sm(r+rand*.3,r,d)*frei); return y
def see(x,z,rx,y,tief):
    s,d=kreis(x,z,rx*1.7); a=np.arctan2(X[s[0]][:,None]-z,X[s[1]][None]-x); q=rx*(1+.16*np.sin(3*a+1)+.10*np.sin(5*a+2)+.06*np.sin(9*a)); w=sm(q*1.55,q*.98,d); h=H[s]; boden=y-tief*sm(q*1.0,q*.35,d)+1.3*sm(q*.92,q*1.12,d); H[s]=h*(1-w)+boden*w; return [x,z,rx*1.32,y]
# ---- Places. art: dorf village, saeule pillar, boss, schrein shrine, ruine ruin, turm tower, pavillon pavilion
log('Orte'); O={}
def ort(k,x,z,r,art,name,platz_=None,**kw):
    x,z=P(x,z); O[k]=dict(x=x,z=z,r=r,art=art,name=name,**kw)
    if platz_: O[k]['y']=platz(x,z,platz_[0],platz_[1],None if len(platz_)<3 else fl(x,z,30)+platz_[2])
if WELT==0:
    s_=lambda x,z,rx,dy,tief: see(*P(x,z),rx,fl(*P(x,z),30)+dy,tief)
    seen=[see(235,140,150,22.,11),s_(1010,640,62,-2,5),s_(-960,520,70,-4,6),s_(-560,-760,95,-5,8),s_(560,-420,80,-4,7),s_(1330,60,70,-4,6)]
    O['windheim']=dict(x=-120,z=560,r=92,art='dorf',name='Windheim'); O['windheim']['y']=platz(-120,560,88,60,fl(-120,560,40))
    O['lindenhuegel']=dict(x=60,z=300,r=20,art='baum',name='Star Linden'); s,d=kreis(60,300,120); H[s]+=26*np.exp(-(d/52)**2); O['lindenhuegel']['y']=platz(60,300,13,16)
    ort('titan',520,330,44,'boss','Ruin of the Elder Titan',(42,30),boss='titan'); ort('rosenschrein',1300,250,46,'schrein','Rose Shrine',(44,46,10)); ort('rosenarena',1130,820,36,'boss','Moon Garden',(36,30),boss='magier'); ort('goldpavillon',-1290,200,36,'pavillon','Gilded Pavilion',(34,34,24)); ort('goldarena',-1010,20,34,'boss','Wolf Gorge',(34,28),boss='wolf')
    ort('sternwarte',-300,-1210,46,'turm','Old Observatory',(46,70,0)); ort('frostarena',-560,-1010,40,'boss','Glacier Basin',(40,46),boss='frosttitan'); ort('krater',900,-930,62,'boss','Ember Crater',(62,26,0),boss='glutritter'); ort('schmiede',1240,-640,30,'ruine','Abandoned Forge',(30,30))
    O['aeris']=dict(x=40,z=-240,r=90,art='insel',name='Aeris',y=430.); ort('aufwind',40,-240,24,'aufwind','Pillar of the Wind',(24,30))
    ort('tor_selun',330,610,15,'tor','Moon Gate',(13,14),nach='selun'); ort('tor_solmar',-440,470,15,'tor','Evening Gate',(13,14),nach='solmar')
    RU=[(-420,220),(420,760),(820,120),(1480,620),(-760,640),(-1450,560),(-900,-420),(120,-780),(-780,-1300),(1400,-640),(640,-1150),(300,-460),(-300,960),(130,1130),(820,960),(-1120,820),(-1330,-250),(-560,-480),(330,-1250),(1500,-300),(1560,120)]
    SAE=[('Windheim',-60,640),('Lakeshore',90,20),('East Meadows',560,520),('Rose Gate',860,430),('Shrine Hill',1240,360),('Rose Grove South Coast',1080,980),('Gold Pass',-700,330),('Pinewood',-1150,430),('Pavilion View',-1210,120),('Frost Gate',-260,-560),('Glacier Lake',-660,-880),('Observatory',-230,-1130),('Ash Field',700,-480),('Crater Rim',1030,-720),('Pillar of the Wind',80,-190),('South Meadows',-60,1010),('West Cliffs',-1420,480),('Pearl Bay',1500,430),('Ice Ridge',-900,-1120),('Ash Coast',1330,-780)]
    VERB=(('windheim','saeule0'),('windheim','lindenhuegel'),('lindenhuegel','saeule1'),('windheim','saeule2'),('saeule2','titan'),('saeule2','saeule3'),('saeule3','rosenschrein'),('saeule3','rosenarena'),('rosenarena','saeule5'),('windheim','saeule6'),('saeule6','saeule7'),('saeule7','goldpavillon'),('saeule7','saeule8'),('saeule8','goldarena'),('saeule1','aufwind'),('aufwind','saeule9'),('saeule9','sternwarte'),('saeule9','saeule10'),('saeule10','frostarena'),('aufwind','saeule12'),('saeule12','schmiede'),('schmiede','saeule13'),('saeule13','krater'),('saeule0','saeule15'),('saeule7','saeule16'),('rosenschrein','saeule17'),('frostarena','saeule18'),('schmiede','saeule19'),('saeule2','tor_selun'),('windheim','tor_solmar'))
elif WELT==1:
    seen=[see(60,110,125,fl(60,110,60)-4,9),see(-560,60,52,fl(-560,60,30)-3,5)]
    ort('tor_haupt',0,700,15,'tor','Gate to Aeris',(14,16),nach='haupt'); ort('mondarena',20,-610,44,'boss','Throne of Silence',(42,34),boss='mondriese'); ort('traumschrein',-520,-330,46,'schrein','Dream Shrine',(44,40,8)); ort('mondwarte',520,-380,46,'turm','Moon Observatory',(46,50,0))
    RU=[(-250,560),(300,520),(-300,-40),(360,140),(-110,-420),(250,-430),(640,-60)]
    SAE=[('Moon Shore',40,650),('Silver Meadow',-200,330),('Mirror Lake',210,190),('Dream Grove',-420,-120),('Crystal Field',430,-190),('Throne Road',10,-500)]
    VERB=(('tor_haupt','saeule0'),('saeule0','saeule1'),('saeule0','saeule2'),('saeule1','saeule3'),('saeule3','traumschrein'),('saeule2','saeule4'),('saeule4','mondwarte'),('saeule3','saeule5'),('saeule4','saeule5'),('saeule5','mondarena'))
else:
    seen=[see(430,-120,105,fl(430,-120,60)-3,8),see(520,140,50,fl(520,140,30)-3,5)]
    ort('tor_haupt',0,700,15,'tor','Gate to Aeris',(14,16),nach='haupt'); ort('sonnenarena',-40,-600,44,'boss','Sun Throne',(42,34),boss='sonnenkoloss'); ort('oase',540,-330,36,'pavillon','Oasis Pavilion',(34,34,6)); ort('schmiede',-540,-60,30,'ruine','Ember Forge',(28,28))
    RU=[(-260,540),(280,560),(120,120),(-330,150),(-620,-330),(240,-430),(-250,-420)]
    SAE=[('Evening Shore',40,650),('Saffron Steppe',-190,360),('Table Mountains',200,330),('Ember Canyon',-430,-200),('Oasis',330,-240),('Throne Road',-30,-480)]
    VERB=(('tor_haupt','saeule0'),('saeule0','saeule1'),('saeule0','saeule2'),('saeule1','saeule3'),('saeule3','schmiede'),('saeule2','saeule4'),('saeule4','oase'),('saeule3','saeule5'),('saeule4','saeule5'),('saeule5','sonnenarena'))
for i,(x,z) in enumerate(RU): ort('ruine%d'%i,x,z,17,'ruine','',(16,18))
for i,(n,x,z) in enumerate(SAE): ort('saeule%d'%i,x,z,6,'saeule',n,(7,12))
# ---- Paths: cheapest lines on an 8 m grid
log('Wege'); G=8; h8=ni.zoom(ni.gaussian_filter(H,4)[::1,::1][G//2::G,G//2::G],1); M=h8.shape[0]; weg=np.zeros((N,N),np.float32); wege=[]
nutz=np.ones_like(h8)
@njit(cache=True)
def suche(h8,nutz,s0,s1,e0,e1):
    M=h8.shape[0]; D=np.full((M,M),1e18); V=np.full((M,M),-1,np.int64); D[s0,s1]=0.; Q=[(0.,s0,s1)]
    while Q:
        d,i,j=heapq.heappop(Q)
        if i==e0 and j==e1: break
        if d>D[i,j]: continue
        for u in range(-1,2):
            for v in range(-1,2):
                a=i+u; b=j+v
                if (u!=0 or v!=0) and a>=0 and b>=0 and a<M and b<M:
                    l=8*np.sqrt(u*u+v*v); g=abs(h8[a,b]-h8[i,j])/l; k=l*(1+(g*7)**2+(60. if h8[a,b]<2 else 0.))*nutz[a,b]
                    if d+k<D[a,b]: D[a,b]=d+k; V[a,b]=i*M+j; heapq.heappush(Q,(d+k,a,b))
    return V
def linie(a,b):
    c=lambda p:(int((p['z']+HALF)/G),int((p['x']+HALF)/G)); s,e=c(a),c(b); V_=suche(h8.astype(np.float64),nutz.astype(np.float64),*s,*e); V=lambda p:(int(V_[p])//M,int(V_[p])%M)
    P=[e]
    while P[-1]!=s: P.append(V(P[-1]))
    [nutz.__setitem__(p,.45) for p in P]; P=np.array(P[::-1],float)*G+G/2-HALF; P=P[:,::-1]; P[0]=[a['x'],a['z']]; P[-1]=[b['x'],b['z']]
    for _ in range(6): P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
    return P
for a,b in VERB:
    P_=linie(O[a],O[b]); L=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(P_,axis=0).T))]); q=np.arange(0,L[-1],1.5); P_=np.stack([np.interp(q,L,P_[:,0]),np.interp(q,L,P_[:,1])],1); y=ni.map_coordinates(H,[P_[:,1]+HALF,P_[:,0]+HALF],order=1); y=ni.gaussian_filter1d(y,9,mode='nearest'); wege.append(P_[::6].round(1).tolist())
    ja,jb=[(int(max(P_[:,k].min()+HALF-14,0)),int(min(P_[:,k].max()+HALF+14,N))) for k in(1,0)]; sub=np.ones((ja[1]-ja[0],jb[1]-jb[0]),bool); hy=np.zeros(sub.shape,np.float32); ii=np.clip((P_[:,1]+HALF-ja[0]).astype(int),0,sub.shape[0]-1); jj=np.clip((P_[:,0]+HALF-jb[0]).astype(int),0,sub.shape[1]-1); sub[ii,jj]=False; hy[ii,jj]=y
    d,(pi,pj)=ni.distance_transform_edt(sub,return_indices=True); ziel=ni.gaussian_filter(hy[pi,pj],2); w=sm(9,2.4,d); sl=np.s_[ja[0]:ja[1],jb[0]:jb[1]]; H[sl]=H[sl]*(1-w)+ziel*w; weg[sl]=np.maximum(weg[sl],sm(3.4,1.2,d))
for o in O.values():
    if o['art'] in('dorf','boss','schrein','pavillon','turm'): s,d=kreis(o['x'],o['z'],o['r']); weg[s]=np.maximum(weg[s],sm(o['r']*(.5 if o['art']=='dorf' else .92),o['r']*(.26 if o['art']=='dorf' else .7),d)*.9)
    if o['art']!='insel': o['y']=round(fl(o['x'],o['z'],2),2)
for l in seen: s,d=kreis(l[0],l[1],l[2]*1.15); weg[s]=np.where(H[s]>l[3]-1.5,np.maximum(weg[s],sm(l[3]+1.15,l[3]+.35,H[s])),0)
# ---- Surface
log('maps'); H=ni.gaussian_filter(H,.8); gz,gx=np.gradient(H); ny=1/np.sqrt(1+gx**2+gz**2)
def wasser(x,z):
    h=fl(x,z,0)
    for l in seen:
        if np.hypot(x-l[0],z-l[1])<l[2] and h<l[3]: return l[3]
    return 0. if h<0 else None
nass=H<.6
for l in seen: s,d=kreis(l[0],l[1],l[2]); nass[s]|=(H[s]<l[3]+.5)&(d<l[2])
nor=np.stack([(-gx*ny*.5+.5),(-gz*ny*.5+.5)],-1); open(OUT+'/hoehe.bin','wb').write(zlib.compress(H.astype('<f4').tobytes(),3)); open(OUT+'/normal.bin','wb').write(zlib.compress((nor*255+.5).astype(np.uint8).tobytes(),4))
reg=np.stack([ni.zoom(R[...,k][2::4,2::4],1) for k in(1,2,3,4)],-1); open(OUT+'/region.bin','wb').write(zlib.compress((reg.clip(0,1)*255+.5).astype(np.uint8).tobytes(),4))
gross=ni.gaussian_filter(np.where(ny>.80,1.,0.).astype(np.float32),1.2); gras=(gross*(1-weg)*(~nass)*(1-sm(2.0,.8,H)*0)*sm(1.6,3.2,H)*(1-FEST*.0)).astype(np.float32); m2=np.stack([weg[1::2,1::2],gras[1::2,1::2]],-1); open(OUT+'/boden.bin','wb').write(zlib.compress((m2.clip(0,1)*255+.5).astype(np.uint8).tobytes(),4))
# ---- Plants: Poisson-like on a jittered grid. kind, x, y, z, size, rotation
log('plants'); rng=np.random.default_rng(12); PF={}
def streu(name,ab,dichte,gr,steil=.86,fels=False,abstand_weg=True):
    n=int(N/ab); I,J=np.meshgrid(np.arange(n),np.arange(n)); x=(I+rng.random((n,n)))*ab-HALF; z=(J+rng.random((n,n)))*ab-HALF; x=x.ravel().clip(8-HALF,HALF-8); z=z.ravel().clip(8-HALF,HALF-8); i=(x+HALF).astype(int); j=(z+HALF).astype(int); h=H[j,i]; r=R[j,i]; p=dichte(x,z,h,r); ok=(rng.random(len(x))<p)&(ny[j,i]>steil)&(~nass[j,i])&(h>2.2)
    if abstand_weg: ok&=(ni.maximum_filter(weg,5)[j,i]<.2)
    ok&=FEST[j,i]<.35
    x,z=x[ok],z[ok]; q=np.stack([x,ni.map_coordinates(H,[z+HALF,x+HALF],order=1),z,rng.uniform(*gr,len(x)),rng.random(len(x))*6.283],1).astype(np.float32); PF[name]=np.concatenate([PF[name],q]) if name in PF else q
wald=ni.zoom(np.array([[fbm(a/28.,b/28.,91,4) for a in range(N//32)] for b in range(N//32)]),4,order=1); W=lambda x,z:sm(.02,.22,wald[((z+HALF)/8).astype(int).clip(0,N//8-1),((x+HALF)/8).astype(int).clip(0,N//8-1)])
streu('linde',13,lambda x,z,h,r:(.035+.62*W(x,z))*r[:,0]+.10*W(x,z)*r[:,1],(.8,1.45)); streu('birke',12,lambda x,z,h,r:(.02+.20*W(x+300,z))*r[:,0],(.8,1.3)); streu('kirsche',14,lambda x,z,h,r:(.10+.62*W(x,z))*r[:,1],(.8,1.5)); streu('ginkgo',14,lambda x,z,h,r:(.07+.60*W(x,z))*r[:,2],(.8,1.45))
streu('tanne',11,lambda x,z,h,r:((.06+.62*W(x,z))*r[:,3]+.05*W(x-200,z)*r[:,0])*sm(330,230,h),(.8,1.6),.80); streu('dorn',17,lambda x,z,h,r:(.10+.30*W(x,z))*r[:,4],(.8,1.5))
streu('busch',9,lambda x,z,h,r:(.05+.22*W(x+60,z))*(1-r[:,4])*(1-.8*r[:,3]),(.7,1.4)); streu('fels',21,lambda x,z,h,r:.10+.16*r[:,2]+.14*r[:,3]+.20*r[:,4],(.6,2.3),.72,True); streu('stein',9,lambda x,z,h,r:.05+.08*r[:,2]+.07*r[:,3]+.15*r[:,4],(.4,1.3),.70,True); streu('blume',5,lambda x,z,h,r:(.05+.16*W(x-500,z+90))*(r[:,0]+.8*r[:,1]+.5*r[:,2]),(.8,1.3)); streu('kristall',34,lambda x,z,h,r:.16*r[:,3]+.10*r[:,4],(.8,1.8),.7); streu('beere',44,lambda x,z,h,r:.40*(1-r[:,4]),(.9,1.2)); streu('kristall',16,lambda x,z,h,r:.20*(.35*r[:,0]+.5*r[:,1]+r[:,3]),(.7,2.1),.7) if WELT==1 else None; streu('basalt',30,lambda x,z,h,r:.42*r[:,4],(.8,1.9),.72)
C=128; 
with open(OUT+'/pflanzen.bin','wb') as f:
    kopf={}
    for k,a in PF.items():
        c=((a[:,2]+HALF)//C).astype(int)*(N//C)+((a[:,0]+HALF)//C).astype(int); o=np.argsort(c,kind='stable'); a=a[o]; c=c[o]; f.write(np.searchsorted(c,np.arange((N//C)**2+1)).astype('<i4').tobytes()); f.write(a.astype('<f4').tobytes()); kopf[k]=len(a)
log(kopf)
# ---- Contents
log('contents'); belegt=[(o['x'],o['z'],o['r']) for o in O.values() if o['art']!='insel']
def flach(x,z,r=5): i,j=int(x+HALF),int(z+HALF); q=np.s_[max(j-r,0):j+r+1,max(i-r,0):i+r+1]; return ny[q].min(),H[q].ptp() if hasattr(H[q],'ptp') else np.ptp(H[q]),nass[q].any()
def such(k,abst,r,reg=None,steil=.90,eb=2.4,feld=None,hoch=None):
    feld=feld or [2000,800,800][WELT]
    L=[]; v=0
    while len(L)<k and v<60000:
        v+=1; x,z=rng.uniform(-feld,feld,2); i,j=int(x+HALF),int(z+HALF); rr=int(R[j,i].argmax())
        if reg is not None and rr!=reg: continue
        n,p,w=flach(x,z,r)
        if n<steil or p>eb or w or H[j,i]<3: continue
        if hoch and H[j,i]<ni_med[j//16,i//16]+hoch: continue
        if any(np.hypot(x-a,z-b)<c+abst for a,b,c in belegt): continue
        belegt.append((x,z,r)); L.append([round(float(x),1),round(fl(x,z,0),2),round(float(z),1),rr])
    return L
ni_med=ni.uniform_filter(H[8::16,8::16],15)
RL=[[0,1,2,3,4],[0,1,3],[0,2,4]][WELT]
def mal(k,*a,**kw): return [q for rr,n in zip(RL,k) for q in such(n,*a[:2],rr,*a[2:],**kw)]
lager=mal([15,13,13,13,13] if WELT==0 else [6,6,6],26,8)
raetsel=[]; arten=['fackeln','saeulen','irrlicht','spiegel','klang','platten','ringe']
for rr in RL: raetsel+=[p+[arten[(i+rr*3+WELT*2)%7]] for i,p in enumerate(such(10 if WELT==0 else 4,20,8,rr))]
truhen=mal([13]*5 if WELT==0 else [8]*3,14,2); funken=mal([10]*5 if WELT==0 else [6]*3,8,1,.86,3.,None,14.)+mal([7]*5 if WELT==0 else [4]*3,8,1)
wind=such([20,8,16][WELT],30,4,None,.88,3.)
regnamen=[[rr,*[float(v) for v in CEN[rr]]] for rr in RL]
json.dump(dict(n=N,art=ART,regnamen=regnamen,orte=O,seen=seen,wege=wege,lager=lager,raetsel=raetsel,truhen=truhen,funken=funken,wind=wind,pflanzen=kopf),open(OUT+'/welt.json','w'),ensure_ascii=False); log('camps',len(lager),'Raetsel',len(raetsel),'Truhen',len(truhen),'Funken',len(funken),'Wind',len(wind))
log('done'); print('under water:',[k for k,o in O.items() if o['y']<3])
