"""Anime faces as pictures: eyes (open, half, closed, smiling), iris, shine, brows, mouths. System Python (cairo).
Sheet 2048x2048: row 0 whites of the eyes, 1 lashes/lid, 2 iris | shine | mouth 0-3 (256 each) above mouth 4-7, 3 brows neutral/angry/sad
1 eye cell = 60 mm wide, mouth cell = 50 mm. x grows outward (temple)."""
import cairo, math, sys, os, numpy as np
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','gen'); S=512; K=S/60.
def hexc(h,a=1.): h=h.lstrip('#'); return tuple(int(h[i:i+2],16)/255 for i in(0,2,4))+(a,)
def mix(a,b,t): return tuple(a[i]*(1-t)+b[i]*t for i in range(3))+(1.,)
def catmull(P,n=24):
    P=[np.array(p,float) for p in P]; P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; o=[]
    for i in range(1,len(P)-2):
        for t in np.linspace(0,1,n,endpoint=False):
            a,b,c,d=P[i-1:i+3]; o.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    return np.array(o+[P[-2]])
def poly(c,P):
    c.move_to(*P[0]); [c.line_to(*p) for p in P[1:]]; c.close_path()
def ribbon(c,L,w):
    """stroke with changing width w(t) to the left/right"""
    d=np.gradient(L,axis=0); n=np.stack([-d[:,1],d[:,0]],1)/(np.linalg.norm(d,axis=1)[:,None]+1e-9); t=np.linspace(0,1,len(L)); a=np.array([w(x) for x in t]); lo=a[:,0] if a.ndim>1 else a/2; hi=a[:,1] if a.ndim>1 else a/2
    poly(c,np.concatenate([L+n*hi[:,None],(L-n*lo[:,None])[::-1]]))
class Blatt:
    def __init__(s): s.b=cairo.ImageSurface(cairo.FORMAT_ARGB32,2048,2048)
    def feld(s,x,y,w=S,mm=60.,oy=0.):
        c=cairo.Context(s.b); c.rectangle(x,y,w,w); c.clip(); c.translate(x+w/2,y+w/2+oy); c.scale(w/mm,w/mm); c.set_antialias(cairo.ANTIALIAS_BEST); return c
def lids(E,o):
    """upper and lower lid for the opening o (1 open, 0 closed)"""
    up=[(-17.5,4.0),(-15.0,-3.6),(-8.5,-9.6),(1,-11.6),(10.5,-10.4),(17.5,-5.4),(20.8,.4)]; lo=[(-17.5,4.0),(-13,9.6),(-5,12.8),(4,13.4),(12,11.2),(18,5.6),(20.8,.4)]
    if E.get('mann'): up=[(-17,3.0),(-14.5,-3.2),(-8,-8.4),(1,-10.6),(10,-9.2),(17,-4.6),(20.5,-.6)]; lo=[(-17,3.0),(-12,8.2),(-5,10.8),(4,11.2),(12,9.0),(17.5,4.2),(20.5,-.6)]
    ho=E.get('hoch',1.); up=[(x,y*ho) for x,y in up]; lo=[(x,y*(ho*.94 if ho<1 else 1)) for x,y in lo]
    tilt=E.get('tilt',0.); up=[(x,y-x*tilt) for x,y in up]; lo=[(x,y-x*tilt) for x,y in lo]
    z=[(x,y*.35+7.2-abs(x)*.03) for x,y in lo]; U=[(a[0],a[1]*o+b[1]*(1-o)) for a,b in zip(up,z)]; L=[(a[0],a[1]*(.35+.65*o)+b[1]*(.65-.65*o)) for a,b in zip(lo,z)]
    return catmull(U),catmull(L)
