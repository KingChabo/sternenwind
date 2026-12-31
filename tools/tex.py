"""Textures: rausch (tileable noise), fels (painted rock faces), wolken (cloud panorama), tufts of leaves, stars. rausch, fels, wolken with $PY (scipy); blatt with system Python (cairo, PIL)"""
import numpy as np, math, sys, os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','tex'); os.makedirs(OUT,exist_ok=True); sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def grad(n,f,seed):
    """tileable value noise with frequency f"""
    r=np.random.default_rng(seed).random((f,f)); x=np.arange(n)/n*f; i=x.astype(int); t=x-i; t=t*t*t*(t*(t*6-15)+10); a=r[i%f][:,i%f]; b=r[i%f][:,(i+1)%f]; c=r[(i+1)%f][:,i%f]; d=r[(i+1)%f][:,(i+1)%f]; u=t[None]; v=t[:,None]; return (a*(1-u)+b*u)*(1-v)+(c*(1-u)+d*u)*v
def png(p,a):
    import netz; netz.png(p,a)
def fbm(n,f,o,seed,g=.5): s=sum(g**k*grad(n,f*2**k,seed+k) for k in range(o)); return (s-s.min())/(s.max()-s.min())
def zellen(n,k,seed):
    """tileable cells: distance, number, second distance"""
    from scipy.spatial import cKDTree
    r=np.random.default_rng(seed); P=r.random((k,2)); Q=np.concatenate([P+[i,j] for i in(-1,0,1) for j in(-1,0,1)]); y,x=np.mgrid[0:n,0:n]/n; w=.012; x=x+(fbm(n,8,3,seed+9)-.5)*w*4; y=y+(fbm(n,8,3,seed+19)-.5)*w*4; d,i=cKDTree(Q).query(np.stack([x,y],-1).reshape(-1,2),k=2,workers=4); return d[:,0].reshape(n,n),(i[:,0]%k).reshape(n,n),d[:,1].reshape(n,n)
def rausch(): n=512; png(OUT+'/rausch.png',(np.stack([fbm(n,4,6,1),fbm(n,4,6,20),fbm(n,16,4,40),grad(n,128,60)],-1)*255).astype(np.uint8))
def fels():
    """rock faces as if painted with a wide brush: one plane per cell; RG = normal, B = brightness, A = edge light"""
    n=1024; N=np.zeros((n,n,2)); B=np.full((n,n),.5); K=np.zeros((n,n))
    for k,s,w in((46,3,1.),(190,7,.55),(700,11,.25)): d,i,e=zellen(n,k,s); r=np.random.default_rng(s); t=r.normal(0,.42,(k,2)); N+=t[i]*w; B+=(r.random(k)[i]-.5)*.36*w; K=np.maximum(K,sm(.010,.0,(e-d)*math.sqrt(k/46))*w)
    B+=(fbm(n,6,6,70)-.5)*.35; N=np.tanh(N); a=np.stack([N[...,0]*.5+.5,N[...,1]*.5+.5,B,K],-1); png(OUT+'/fels.png',(a.clip(0,1)*255).astype(np.uint8))
def wolken():
    """panorama 4096 x 1024: azimuth x height 0-50 degrees. R light from above, G light from the left, B depth, A coverage"""
    W,H=4096,1024; hh=np.zeros((H,W),np.float32); nx=np.zeros((H,W),np.float32); ny=np.zeros((H,W),np.float32); ti=np.zeros((H,W),np.float32); r=np.random.default_rng(4); fx=(fbm(1024,8,6,5)-.5); fy=(fbm(1024,8,6,15)-.5); fx=np.tile(fx,(1,4)); fy=np.tile(fy,(1,4))
    C=[(200,150,520,330),(760,60,330,150),(1180,120,620,420),(1800,70,420,170),(2250,140,560,300),(2760,50,360,130),(3150,130,640,400),(3760,80,430,210),(500,420,260,70),(1500,520,300,70),(2560,470,280,80),(3480,540,260,60)]
    for ci,(cx,cy,b,h) in enumerate(C):
        K=[]
        for k in range(150):          # clouds: wide and flat at the bottom, towers on top
            u=r.normal(0,.36); top=h*max(.12,(1-(abs(u)*1.15)**1.7))*(.62+.38*math.sin(u*7+ci)**2); v=r.random()**.75; q=(.30-.17*v)*h*r.uniform(.55,1.15)*(1-.35*abs(u)); K.append((cx+u*b*.62,cy+v*top+q*.35,q))
        for x,y,q in sorted(K,key=lambda k:-k[2]):
            i0,i1=int(x-q*1.3),int(x+q*1.3); j0,j1=max(int(H-y-q*1.3),0),min(int(H-y+q*1.3),H)
            if j1<=j0: continue
            X=np.arange(i0,i1); Y=np.arange(j0,j1); xi=X%W; g=np.ix_(Y,xi); dx=(X[None]-x)+fx[g]*(q*.9+46); dy=(H-Y[:,None]-y)+fy[g]*(q*.9+46); z=q*q-dx*dx-dy*dy; m=z>0; z=np.sqrt(np.maximum(z,0)); f=z+0*q; o=hh[g]; w=m&(f>o); hh[g]=np.where(w,f,o); nx[g]=np.where(w,dx/q,nx[g]); ny[g]=np.where(w,dy/q,ny[g]); ti[g]=np.where(w,np.clip((H-Y[:,None]-cy)/h,0,1),ti[g])
    from scipy.ndimage import gaussian_filter as gf; bl=lambda a,s:gf(a.astype(np.float32),s,mode=('nearest','wrap'))
    al=sm(2,26,bl(hh,2.5)); fein=np.tile(fbm(1024,14,5,33),(1,4))-.5; L=(bl(ny,5)*.55+bl(ny,14)*.45)*.5+.5+fein*.10; S=bl(nx,7)*.5+.5; t_=bl(ti,5); al*=sm(.02,.20,t_+fein*.30)*sm(.10,.42,al+fein*.5)
    png(OUT+'/wolken.png',(np.stack([L,S,t_,al],-1).clip(0,1)*255).astype(np.uint8))
