"""Anime figures from formulas: figur.py [name ...] -> assets/gen/fig_<name>.bin (read by scripts/figur.gd)
Facing -Z, +X = right hand (suffix R). Colours sRGB. UV2.x = material: 0 cloth 1 skin 2 face 3 hair 4 metal 5 leather 6 glowing"""
import sys,os,json,time,numpy as np
from netz import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','gen')
def hx(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
STOFF,HAUT,GESICHT,HAAR,METALL,LEDER,GLUEH=range(7)
KN=['hips','spine','chest','neck','head']+[b+s for s in 'RL' for b in('uarm','larm','hand','fingA','fingB','daum','uleg','lleg','foot','toe')]
PAR=dict(spine='hips',chest='spine',neck='chest',head='neck'); [PAR.update({'uarm'+s:'chest','larm'+s:'uarm'+s,'hand'+s:'larm'+s,'fingA'+s:'hand'+s,'fingB'+s:'fingA'+s,'daum'+s:'hand'+s,'uleg'+s:'hips','lleg'+s:'uleg'+s,'foot'+s:'lleg'+s,'toe'+s:'foot'+s}) for s in 'RL']
A45=np.array([np.sin(.80),-np.cos(.80),0.])
class Fig:
    def __init__(s,mann=False,gross=1.,haut='#ffe3d3',kopf=1.17):
        s.m=mann; s.g=g=gross; s.haut=hx(haut); s.parts=[]; s.haar=[]; s.bones=[]; s.chains=[]; s.kopf=kopf
        sh=(.152 if mann else .112); up=(1.268 if mann else 1.262)
        J=dict(hips=(0,.905,0),spine=(0,1.0,.002),chest=(0,1.115,.005),neck=(0,1.300,.016),head=(0,1.362,.008))
        la,lb=(.250,.228) if mann else (.232,.213); a=np.array([sh,up,.012]); J['uarmR']=a; J['larmR']=a+A45*la; J['handR']=a+A45*(la+lb)
        d=A45; J['fingAR']=J['handR']+d*.078; J['fingBR']=J['handR']+d*.112; J['daumR']=J['handR']+d*.026+np.array([0,0,-.022])
        J['ulegR']=(.076 if mann else .068,.885,0); J['llegR']=(.080 if mann else .072,.490,-.008); J['footR']=(.084 if mann else .075,.092,.018); J['toeR']=(.088 if mann else .079,.026,-.078)
        J={k:np.array(v,float)*g for k,v in J.items()}
        for k in list(J):
            if k.endswith('R'): J[k[:-1]+'L']=J[k]*np.array([-1,1,1])
        s.J=J; [s.bone(n,PAR.get(n),J[n]) for n in KN]; s.kinn=J['head']+np.array([0,-.013,-.004])
    def bone(s,n,p,x): s.bones.append((n,-1 if p is None else [b[0] for b in s.bones].index(p),np.array(x,float))); return len(s.bones)-1
    def idx(s,n): return [b[0] for b in s.bones].index(n)
    def kette(s,n,par,P,steif=.6,luft=.35,schwer=.5,rad=.02):
        """chain of bones for hair and cloth; P are the joints"""
        ids=[]; p=par
        for i,x in enumerate(P): ids.append(s.bone(f'{n}{i}',p,x)); p=f'{n}{i}'
        s.chains.append(dict(root=f'{n}0',end=f'{n}{len(P)-1}',stiff=steif,drag=luft,grav=schwer,rad=rad)); return ids
    def add(s,P,T,N,C,mat,BI,BW,uv=None,uv2=None,line=1.,H=None):
        n=len(P); C=np.asarray(C,float); C=np.broadcast_to(C,(n,3)); L=np.broadcast_to(np.asarray(line,float),(n,)); BI=np.broadcast_to(np.asarray(BI),(n,4)); BW=np.broadcast_to(np.asarray(BW,float),(n,4))
        M=np.broadcast_to(np.asarray(mat,float),(n,)); s.parts.append((P,T,N,hull(P,T) if H is None else H,np.concatenate([C,L[:,None]],1),np.zeros((n,2)) if uv is None else uv,np.stack([M,np.zeros(n) if uv2 is None else np.broadcast_to(uv2,(n,))],1),BI,BW))
    # ---- body as a distance field (mirrored via |x|)
    def body(s,p):
        g=s.g; q=p/g; q=np.stack([np.abs(q[...,0]),q[...,1],q[...,2]],-1).astype(np.float32); J={k:v/g for k,v in s.J.items()}; m=s.m; v=lambda k:J[k].astype(np.float32); B={'q':q}
        if m: t=smin(ell(q,V(0,1.180,.004),(.126,.130,.080)),ell(q,V(0,1.03,.002),(.090,.13,.064)),.05); t=smin(t,ell(q,V(.052,1.205,-.040),(.062,.046,.042)),.03); t=smin(t,ell(q,V(0,.910,.006),(.110,.088,.076)),.045)
        else: t=smin(ell(q,V(0,1.170,.006),(.094,.122,.068)),ell(q,V(0,1.045,.002),(.068,.12,.052)),.05); t=smin(t,ell(q,V(.040,1.163,-.040),(.046,.044,.040)),.028); t=smin(t,ell(q,V(0,.910,.006),(.112,.088,.074)),.05); t=smin(t,ell(q,V(.048,.890,.034),(.056,.060,.046)),.03)
        sh=v('uarmR'); k=cone(q,V(.02,1.272 if not m else 1.285,.014),sh+V(-.006,.002,0),.028 if not m else .040,.031 if not m else .044); t=smin(t,k,.035); n=cone(q,V(0,1.25,.022),v('head')+V(0,.055,.022),.034 if not m else .046,.034 if not m else .045); B['neck']=n; t=smin(t,n,.03)
        r=(.031,.0255,.0235,.0180) if not m else (.043,.035,.032,.0235); a=smin(cone(q,sh,v('larmR'),r[0],r[1]),cone(q,v('larmR'),v('handR'),r[1],r[3]),.012); a=smin(a,cone(q,v('larmR')*.84+v('handR')*.16,v('larmR')*.50+v('handR')*.50,r[2]*1.05,r[2]*.90),.02); B['arm']=a
        B['at']=((q-sh)@A45.astype(np.float32))/np.linalg.norm(J['handR']-J['uarmR']); B['ax']=np.sqrt(np.maximum(((q-sh)**2).sum(-1)-((q-sh)@A45.astype(np.float32))**2,1e-9))
        # hand
        h=v('handR'); d=A45.astype(np.float32); u=V(-A45[1]*-1,-A45[0]*1,0)*1.; u=V(A45[1],-A45[0],0); w=V(0,0,1); z=1.12 if m else 1.; L=lambda i,j,k:h+d*i*z+u*j*z+w*k*z
        hd=smin(cone(q,h,L(.03,0,0),r[3],.021*z),ell(q-0,L(.050,.001,0),(.034*z,.034*z,.031*z)),.012); hd=np.maximum(hd,np.abs((q-L(.05,.002,0))@u)-.0135*z)
        for i,(kk,ln) in enumerate(((-.0235,.92),(-.008,1.05),(.0080,1.0),(.0225,.80))): f=smin(cone(q,L(.066,0,kk),L(.066+.036*ln,.004,kk*1.06),.0088*z,.0080*z),cone(q,L(.066+.036*ln,.004,kk*1.06),L(.066+.070*ln,.014,kk*1.02),.0080*z,.0060*z),.003); hd=smin(hd,f,.0045)
        f=smin(cone(q,L(.022,.004,-.020),L(.048,.010,-.040),.0110*z,.0088*z),cone(q,L(.048,.010,-.040),L(.074,.015,-.046),.0088*z,.0064*z),.004); hd=smin(hd,f,.008); B['hand']=hd
        l0,l1,l2=v('ulegR'),v('llegR'),v('footR'); R=(.064,.0395,.0265) if not m else (.068,.045,.031); lg=smin(cone(q,l0+V(.006,-.02,0),l1,R[0],R[1]),cone(q,l1,l2,R[1]*.96,R[2]),.02); lg=smin(lg,ell(q,l1*.68+l2*.32+V(.002,0,.016),(.0385 if not m else .045,.105,.0395 if not m else .046)),.03); lg=np.maximum(lg,-q[...,0]+.002); B['leg']=lg
        tz=v('toeR'); ft=smin(cone(q,l2+V(0,-.03,.004),tz+V(0,.012,.01),.029,.025),cone(q,l2+V(0,-.052,.010),l2+V(0,-.02,.004),.026,.028),.02); ft=smin(ft,ell(q,tz+V(0,.003,-.012),(.031,.022,.046)),.02); ft=smin(ft,cone(q,l2,l2+V(0,-.05,.005),R[2],.028),.02); B['foot']=ft
        B['torso']=t; B['body']=smin(smin(t,lg,.035),a,.030); return B
    def koerper(s,fn,stil,h=.0062,ziel=15000):
        """fn(F,p,B)->{region:distance}; stil region->(colour,mat,outline)"""
        g=s.g; f=lambda p:fn(s,p,s.body(p)); keys=list(stil); fn2=lambda p:{i:f(p)[k]*g for i,k in enumerate(keys)} if g==1 else {i:v*g for i,(k,v) in enumerate((k,f(p)[k]) for k in keys)}
        def fn2(p): d=f(p); return {i:d[k].astype(np.float32)*g for i,k in enumerate(keys)}
        hz=[(b*g,c*g,d*g) for b,c,d in ((.36,.56,.0042),)]; X=mirror(axis(0,.60*g,h*g,hz)); Y=axis(-.02*g,1.48*g,h*g,[(.62*g,.92*g,.0048*g)]); Z=axis(-.20*g,.20*g,h*g,[(-.07*g,.04*g,.0045*g)])
        S=surfaces(fn2,[X,Y,Z],h*g); tot=sum(len(x[1]) for x in S)
        for P,T,R in S:
            k=keys[int(R[0])]; col,mat,line=stil[k][:3]; imp=np.full(len(P),1.); q=np.abs(P/g); hand=(q[:,0]>.40)&(P[:,1]/g<1.05)&(k in('haut','glove')); imp[hand]=2.2
            t=max(60,int(ziel*len(T)/tot))
            if len(T)>t: P,T,_=decimate(P,T,imp,t); P,T=compact(P,T)
            i=int(R[0]); N=gradn(lambda p:fn2(p)[i],P,.0016); c=hx(col) if isinstance(col,str) else col; H_=hull(P,T); P,T,N,H_,uv=s.teile(P,T,N,H_); bi,bw=s.gewicht(P); s.add(P,T,N,c,mat,bi,bw,uv=uv,uv2=1. if mat!=HAUT else 0.,line=line,H=H_)
    def teile(s,P,T,N,H):
        """picture coordinates for stoff.py: every triangle belongs to torso, arm, leg or foot"""
        from stoff_rect import RECT
        g=s.g; B=s.body(P.astype(np.float32)); q=B['q'].astype(float); J={k:v/g for k,v in s.J.items()}; c=q[T].mean(1); at=B['at'][T].mean(1); ax=B['ax'][T].mean(1); x,y,z=q.T
        t=np.zeros(len(T),int); t[(at>.05)&(ax<.10)&(c[:,0]>J['uarmR'][0]-.004)]=1; t[(t==0)&(c[:,1]<.80)]=2; t[(t==2)&(c[:,1]<.105)&(c[:,2]<.075)]=3
        L=[J['ulegR'],J['llegR'],J['footR'],J['footR']*[1,0,1]]; Y=[v[1] for v in L][::-1]; lx,lz=[np.interp(y,Y,[v[i] for v in L][::-1]) for i in(0,2)]
        sh=J['uarmR']; e=np.array([-A45[1],A45[0],0.]); d=q-sh; W=[np.arctan2(x*np.sign(P[:,0]+1e-9),-z),np.arctan2(d@e,-d[:,2]),np.arctan2(x-lx,-(z-lz)),None]; V=[y,B['at'].astype(float),y,None]; o=[]; idx=[]
        for k in range(4):
            tt=T[t==k]
            if not len(tt): continue
            n=['torso','arm','bein','fuss'][k]; X0,Y0,w,h,u,ob,_=RECT[n]
            if k==3: iv,inv=np.unique(tt,return_inverse=True); uu=X0+w/2+(x[iv]-lx[iv]*.0-J['toeR'][0])*1000/110*w; vv=Y0+h-(-(z[iv])+.075)*1000/250*h; idx.append((iv,inv.reshape(-1,3),uu,vv)); continue
            a=np.degrees(W[k]); ta=a[tt]; um=(ta.max(1)-ta.min(1))>180; key=tt*2+((ta<0)&um[:,None]); iv,inv=np.unique(key,return_inverse=True); vi=iv//2; aa=a[vi]+360*(iv%2); idx.append((vi,inv.reshape(-1,3),X0+w*(aa+200)/400,Y0+h*(ob-V[k][vi])/(ob-u)))
        off=0; I=[]; F=[]; U=[]
        for vi,f,uu,vv in idx: I.append(vi); F.append(f+off); off+=len(vi); U.append(np.stack([uu/2048,vv/4096],1))
        I=np.concatenate(I); return P[I],np.concatenate(F),N[I],H[I],np.concatenate(U)
    def strahl(s,fn,A,d,n=60):
        """rays onto the surface of a region: start points A, direction(s) d"""
        A=np.array(A,float); d=np.broadcast_to(np.asarray(d,float),A.shape); t=np.zeros(len(A))
        for _ in range(n): t+=np.clip(fn((A+d*t[:,None]).astype(np.float32)),-.01,.03)*.8
        return A+d*t[:,None]
    def naht(s,fn,A,d,r,farbe,mat=METALL,**k): Q=s.strahl(fn,A,d); s.rohr(Q,r,farbe,mat,s.gewicht,n=6,m=len(Q)*2,**k)
    def gewicht(s,P):
        g=s.g; J=s.J; n=len(s.bones); W=np.full((len(P),len(KN)),1e9); d=lambda a,b:np.linalg.norm(P-a-np.clip(((P-a)@(b-a))/((b-a)@(b-a)),0,1)[:,None]*(b-a),axis=1)
        def st(n,a,b,o=0.): W[:,KN.index(n)]=np.minimum(W[:,KN.index(n)],d(a,b)-o*g)
        st('hips',J['hips']-[0,.03,0],J['hips']+[0,.055,0],.06); st('spine',J['hips']+[0,.055,0],J['spine']+[0,.06,0],.055); st('chest',J['spine']+[0,.06,0],J['neck']-[0,.02,0],.065); st('neck',J['neck'],J['head'],.03); st('head',J['head'],J['head']+[0,.2,0],.03)
        for S,x in(('R',1),('L',-1)):
            sh=J['uarm'+S]; W[:,KN.index('chest')]=np.minimum(W[:,KN.index('chest')],d(J['neck']-[0,.05,0],sh-A45*np.array([x,1,1])*.012)-.024*g)
            hd=J['hand'+S]; D=A45*np.array([x,1,1]); st('uarm'+S,sh+D*.012,J['larm'+S],.03); st('larm'+S,J['larm'+S],hd,.026); st('hand'+S,hd,hd+D*.066,.022); st('fingA'+S,J['fingA'+S],J['fingB'+S],.022); st('fingB'+S,J['fingB'+S],J['fingB'+S]+D*.04,.022); tb=J['daum'+S]; st('daum'+S,tb+D*.012+[0,0,-.012],tb+D*.05+[0,0,-.024],.012)
            st('uleg'+S,J['uleg'+S]-[0,.03,0],J['lleg'+S],.062); st('lleg'+S,J['lleg'+S],J['foot'+S],.042); st('foot'+S,J['foot'+S],J['foot'+S]*.4+J['toe'+S]*.6,.03); st('toe'+S,J['toe'+S]+[0,0,.012],J['toe'+S]+[0,0,-.04],.03)
        sg=.013*g; E=np.exp(-(W-W.min(1,keepdims=True))/sg)
        for S,x in(('R',1),('L',-1)): 
            for b in('uleg','lleg','foot','toe','uarm','larm','hand','fingA','fingB','daum'): E[:,KN.index(b+S)]*=ss(-.012,.012,P[:,0]*x) if b=='uleg' else (P[:,0]*x>0)
        o=np.argsort(-E,1)[:,:4]; w=np.take_along_axis(E,o,1); return o,w/w.sum(1,keepdims=True)
    # ---- head
    def kopfnetz(s):
        k=s.kopf*(1.03 if s.m else 1.); jaw=1.06 if s.m else 1.
        y=[0,.005,.016,.032,.052,.078,.108,.140,.170,.196,.215,.2245,.2275]; zf=[-.076,-.083,-.0860,-.0860,-.0858,-.0858,-.0860,-.0880,-.0850,-.0720,-.0480,-.0240,-.0]; zb=[-.052,-.036,-.002,.032,.056,.076,.089,.0945,.0915,.0770,.0530,.0280,.0]; w=[.0070,.0175,.0350,.0525*jaw,.0670*jaw,.0765,.0805,.0820,.0800,.0700,.0480,.0250,.0]
        s.PY,s.ZF,s.ZB,s.WX=y,zf,zb,w; s.jaw=jaw
        q=np.concatenate([np.linspace(0,.05,20)[:-1],np.linspace(.05,.13,28)[:-1],np.linspace(.13,.2275,22)]); n=72; a=np.linspace(0,2*np.pi,n,endpoint=False)
        a=a-.32*np.sin(2*a)*0; Zf,Zb,W=[pchip(y,v,q)[:,None] for v in(zf,zb,w)]; mid=Zf*.42+Zb*.58; ca,sa=np.cos(a),np.sin(a); e=pchip([0,.03,.08,.14,.2275],[2.0,2.25,2.45,2.35,2.0],q)[:,None]     # a=0 front
        sg=lambda x,p:np.sign(x)*np.abs(x)**p; X=W*sg(sa,2/e); Z=np.where(ca>0,mid+(Zf-mid)*sg(np.abs(ca),2/e),mid+(Zb-mid)*np.abs(ca)); Y=np.repeat(q[:,None],n,1); P=np.stack([X,Y,Z],-1).reshape(-1,3)
        def bump(P):
            x,yy,z=P.T; f=ss(-.02,-.05,z); G=lambda u,su:np.exp(-(u/su)**2); P=P.copy()
            nose=G(x,.0050+.0035*ss(.068,.052,yy))*(ss(.0465,.0525,yy)*ss(.090,.0535,yy))*.0105; bridge=G(x,.008)*ss(.07,.09,yy)*ss(.135,.105,yy)*.0022
            eye=G(np.abs(x)-.0355,.021)*G(yy-.087,.018)*.0045; cheek=G(np.abs(x)-.040,.018)*G(yy-.054,.016)*.0016; m=G(x,.016)*G(yy-.030,.010)*.0020; mm=G(x,.013)*G(yy-.0305,.0022)*.0006; kinn=G(x,.012)*G(yy-.010,.009)*.0025
            P[:,2]+=f*(-nose-bridge+eye-cheek-m+mm-kinn); return P
        P=bump(P); T=grid(len(q),n,True); N0=vnormals(P,T); N0*=np.sign(((P-[0,.11,0])*N0).sum(1).mean()); T=T if ((facenormals(P,T)*(P[T].mean(1)-[0,.11,0])).sum()>0) else T[:,::-1]
        # soft, egg-shaped normals: a clean shadow without blotches from the nose
        E_=(P-[0,.095,.022])/np.array([.080,.112,.100])**2; E_/=np.linalg.norm(E_,axis=1,keepdims=True); fr=ss(.0,-.05,P[:,2])[:,None]; N=N0*(1-.86*fr)+E_*.86*fr; N/=np.linalg.norm(N,axis=1,keepdims=True); front=P[:,2]<-.012
        m_=P[:n].mean(0)-[0,.0008,0]; F_=np.array([[len(P),j,(j+1)%n] for j in range(n)]); P=np.vstack([P,m_])      # close the chin at the bottom
        if np.cross(P[F_[0,1]]-m_,P[F_[0,2]]-m_)[1]>0: F_=F_[:,::-1]
        T=np.vstack([T,F_]); N=np.vstack([N,N[:n].mean(0)/np.linalg.norm(N[:n].mean(0))]); front=np.append(front,front[:n].any())
        uv=P[:,:2].copy(); mat=np.where(front,GESICHT,HAUT); s.add(P*k+s.kinn,T[:,::-1] if False else T,N,s.haut,mat,(4,0,0,0),(1,0,0,0),uv=uv,line=.75)
        for x in(1,-1):                      # ears
            u,v=np.meshgrid(np.linspace(0,np.pi,9),np.linspace(0,2*np.pi,15),indexing='ij'); Q=np.stack([np.sin(u)*np.cos(v)*.0075,np.cos(u)*.0255,np.sin(u)*np.sin(v)*.0150],-1).reshape(-1,3); Q[:,0]+=.10*(Q[:,1]+.02)+.25*Q[:,2]; Q[:,2]+=.22*Q[:,1]; Q[:,0]-=.004*np.exp(-((Q[:,1]/.013)**2+(Q[:,2]/.007)**2)); Q=Q+[.0800,.094,.016]; Q[:,0]*=x; t=grid(9,15); t=t if x>0 else t[:,::-1]
            Nn=vnormals(Q,t); c=(Q-Q.mean(0)); 
            if (Nn*c).sum()<0: t=t[:,::-1]; Nn=-Nn
            s.add(Q*k+s.kinn,t,Nn,s.haut*[1,.94,.92],HAUT,(4,0,0,0),(1,0,0,0),line=.7)
        s.kk=k
    def S(s,az,el,off=0.):
        """point on the scalp; az 0 = forehead, + = right (+X)"""
        a,e,o=np.broadcast_arrays(np.radians(np.asarray(az,float)),np.radians(np.asarray(el,float)),np.asarray(off,float)); y=.136+np.sin(e)*(.0925+o); ey=np.clip(y,.0,.2274)
        # real head cross-section or ellipsoid, whichever lies further out
        Zf,Zb,W=[pchip(s.PY,v,ey) for v in(s.ZF,s.ZB,s.WX)]; mid=Zf*.42+Zb*.58; q=pchip([0,.03,.08,.14,.2275],[2.0,2.25,2.45,2.35,2.0],ey); sa,ca=np.sin(a),np.cos(a); sg=lambda x,p:np.sign(x)*np.abs(x)**p
        hx_=W*sg(sa,2/q); hz_=np.where(ca>0,mid+(Zf-mid)*sg(np.abs(ca),2/q),mid+(Zb-mid)*np.abs(ca)); ex=sa*np.cos(e)*.0800; ez=.003-ca*np.cos(e)*.0915; w=ss(.0,1.,(np.hypot(hx_,hz_-.003)-np.hypot(ex,ez-.003))/.004+.5); x=ex*(1-w)+hx_*w; z=ez*(1-w)+hz_*w; r=np.hypot(x,z-.003)+1e-6; ho=o*np.cos(e)**.5; return np.stack([x*(1+ho/r),y,.003+(z-.003)*(1+ho/r)],-1)*s.kk+s.kinn
    def kappe(s,farbe,vorn=26,seite=4,hinten=-52,off=.004,dunkel=.90):
        """hairline: shell over the back of the head"""
        az=np.linspace(-180,180,61); lim=np.interp(np.abs(az),[0,50,78,95,120,180],[vorn,vorn-4,seite,seite-14,hinten*.8,hinten]); t=np.linspace(0,1,20)[:,None]; el=90*(1-t)+lim*t; A=np.repeat(az[None],20,0); P=s.S(A,el,np.full(A.shape,off)*(1-.6*ss(.85,1,t))).reshape(-1,3); T=grid(20,61); c=s.S(0.,0.)*0+np.array([0,.136,.003])*s.kk+s.kinn; N=P-c; N/=np.linalg.norm(N,axis=1,keepdims=True)
        if (facenormals(P,T)*(P[T].mean(1)-c)).sum()<0: T=T[:,::-1]
        s.add(P,T,N,hx(farbe)*dunkel,HAAR,(4,0,0,0),(1,0,0,0),uv=np.stack([(A.ravel()/14)%1,el.ravel()/90],1),uv2=.5,line=.0)
    def straehne(s,Q,b,d=None,farbe=('#ffffff','#ffffff'),knochen=None,n=13,seed=0.,spitz=1.,dreh=0.,voll=.55,mitte=None,start=.45,farbe3=None,kr=.115,ruhig=.74):
        """curved strand of hair through the points Q, width b, thickness d"""
        d=b*.42 if d is None else d; C=spline(Q,n); t=np.linspace(0,1,n); tg=np.gradient(C,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True)+1e-9; c0=(np.array([0,.125,.004])*s.kk+s.kinn) if mitte is None else np.asarray(mitte); o=C-c0
        if mitte is not None and np.ndim(mitte)==2: o=C-mitte
        o-=tg*(o*tg).sum(1)[:,None]; o/=np.linalg.norm(o,axis=1,keepdims=True)+1e-9; sd=np.cross(tg,o)
        if dreh: w=dreh*t[:,None]; o,sd=o*np.cos(w)+sd*np.sin(w),sd*np.cos(w)-o*np.sin(w)
        pr=(start+(1-start)*ss(0,.32,t))*np.clip(1-np.clip((t-voll)/(1-voll),0,1)**(1.55*spitz),0,1)**.85; pr[-1]=.02
        a=np.array([-1,-.72,-.28,.28,.72,1,.45,-.45]); hh=np.array([0,.60,1.0,1.0,.60,0,-.34,-.34]); P=(C[:,None]+sd[:,None]*(a[None,:,None]*b/2*pr[:,None,None])+o[:,None]*(hh[None,:,None]*d*np.maximum(pr,.04)[:,None,None]-((a[None,:]*b/2*pr[:,None])**2/(2*kr*s.kk))[...,None])).reshape(-1,3); T=grid(n,8,True); G=vnormals(P,T)
        if (G*(P-np.repeat(C,8,0))).sum()<0: T=T[:,::-1]; G=-G
        ks=P-(np.array([0,.125,.004])*s.kk+s.kinn); ks/=np.linalg.norm(ks,axis=1,keepdims=True); oo=np.repeat(o,8,0); N=G*(1-ruhig)+(ks if mitte is None else oo)*ruhig; N/=np.linalg.norm(N,axis=1,keepdims=True)
        c1,c2=hx(farbe[0]),hx(farbe[1]); tt=np.repeat(t,8)[:,None]; col=c1*(1-ss(.35,1,tt))+c2*ss(.35,1,tt)
        if farbe3 is not None: col=np.where(np.tile(np.arange(8)>=6,n)[:,None],hx(farbe3),col)
        el=np.degrees(np.arcsin(np.clip(ks[:,1],-1,1)))/90; uv=np.stack([np.tile(a*.5+.5,n),el],1)
        if knochen is None: bi,bw=(4,0,0,0),(1,0,0,0)
        else: bi,bw=s.kettgew(P,knochen)
        s.add(P,T,N,col,HAAR,bi,bw,uv=uv,uv2=(np.sin(seed*12.9898)*43758.5453)%1,line=getattr(s,'hl',.62)); s.haar.append((P,T)) if hasattr(s,'kopf') else 0
    def haarteil(s,pts,b,f,**k):
        """strand through points: (angle, height, distance) on the head, (x,y,z,0) in head units or final positions"""
        Q=np.array([np.array(p[:3])*s.kk+s.kinn if len(p)==4 else (s.S(*p) if isinstance(p,tuple) else p) for p in pts]); s.straehne(Q,b,farbe=f,**k)
    def kettgew(s,P,ids,par=4):
        """weights along a chain (position from the nearest spot on the centre line)"""
        J=np.array([s.bones[i][2] for i in ids]); best=np.full(len(P),1e9); u=np.zeros(len(P))
        for i in range(len(J)-1):
            a,b=J[i],J[i+1]; h=np.clip(((P-a)@(b-a))/((b-a)@(b-a)),0 if i else -.5,1 if i<len(J)-2 else 1.6); d=np.linalg.norm(P-a-np.clip(h,0,1)[:,None]*(b-a),axis=1)-1e-4*i; m=d<best; best[m]=d[m]; u[m]=i+h[m]
        u=np.clip(u-.5,-1,len(J)-2); i=np.floor(u).astype(int); f=u-i; idn=np.array(list(ids)+[par]); lo=np.where(i<0,par,idn[np.maximum(i,0)]); hi=idn[np.minimum(i+1,len(J)-2)]; return np.stack([lo,hi,0*lo,0*lo],1),np.stack([1-f,f,0*f,0*f],1)
    # ---- panels of cloth
    def bahn(s,ring,nu,nv,aussen,innen,ketten=None,borte=None,rand=None,dicke=.0045,mat=STOFF,bw=None,muster=None,line=1.,um=False,verlauf=None,falt=6.,nach=None):
        """closed shell of cloth. ring(u,v)->point; ketten [(u position, ids)]; borte (colour, share at the bottom, share at the side); muster(u,v)->colour or None"""
        U,W=np.meshgrid(np.linspace(0,1,nu),np.linspace(0,1,nv)); C=ring(U,W); du=np.gradient(C,axis=1); dv=np.gradient(C,axis=0); n=np.cross(dv,du); n/=np.linalg.norm(n,axis=-1,keepdims=True)+1e-9; ax=C-C.mean((0,1))*[1,1,1]; ax[...,1]=0
        if (n*(ax if nach is None else np.asarray(nach,float))).sum()<0: n=-n
        A=C+n*dicke/2; B=C-n*dicke/2; Tg=grid(nv,nu); 
        if (facenormals(A.reshape(-1,3),Tg)*n.reshape(-1,3)[Tg[:,0]]).sum()<0: Tg=Tg[:,::-1]
        um_=(U[0]+np.roll(U[0],-1))[:-1]/2; vm=(W[:,0]+np.roll(W[:,0],-1))[:-1]/2; cu,cv=np.meshgrid(um_,vm); k=np.zeros((nv-1)*(nu-1),int); pal=[hx(aussen)]
        if muster is not None:
            m=muster(cu.ravel(),cv.ravel()); [(k.__setitem__(m==i+1,len(pal)),pal.append(hx(c))) for i,c in enumerate(muster.farben)]
        mats=[mat]*len(pal)
        if borte: b=np.zeros_like(k,bool); b|=cv.ravel()>1-borte[1]; b|=(np.minimum(cu,1-cu).ravel()<borte[2]) if borte[2]>0 else False; k[b]=len(pal); pal.append(hx(borte[0])); mats.append(METALL if len(borte)>3 else mat)
        k=np.tile(k,2)
        def gew(P,u,v):
            if bw is not None: return bw(P,u,v)
            L=np.array([c[0] for c in ketten]); nid=len(ketten[0][1]); i=np.clip(np.searchsorted(L,u,side='right')-1,0,len(L)-2) if len(L)>1 else np.zeros(len(u),int); j=np.minimum(i+1,len(L)-1); f=np.clip((u-L[i])/np.maximum(L[j]-L[i],1e-6),0,1); f=f*f*(3-2*f); ids=np.array([c[1] for c in ketten]); w=np.clip(v*(nid-1)-.35,0,nid-1.001); a=np.minimum(w.astype(int),nid-2); g=np.clip(w-a,0,1); b=np.minimum(a+1,nid-2)
            return np.stack([ids[i,a],ids[i,b],ids[j,a],ids[j,b]],1),np.stack([(1-f)*(1-g),(1-f)*g,f*(1-g),f*g],1)
        u,v=U.ravel(),W.ravel(); bi,wg=gew(C.reshape(-1,3),u,v); no=n.reshape(-1,3)
        for c in np.unique(k):
            t=Tg[k==c]; P_,t_,n_,bi_,w_,uv_=compact(A.reshape(-1,3),t,no,bi,wg,np.stack([u,v],1)); fc=pal[c] if not(verlauf and c==0) else pal[0]*(1-ss(verlauf[1],verlauf[2],uv_[:,1]))[:,None]+hx(verlauf[0])*ss(verlauf[1],verlauf[2],uv_[:,1])[:,None]; s.add(P_,t_,n_,fc,mats[c],bi_,w_,line=line,uv=uv_*[falt,1.],uv2=.3)
        P_,t_=B.reshape(-1,3),Tg[:,::-1]; s.add(P_,t_,-no,hx(innen),mat,bi,wg,line=line*.6)
        # close the edge
        e=[np.arange(nu),np.arange(nu)+(nv-1)*nu] + ([] if um else [np.arange(nv)*nu,np.arange(nv)*nu+nu-1])
        for q in e:
            a=A.reshape(-1,3)[q]; b=B.reshape(-1,3)[q]; P_=np.concatenate([a,b]); t=grid(2,len(q)); o=P_.mean(0); nn=facenormals(P_,t); cc=C.reshape(-1,3).mean(0)
            if (nn*(P_[t[:,0]]-cc)).sum()<0: t=t[:,::-1]
            s.add(P_,t,np.concatenate([no[q],no[q]]),pal[-1] if borte else pal[0],mat,np.concatenate([bi[q]]*2),np.concatenate([wg[q]]*2),line=0.)
    def rohr(s,Q,r,farbe,mat,bone,n=8,m=None,line=1.,um=False):
        """roll/cord along Q; bone = index or function(P)->(BI,BW)"""
        C=spline(Q,m or len(Q)*4); tg=np.gradient(C,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True)+1e-9; up=np.array([.13,.97,.21]); a=np.cross(tg,up); a/=np.linalg.norm(a,axis=1,keepdims=True)+1e-9; b=np.cross(tg,a); w=np.linspace(0,2*np.pi,n,endpoint=False); R=np.broadcast_to(np.asarray(r,float),(len(C),)) if np.ndim(r)<1 or len(np.atleast_1d(r))==len(C) else np.interp(np.linspace(0,1,len(C)),np.linspace(0,1,len(r)),r)
        N=a[:,None]*np.cos(w)[None,:,None]+b[:,None]*np.sin(w)[None,:,None]; P=(C[:,None]+N*R[:,None,None]).reshape(-1,3); T=grid(len(C),n,True); N=N.reshape(-1,3)
        if (facenormals(P,T)*N[T[:,0]]).sum()<0: T=T[:,::-1]
        bi,bw=bone(P) if callable(bone) else ((bone,0,0,0),(1,0,0,0)); s.add(P,T,N,hx(farbe),mat,bi,bw,line=line)
    def form(s,fn,box,h,farbe,mat,bone,ziel=600,line=1.):
        """small part as a distance field: buckle, shoulder plate ..."""
        ax=[axis(a,b,h) for a,b in box]; D=sample(lambda p:{0:fn(p).astype(np.float32)},ax); P,T=nets(D[0],ax)
        if len(T)>ziel: P,T,_=decimate(P,T,np.ones(len(P)),ziel); P,T=compact(P,T)
        N=gradn(fn,P,.0006); bi,bw=bone(P) if callable(bone) else ((bone,0,0,0),(1,0,0,0)); s.add(P,T,N,farbe(P/s.g) if callable(farbe) else hx(farbe),mat,bi,bw,line=line)
    def schreib(s,name,extra=None):
        o=0; A=[]; Ts=[]
        for q in s.parts: Ts.append(q[1]+o); A.append([q[0]]+list(q[2:])); o+=len(q[0])
        P,N,H,C,U,U2,BI,BW=[np.concatenate([a[i] for a in A]) for i in range(8)]; T=np.concatenate(Ts); T=T[:,::-1]      # Godot: front = clockwise
        from scipy import ndimage as ni; g=s.g; e=.0085*g; lo=P.min(0)-.12*g; F_=T[:,::-1]; smp=np.concatenate([P[F_[:,0]]*a+P[F_[:,1]]*b+P[F_[:,2]]*(1-a-b) for a,b in((.33,.33),(.6,.2),(.2,.6),(.2,.2),(.5,.5),(0,.5),(.5,0),(1,0))]); vx=np.zeros(((P.max(0)+.12*g-lo)/e).astype(int)+2,np.float32); vx[tuple(((smp-lo)/e).astype(int).T)]=1; vx=ni.binary_fill_holes(vx>0).astype(np.float32); dn=ni.gaussian_filter(vx,2.6)
        mt=np.round(U2[:,0]); q=(P+H*.024*g-lo)/e; ao=ni.map_coordinates(dn,q.T,order=1); fr=(mt==GESICHT); w=ss(.20,.72,ao); w[fr]*=.0; w[mt==GLUEH]=0; w[mt==HAUT]*=getattr(s,'aoh',1.); tint=np.where((mt==HAUT)[:,None],[.80,.55,.52],np.where((mt==HAAR)[:,None],[.52,.56,.70],[.56,.54,.70])); C=C.copy(); hr=mt==HAAR; satt=(C[:,:3]/C[:,:3].max(1,keepdims=True))**1.1*.74; tint=np.where(hr[:,None],satt,tint); C[:,:3]*=1-(1-tint)*(w*np.where(hr,.75,.85))[:,None]
        tan=np.concatenate([H,np.ones((len(P),1))],1); blob=[P.astype('<f4'),N.astype('<f4'),tan.astype('<f4'),C.astype('<f4'),U.astype('<f4'),U2.astype('<f4'),BI.astype('<i4'),BW.astype('<f4'),T.astype('<i4')]
        hd=json.dumps(dict(nv=len(P),nt=len(T),mann=s.m,gross=s.g,kinn=list(s.kinn),kk=s.kk if hasattr(s,'kk') else 1.,bones=[[n,p,*map(float,x)] for n,p,x in s.bones],chains=s.chains,**(extra or {}))).encode(); os.makedirs(OUT,exist_ok=True)
        with open(f'{OUT}/fig_{name}.bin','wb') as f: f.write(np.uint32(len(hd)).tobytes()); f.write(hd); [f.write(b.tobytes()) for b in blob]
        if s.haar:                     # shadow of the fringe: computed onto the face from the front, 200 x 200 mm
            M=np.zeros((512,512),np.float32); w=np.random.default_rng(1).dirichlet((1,1,1),160)
            for P_,T_ in s.haar: q=(P_-s.kinn)/s.kk; q=np.einsum('kc,tcd->ktd',w,q[T_]).reshape(-1,3); q=q[q[:,2]<-.050]; i=((q[:,0]+.1)/.2*512).astype(int); j=((.2-q[:,1])/.2*512).astype(int); ok=(i>=0)&(i<512)&(j>=0)&(j<512); M[j[ok],i[ok]]=1
            M=ni.binary_closing(M>0,iterations=3); M=ni.gaussian_filter(ni.shift(M.astype(np.float32),(19,5),order=0),2.2); png(f'{OUT}/pony_{name}.png',(M*255).astype(np.uint8))
        print(name,'points',len(P),'triangles',len(T),'bones',len(s.bones),flush=True)
sch=lambda d,*g:np.maximum.reduce([d]+list(g))      # cross-section
def zwischen(x,a,b): return np.maximum(a-x,x-b)
if __name__=='__main__':
    import helden2 as helden,gegner; helden.ALLE.update(gegner.ALLE)
    for n in sys.argv[1:] or helden.ALLE: t=time.time(); F=helden.ALLE[n](); F.schreib(n,dict(held=1) if n not in gegner.ALLE else {}); print('  %.1f s'%(time.time()-t),flush=True)