def auge(B,E):
    lash=hexc(E['wimper']); lid=hexc(E.get('lid','#b9705e'))
    for f,o in enumerate([1.,.45,0.,-1.]):
        c=B.feld(f*S,0)
        if o>=0: U,L=lids(E,max(o,.0))
        if o>0:
            poly(c,np.concatenate([U,L[::-1]])); c.clip_preserve(); g=cairo.LinearGradient(0,-15,0,14); g.add_color_stop_rgba(0,.70,.70,.82,1); g.add_color_stop_rgba(.30,.90,.90,.96,1); g.add_color_stop_rgba(.55,.985,.985,1,1); c.set_source(g); c.fill()
        c=B.feld(f*S,S)
        if E.get('sommer'):                          # freckles below the eye
            for x,y,r in((-9,19.5,.75),(-4.5,21.5,.6),(-1,18.8,.8),(3.5,21.0,.7),(7.5,19.0,.6),(-6.5,24.0,.55),(1.0,24.2,.6),(11,21.6,.5)): c.arc(x,y,r,0,7); c.set_source_rgba(*hexc('#c9785c')[:3],.62); c.fill()
        if o==-1 and E.get('lippe'):                 # wink: flat arc with a sweep and lid crease
            A=catmull([(-17.5,7.4),(-10,3.0),(0,1.2),(10,1.6),(18,4.2),(23.5,2.6)]); ribbon(c,A,lambda t:((.5+3.7*math.sin(math.pi*min(1,t*.93))**.9)*(1 if t<.9 else (1-t)/.1),.5*(1-t))); c.set_source_rgba(*lash); c.fill()
            for x,y,dx,dy,w in((14.5,3.0,7.6,4.4,2.1),(18.5,3.4,6.6,-3.6,2.0)): ribbon(c,catmull([(x,y),(x+dx*.55,y+dy*.35),(x+dx,y+dy)],8),lambda t:w*(1-t)); c.fill()
            ribbon(c,catmull([(-12,-1.6),(-3,-4.6),(8,-4.4),(15,-1.8)]),lambda t:1.0*math.sin(math.pi*min(.97,max(.03,t)))**.6); c.set_source_rgba(*lid[:3],.9); c.fill()
            continue
        if o==-1:                                    # closed while smiling: upward arc
            A=catmull([(-17,6),(-10,-1.5),(1,-4.5),(11,-2.2),(19.5,5.5)]); ribbon(c,A,lambda t:(.9+1.9*math.sin(math.pi*min(1,t*1.05))**.6,.6+.6*t)); c.set_source_rgba(*lash); c.fill()
            for x,y,dx,dy in((17,2.5,6.5,-1.5),(18.7,4.6,5.6,1.2)): ribbon(c,np.linspace((x,y),(x+dx,y+dy),12),lambda t:1.9*(1-t)); c.fill()
            continue
        if o>0:                                       # lid crease
            F=[(x*.93+.6,y-(4.6 if not E.get('mann') else 3.4)*(.75+.25*o)) for x,y in U[18:-8]]; ribbon(c,np.array(F),lambda t:.55*math.sin(math.pi*t)**.5+.1); c.set_source_rgba(*lid[:3],.85); c.fill()
        th=(1.0 if not E.get('mann') else .78)*E.get('kraft',1.); base=U if o>0 else L
        # lash line: thin inside, wide outside, with a sweep
        end=base[-1]; wing=np.array([end+np.array(v) for v in((2.0,-.6),(3.9,-1.9),(5.4,-3.6))]) if not E.get('mann') else np.array([end+np.array(v) for v in((1.4,-.2),(2.6,-.8))]); A=np.concatenate([base,wing])
        ribbon(c,A,lambda t:((.55+4.1*math.sin(min(1,t*1.16)*math.pi*.62)**1.6*(1 if t<.86 else max(0,(1-t)/.14)))*th,.8*(1-t*.5) if t<.97 else 0)); c.set_source_rgba(*lash); c.fill()
        if not E.get('mann'):
            n=len(base)
            for q,dx,dy,w in((.80,4.6,-4.6,2.0),(.90,5.6,-3.0,2.0)): p=base[int(q*(n-1))]+np.array([0,-1.4]); ribbon(c,catmull([p,p+np.array([dx*.55,dy*.35]),p+np.array([dx,dy])],8),lambda t:w*(1-t)); c.fill()
        g=cairo.LinearGradient(-18,0,20,0); w2=hexc(E.get('wimper2',E['wimper'])); g.add_color_stop_rgba(0,*w2[:3],0); g.add_color_stop_rgba(.65,*w2[:3],0); g.add_color_stop_rgba(1,*w2[:3],.8); ribbon(c,A,lambda t:((.4+3.6*math.sin(min(1,t*1.16)*math.pi*.62)**1.6*(1 if t<.86 else max(0,(1-t)/.14)))*th,0)); c.set_source(g); c.fill()
        if o>0:                                       # lower lid
            q=L[int(len(L)*.38):]; ribbon(c,q,lambda t:.25+.95*t); c.set_source_rgba(*lash[:3],.9); c.fill(); q=L[:int(len(L)*.40)]; ribbon(c,q,lambda t:.35); c.set_source_rgba(*lid[:3],.55); c.fill()
            if not E.get('mann'):
                for k in(.70,.82): p=L[int(k*(len(L)-1))]; ribbon(c,np.linspace(p,p+np.array([1.8,2.6]),8),lambda t:.9*(1-t)); c.set_source_rgba(*lash); c.fill()
    # iris
    c=B.feld(0,2*S); rx,ry=E.get('irisg',(12.2,15.4)) if not E.get('mann') else (9.6,12.0); a,b,d=[hexc(h) for h in E['iris']]
    def el(x,y,w,h): c.save(); c.translate(x,y); c.scale(w,h); c.arc(0,0,1,0,2*math.pi); c.restore()
    g=cairo.LinearGradient(0,-ry,0,ry); [g.add_color_stop_rgba(t,*q) for t,q in((0,mix(a,(0,0,0),.30)),(.34,a),(.62,b),(1,d))]; el(0,0,rx,ry); c.set_source(g); c.fill()
    c.save(); el(0,0,rx,ry); c.clip()
    r=np.random.default_rng(3)                        # fine rays
    for i in range(46):
        w=i/46*2*math.pi+r.uniform(-.05,.05); q=r.uniform(.45,.62); c.move_to(math.cos(w)*rx*q,math.sin(w)*ry*q); c.line_to(math.cos(w)*rx*.93,math.sin(w)*ry*.93); c.set_line_width(r.uniform(.2,.55)); c.set_source_rgba(*(d if i%2 else a)[:3],.35 if math.sin(w)>-.2 else .12); c.stroke()
    g=cairo.RadialGradient(0,ry*.62,0,0,ry*.62,rx*1.05); g.add_color_stop_rgba(0,*mix(d,(1,1,1),.55)[:3],.95); g.add_color_stop_rgba(.45,*d[:3],.55); g.add_color_stop_rgba(1,*d[:3],0); c.set_source(g); el(0,ry*.6,rx*1.05,ry*.6); c.fill()
    g=cairo.LinearGradient(0,-ry,0,-ry*.1); g.add_color_stop_rgba(0,*mix(a,(0,0,.05),.65)[:3],.9); g.add_color_stop_rgba(1,*a[:3],0); c.set_source(g); c.paint(); c.restore()
    el(0,0,rx-.55,ry-.55); c.set_line_width(1.15); c.set_source_rgba(*mix(a,(0,0,0),.55)); c.stroke()
    g=cairo.LinearGradient(0,-7,0,7); g.add_color_stop_rgba(0,*mix(a,(0,0,0),.82)); g.add_color_stop_rgba(1,*mix(a,(0,0,0),.45)); el(0,-.6,rx*.36,ry*.42); c.set_source(g); c.fill()
    el(0,-.6,rx*.52,ry*.58); c.set_line_width(.5); c.set_source_rgba(*mix(b,(1,1,1),.3)[:3],.45); c.stroke()
    # shine (not mirrored)
    c=B.feld(S,2*S); k=E.get('glanz',1.) if not E.get('mann') else .78
    for x,y,w,h,al in((-4.6*k,-6.6*k,3.9*k,4.7*k,1),(5.6*k,6.8*k,1.9*k,2.3*k,.95),(-1.0*k,-1.2*k,1.0*k,1.1*k,.8)): c.save(); c.translate(x,y); c.rotate(-.25); c.scale(w,h); c.arc(0,0,1,0,2*math.pi); c.restore(); c.set_source_rgba(1,1,1,al); c.fill()
    # brows
    br=hexc(E['braue'])
    for f,(iy,oy,my) in enumerate(((1.0,2.2,-3.6),(5.2,-3.2,-2.4),(-3.2,4.6,-1.8))):
        c=B.feld(f*S,3*S); A=catmull([(-17,iy),(-6,iy*.4+my*.8),(6,my),(20,oy)]); m=(1.5 if E.get('mann') else 1.)*E.get('dick',1.); ribbon(c,A,lambda t:m*(.9+1.5*math.sin(math.pi*min(1,t*1.2+.18)))*(1 if t<.9 else (1-t)/.1)); c.set_source_rgba(*br); c.fill()