def blatt():
    """tufts of leaves, 4 cells of 512: linden, cherry blossom, ginkgo, needles. White = bright, grey = shadow inside the bush"""
    import cairo; from PIL import Image
    im=cairo.ImageSurface(cairo.FORMAT_ARGB32,2048,512); r=np.random.default_rng(8)
    for f in range(3):
        n=[78,120,84][f]
        for k in range(n):
            c=cairo.Context(im); c.rectangle(f*512,0,512,512); c.clip(); t=k/n; w=r.uniform(0,6.283); q=(r.random()**.55)*[178,186,180,60][f]; x,y=256+math.cos(w)*q,256+math.sin(w)*q*.92; s=[46,24,38,150][f]*r.uniform(.75,1.2); hell=.52+.48*t-.10*r.random(); c.translate(f*512+x,y); c.rotate(w+math.pi/2+r.normal(0,.6) if f!=3 else w+math.pi/2+r.normal(0,.25)); c.set_source_rgba(hell,hell,hell,1)
            if f==0: c.move_to(0,s*.9); c.curve_to(s*.72,s*.35,s*.42,-s*.6,0,-s); c.curve_to(-s*.42,-s*.6,-s*.72,s*.35,0,s*.9); c.fill()
            elif f==1:
                for a in range(5): c.save(); c.rotate(a*1.2566); c.translate(0,-s*.52); c.scale(.44,.56); c.arc(0,0,s,0,6.284); c.restore(); c.fill()
                c.set_source_rgba(hell*.80,hell*.80,hell*.80,1); c.arc(0,0,s*.20,0,6.284); c.fill()
            elif f==2: c.move_to(0,s*.8); c.curve_to(s*.2,s*.1,s*1.0,-s*.1,s*.86,-s*.42); c.curve_to(s*.6,-s*.9,s*.2,-s*.86,0,-s*.55); c.curve_to(-s*.2,-s*.86,-s*.6,-s*.9,-s*.86,-s*.42); c.curve_to(-s*1.,-s*.1,-s*.2,s*.1,0,s*.8); c.fill()
    c=cairo.Context(im); c.rectangle(3*512,0,512,512); c.clip(); c.translate(3*512+256,0); c.set_line_cap(cairo.LINE_CAP_ROUND)
    def zweig(x,y,w,l,h0,h1):                    # a branch of dense needles, pointed at the front
        n=max(6,int(l/5.5)); dx,dy=math.sin(w),-math.cos(w)
        for k in range(n+1):
            u=k/n; px,py=x+dx*l*u,y+dy*l*u; g=h0+(h1-h0)*u; nl=(30*(1-u)**.7+9)*min(1,l/90+.35)
            for e in(-1,1): a=w+e*(.78-.30*u)+r.normal(0,.08); q=max(0,min(1,g-.08*(e<0)+r.normal(0,.03))); c.set_source_rgba(q,q,q,1); c.set_line_width(8.5-3*u); c.move_to(px,py); c.line_to(px+math.sin(a)*nl,py-math.cos(a)*nl); c.stroke()
    for lage,(h0,h1) in enumerate(((.40,.62),(.52,.84),(.60,1.0))):
        for k in range(11):
            u=(k+.33*lage)/11; y=500-u*440; l=(205*(1-u)**.75+26)*(1.,.90,.74)[lage]*r.uniform(.9,1.08)
            for e in(-1,1): zweig(e*2,y,e*(1.02-.34*u+r.normal(0,.05)),l,h0,h1)
    zweig(0,505,0,480,.62,1.0)
    a=np.ndarray((512,2048,4),np.uint8,im.get_data())[...,[2,1,0,3]].astype(np.float32); al=a[...,3:]/255; rgb=np.where(al>.02,a[...,:3]/np.maximum(al,.02),0); m=(al>.5)*1.; ke=np.exp(-(np.arange(-20,21)/8.)**2/2); ke/=ke.sum(); g=lambda x:np.apply_along_axis(lambda v:np.convolve(v,ke,'same'),1,np.apply_along_axis(lambda v:np.convolve(v,ke,'same'),0,x[...,0]))[...,None]; fuell=g(rgb[...,:1]*m)/np.maximum(g(m),1e-3); rgb=np.where(al>.6,rgb,fuell); Image.fromarray(np.concatenate([rgb,a[...,3:]],-1).clip(0,255).astype(np.uint8),'RGBA').save(OUT+'/blatt.png')
T=dict(rausch=rausch,fels=fels,wolken=wolken,blatt=blatt)
if __name__=='__main__': [T[k]() for k in(sys.argv[1:] or T)]
