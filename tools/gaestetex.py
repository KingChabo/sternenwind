"""Paint for the two heroines with cairo (system Python): luna = moon phases and star signs on coat tails and cape, emi = lattice of the windmill sails on the vest tails.
-> stoff_<name>.png (premultiplied), stoffm_<name>.png (R metal, G shadow, B glow)"""
import cairo,math,numpy as np
from gesicht import catmull,ribbon,hexc,OUT
from PIL import Image
G=2048
def blatt():
    global F,M; F=cairo.ImageSurface(cairo.FORMAT_ARGB32,G,G); M=cairo.ImageSurface(cairo.FORMAT_ARGB32,G,G); c0=cairo.Context(M); c0.set_source_rgb(0,0,0); c0.paint()
def sichern(n):
    for s,a in((F,'stoff'),(M,'stoffm')): q=np.ndarray((G,G,4),np.uint8,s.get_data())[...,[2,1,0,3]]; Image.fromarray(q.copy(),'RGBA').save(f'{OUT}/{a}_{n}.png')
def feld(x0,y0,x1,y1,b,h):
    """two drawing surfaces (colour, mask) measuring b x h"""
    o=[]
    for s in(F,M): c=cairo.Context(s); c.rectangle(x0*G,y0*G,(x1-x0)*G,(y1-y0)*G); c.clip(); c.translate(x0*G,y0*G); c.scale((x1-x0)*G/b,(y1-y0)*G/h); o.append(c)
    return o
def mal(cc,weg,farbe,metall=0,strich=None):
    for i,c in enumerate(cc):
        c.new_path(); weg(c); c.set_source_rgba(*(hexc(farbe) if i==0 else (metall,0,0,1)))
        if strich: c.set_line_width(strich); c.stroke()
        else: c.fill()
GO,GH='#dcb458','#f6e3ab'
def stern(x,y,r,i=.26,h=1.3): return lambda c:([(c.line_to if k else c.move_to)(x+math.sin(k*math.pi/4)*(r if k%2==0 else r*i),y-math.cos(k*math.pi/4)*(r*h if k%4==0 else r if k%2==0 else r*i)) for k in range(8)],c.close_path())
def phase(x,y,r,t):
    """moon with the lit part t: -1 new moon .. 0 full .. 1 new moon (sign = side)"""
    def f(c):
        s=1 if t>=0 else -1; c.save(); c.translate(x,y); c.scale(-s,1); c.arc(0,0,r,-math.pi/2,math.pi/2); q=1-2*abs(t)
        c.save(); c.scale(-q if abs(q)>1e-3 else 1e-3,1); (c.arc if q>0 else c.arc_negative)(0,0,r,math.pi/2 if q>0 else math.pi/2,-math.pi/2) if q<=0 else c.arc_negative(0,0,r,math.pi/2,-math.pi/2); c.restore(); c.close_path(); c.restore()
    return f
def linie(P): return lambda c:([(c.line_to if i else c.move_to)(*p) for i,p in enumerate(P)])
def schoss(cc,b,h,seed,bild):
    """coat tail b x h: night with moon phases between two golden lines at the bottom, a star sign and stardust above"""
    n=40; [mal(cc,lambda c,i=i:(c.rectangle(0,h*(.45+.55*i/n),b,h*.55/n+.004)),(lambda q:'#%02x%02x%02x'%tuple(int(x+(y-x)*q) for x,y in zip((0x27,0x36,0x6b),(0x12,0x18,0x38))))((i/n)**.8)) for i in range(n)]
    for y,s in((.795,.012),(.955,.012),(.780,.004),(.970,.004)): mal(cc,linie([(0,h*y),(b,h*y)]),GO,1,s)
    m=7; [mal(cc,phase(b*(i+.5)/m,h*.875,b*.050,t),GH if t==0 else GO,1) for i,t in enumerate((-.78,-.5,-.25,0,.25,.5,.78))]; [mal(cc,lambda c,i=i:(c.arc(b*(i+.5)/m,h*.875,b*.050,0,7)),'#8f9fd6',0,.005) for i in range(m)]
    P=[(b*x,h*y) for x,y in bild]; mal(cc,linie(P),'#8f9fd6',0,.006); [mal(cc,stern(x,y,.034 if i%2 else .046),GH,1) for i,(x,y) in enumerate(P)]
    r=np.random.default_rng(seed)
    for _ in range(46): x,y=r.uniform(.04,.96)*b,r.uniform(.30,.76)*h; mal(cc,lambda c:(c.arc(x,y,r.uniform(.004,.010),0,7)),'#aebbe8')
if __name__=='__main__':
    blatt(); schoss(feld(0,0,.5,.5,1.,1.6),1.,1.6,4,((.22,.70),(.36,.60),(.33,.47),(.52,.40),(.70,.46),(.66,.60),(.84,.68))); schoss(feld(.5,0,1,.5,1.,1.6),1.,1.6,9,((.16,.52),(.32,.44),(.47,.50),(.60,.62),(.80,.60),(.84,.46),(.62,.40)))
    cc=feld(.5,.5,1,1,1.,3.); schoss(cc,1.,3.,12,((.20,.72),(.34,.62),(.30,.50),(.50,.42),(.72,.47),(.66,.60),(.50,.42))); mal(cc,phase(.42,.62,.21,-.80),GO,1); mal(cc,stern(.50,.60,.075),GH,1); sichern('luna')
    # emi: lattice of a windmill sail: spar in the middle, cross slats, stretched cloth on one half
    blatt(); b,h=1.,1.5; cc=feld(0,0,.75,1,b,h); LA,LD='#e9dcb8','#b9985c'; mal(cc,lambda c:(c.move_to(.50,.30),c.line_to(.93,.30),c.line_to(.93,1.37),c.line_to(.50,1.42),c.close_path()),'#5fa574')
    for i in range(9): y=.30+i*.134; [mal(cc,linie([(.07,y+d),(.93,y+d)]),f,0,s) for d,f,s in((.006,'#2f6247',.024),(0,LA,.017))]
    for x,s in((.07,.018),(.93,.018),(.285,.012),(.715,.012),(.50,.040)): [mal(cc,linie([(x+d,.27),(x+d,1.41)]),f,0,s+e) for d,f,e in((.007,'#2f6247',.006),(0,LA,0))]
    mal(cc,linie([(.50,.27),(.50,1.41)]),LD,0,.006)
    for y in(.42,.86,1.24): mal(cc,lambda c:(c.arc(.50,y,.014,0,7)),'#d9a441',1)
    cc=feld(.75,0,1,1,1.,1.); mal(cc,lambda c:c.rectangle(0,0,1,1),'#fbf3e2'); [mal(cc,lambda c,i=i:c.rectangle(0,(i+.25)/7.5,1,.5/7.5),'#6fb27c') for i in range(8)]      # stripes of the stockings
    sichern('emi')