def mund(B,E):
    line=hexc('#8c3f3a'); inn=hexc('#8e2f38'); zu=hexc('#e8848a'); lip=hexc('#d9786f')
    def F(i): return B.feld(1024+(i%4)*256,1024+(i//4)*256,256,50.)
    def st(c,P,w,col=line): ribbon(c,catmull(P,16),lambda t:w*math.sin(math.pi*min(.97,max(.03,t)))**.45); c.set_source_rgba(*col); c.fill()
    def shade(c,y=4.4,w=5.): ribbon(c,catmull([(-w/2,y),(0,y+.6),(w/2,y)],12),lambda t:.9*math.sin(math.pi*t)); c.set_source_rgba(*lip[:3],.42); c.fill()
    def auf(c,P,Q,z=True):
        U=catmull(P,16);L=catmull(Q,16); poly(c,np.concatenate([U,L[::-1]])); c.save(); c.clip(); c.set_source_rgba(*inn); c.paint(); c.save(); c.translate(0,Q[len(Q)//2][1]+.4); c.scale(1.15,.62); c.arc(0,0,4.4,0,2*math.pi); c.restore(); c.set_source_rgba(*zu); c.fill()
        if z: c.rectangle(-9,P[0][1]-3,18,4.2); c.set_source_rgba(1,1,1,1); c.fill()
        c.restore(); ribbon(c,U,lambda t:1.05); c.set_source_rgba(*line); c.fill(); ribbon(c,L,lambda t:.8*math.sin(math.pi*t)**.5); c.set_source_rgba(*line); c.fill()
    def lippen(c,w,y0,y1):                            # curved smile, pink lower lip with shine
        A=catmull([(-w,y0),(-w*.5,y1*.62),(-w*.16,y1),(0,y1*.90),(w*.16,y1),(w*.5,y1*.62),(w,y0)],16); a,b=int(len(A)*.20),int(len(A)*.80); Q=A[a:b]; t=np.linspace(0,1,len(Q)); Z=Q+np.stack([0*t,4.3*np.sin(math.pi*t)**.72],1)
        poly(c,np.concatenate([Q,Z[::-1]])); g=cairo.LinearGradient(0,y1,0,y1+4.6); g.add_color_stop_rgba(0,.86,.40,.43,1); g.add_color_stop_rgba(1,.97,.60,.59,1); c.set_source(g); c.fill()
        c.save(); c.translate(.5,y1+2.7); c.scale(2.0,.55); c.arc(0,0,1,0,2*math.pi); c.restore(); c.set_source_rgba(1,.97,.95,.9); c.fill()
        ribbon(c,A,lambda t:.55+.75*abs(2*t-1)**1.5+.35*math.sin(math.pi*t)); c.set_source_rgba(*hexc('#5e1c26')); c.fill()
        for q in(-1,1): ribbon(c,catmull([(q*(w+.5),y0-1.0),(q*w,y0),(q*(w-.6),y0+.7)],8),lambda t:1.0*math.sin(math.pi*min(.97,max(.03,t)))**.5); c.fill()
    if E.get('lippe'): lippen(F(0),9.2,-.7,.9); lippen(F(1),12.0,-3.2,1.4)
    c=F(0) if not E.get('lippe') else cairo.Context(cairo.ImageSurface(cairo.FORMAT_ARGB32,8,8)); st(c,[(-6.6,-.5),(-3,.5),(0,.15),(3,.5),(6.6,-.5)],1.1); shade(c)
    c=F(1) if not E.get('lippe') else c; st(c,[(-8,-1.8),(-4,.5),(0,1.0),(4,.5),(8,-1.8)],1.2); shade(c,4.8)
    auf(F(2),[(-5,-1),(0,-1.6),(5,-1)],[(-5,-1),(0,3.2),(5,-1)],False)
    auf(F(3),[(-8,-2.6),(0,-1.8),(8,-2.6)],[(-8,-2.6),(-4.6,4.2),(0,6.2),(4.6,4.2),(8,-2.6)])
    auf(F(4),[(-3,0),(0,-3),(3,0)],[(-3,0),(0,3.6),(3,0)],False)
    c=F(5); st(c,[(-6,.9),(0,-.4),(6,.9)],1.25); shade(c,3.6)
    auf(F(6),[(-7,0),(0,-3.0),(7,0)],[(-7,0),(-5,3.6),(0,4.0),(5,3.6),(7,0)])
    c=F(7); st(c,[(-6,1.2),(0,-.6),(6,1.2)],1.1); shade(c,3.6)
G={ # lash, iris (top, middle, bottom), brow
 'leib_w':dict(wimper='#250d16',wimper2='#8e2a35',lid='#c4606a',iris=['#35131f','#8f343c','#ee8f74'],braue='#7a1d2a',tilt=.095,dick=2.5,kraft=1.42,hoch=.80,irisg=(11.0,12.4),glanz=.84,lippe=1),
 'leib_m':dict(wimper='#1f181c',wimper2='#4a3a42',iris=['#2f4a46','#5f9a86','#d6f2cc'],braue='#3a2c30',mann=1,tilt=.05,dick=1.25,kraft=1.1),
 'luna':dict(wimper='#2b1c18',wimper2='#8a6a34',lid='#b57a58',iris=['#6b3f0e','#d59a2c','#ffeaa0'],braue='#a07c3c',tilt=.060,hoch=.80,kraft=1.20,dick=1.10,irisg=(11.0,12.6),glanz=.84),
 'emi':dict(wimper='#4a1f1c',wimper2='#b04f42',lid='#d58a78',iris=['#1f4a30','#4fa066','#d6f4a8'],braue='#cf6a58',tilt=-.010,hoch=.90,kraft=1.15,dick=.95,irisg=(11.6,13.2),glanz=.88,sommer=1),
 'kaya':dict(wimper='#23303f',wimper2='#2f7f86',iris=['#0d5f73','#1fb6b0','#c9f7a6'],braue='#3f9c97',tilt=.02),
 'riku':dict(wimper='#1b1214',wimper2='#7a1d1a',iris=['#7a1a10','#e8641c','#ffd86b'],braue='#2a1d20',mann=1,tilt=.05),
 'yuna':dict(wimper='#3b3350',wimper2='#7d74b8',iris=['#2b4aa0','#5b9ff0','#d3f3ff'],braue='#9a92c4',tilt=-.02),
 'shin':dict(wimper='#33231f',wimper2='#6b3fa0',iris=['#43208f','#8d54e6','#f0c2ff'],braue='#b08a4e',mann=1,tilt=.03),
 'mira':dict(wimper='#1f2c46',wimper2='#3f7fb8',iris=['#1c4f86','#48a4dc','#d2f6ff'],braue='#4f98d0',tilt=.04),
 'taro':dict(wimper='#2a1a12',wimper2='#a0461c',iris=['#7a3410','#e89028','#ffe48a'],braue='#5c2e1c',mann=1,tilt=.0),
 'selene':dict(wimper='#1c1430',wimper2='#7a48c4',iris=['#4a1f86','#b05ae0','#ffc8f4'],braue='#4a3480',tilt=.05),
 'arion':dict(wimper='#33443f',wimper2='#3aa596',iris=['#1a5c50','#3cbf9c','#e6ffb8'],braue='#8fb8ac',mann=1,tilt=.04),
 'mei':dict(wimper='#33241c',iris=['#4a2c18','#93602f','#e6b468'],braue='#6b4428'),
 'bram':dict(wimper='#26221f',iris=['#27421f','#5d8f3c','#cfe58a'],braue='#8a8a90',mann=1),
 'glut':dict(wimper='#200a08',iris=['#a01805','#ff5a10','#ffe08a'],braue='#20100e',mann=1,tilt=.08)}
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    for n in sys.argv[1:] or G:
        B=Blatt(); auge(B,G[n]); mund(B,G[n]); a=np.ndarray((2048,2048,4),np.uint8,B.b.get_data()).astype(np.float32)[...,[2,1,0,3]]; al=a[...,3:4]/255; rgb=np.where(al>0,a[...,:3]/np.maximum(al,1e-4),0)
        # pull colour under transparent edges, or dark seams appear
        from PIL import Image, ImageFilter
        im=Image.fromarray(np.concatenate([a[...,:3],a[...,3:]],-1).clip(0,255).astype(np.uint8),'RGBA'); acc=np.concatenate([a[...,:3],a[...,3:]],-1)
        for r in(3,9): b=np.stack([np.asarray(Image.fromarray(a[...,i].clip(0,255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)),np.float32) for i in range(4)],-1); acc=acc+b*(.02 if r==3 else .001)
        rgb2=acc[...,:3]/np.maximum(acc[...,3:],1e-3)*255; o=np.concatenate([np.where(al>.98,rgb,rgb2),a[...,3:]],-1).clip(0,255).astype(np.uint8); Image.fromarray(o,'RGBA').save(f'{OUT}/gesicht_{n}.png')
