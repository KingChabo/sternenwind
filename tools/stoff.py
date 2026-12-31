"""Painted clothes: lines, panels, badges, folds as a picture over the body. System Python (cairo). stoff.py [name ...]
Sheet 2048x4096 (premultiplied). Parts (angle 0 = front, + = outside/right, -200..200 degrees each): torso y .78-1.36 | arm at 0-1.1 | bein (leg) y 0-.90 | fuss (foot) (x,z) from above
Mask: R metal, G fold shadow, B glow"""
import cairo, math, sys, os, numpy as np
from gesicht import ribbon, catmull, poly, hexc, OUT
W,H=2048,4096
from stoff_rect import RECT
class Tuch:
    def __init__(s): s.f=cairo.ImageSurface(cairo.FORMAT_ARGB32,W,H); s.m=cairo.ImageSurface(cairo.FORMAT_ARGB32,W,H); c=cairo.Context(s.m); c.set_source_rgb(0,0,0); c.paint()
    def ctx(s,b,teil,dreh=0.):
        """drawing surface in millimetres; x = arc length from the front, y = height upward (torso, leg) or length down the arm"""
        x,y,w,h,u,o,um=RECT[teil]; c=cairo.Context(b); c.rectangle(x,y,w,h); c.clip()
        if teil=='fuss': c.translate(x+w/2,y+h); c.scale(w/110.,-h/250.); return c        # x mm, z mm forward from the heel
        c.translate(x+w/2+dreh/400*w,y+h if u<o else y); c.scale(w/(um*1000*400/360),(-h/((o-u)*1000)) if u<o else h/(1.1*445)); c.translate(0,-u*1000 if u<o else 0); return c
    def mal(s,teil,fn,farbe=None,metall=0.,falte=0.,glut=0.,a=1.):
        for d in((0,) if teil=='fuss' else(-360,0,360)):
            if farbe is not None: c=s.ctx(s.f,teil,d); fn(c); (c.set_source_rgba(*hexc(farbe,a)) if isinstance(farbe,str) else c.set_source(farbe)); c.fill()
            c=s.ctx(s.m,teil,d); fn(c); c.set_operator(cairo.OPERATOR_OVER if farbe is not None else cairo.OPERATOR_ADD); c.set_source_rgba(metall,falte,glut,a if farbe is not None else 1.); c.fill()
    def linie(s,teil,P,b,farbe,metall=1.,glatt=True,**k): L=catmull(P,20) if glatt else np.array(P,float); s.mal(teil,lambda c:ribbon(c,L,lambda t:b),farbe,metall,**k)
    def ring(s,teil,y,b,farbe,metall=1.,welle=0.): x=RECT[teil][6]*500; s.linie(teil,[(-x*1.12,y),(-x*.5,y),(0,y+welle),(x*.5,y),(x*1.12,y)],b,farbe,metall)
    def feld(s,teil,P,farbe,metall=0.,glatt=False,**k): L=catmull(P,16) if glatt else np.array(P,float); s.mal(teil,lambda c:poly(c,L),farbe,metall,**k)
    def stern(s,teil,x,y,r,farbe,metall=1.,n=4,inn=.30,**k): s.feld(teil,[(x+math.sin(i*math.pi/n)*r*(inn if i%2 else (1 if i%4==0 or n!=4 else .72)),y+math.cos(i*math.pi/n)*r*(inn if i%2 else (1 if i%4==0 or n!=4 else .72))) for i in range(2*n)],farbe,metall,**k)
    def falte(s,teil,P,b,k=.75): s.mal(teil,lambda c:ribbon(c,catmull(P,14),lambda t:b*math.sin(math.pi*min(1,t*.96+.02))**.8*(1-.45*t)),None,falte=k)
    def falten(s,teil,n,y,l,b,saat=0,x0=None,x1=None,schraeg=.25):
        """folds radiate from a seam"""
        r=np.random.default_rng(saat); U=RECT[teil][6]*500; x0=-U if x0 is None else x0; x1=U if x1 is None else x1
        for i in range(n): x=x0+(x1-x0)*(i+.5+r.uniform(-.3,.3))/n; q=l*r.uniform(.5,1.1); d=schraeg*q*r.uniform(-1,1); s.falte(teil,[(x,y),(x+d*.35,y+q*.45),(x+d,y+q)],b*r.uniform(.6,1.2))
    def speicher(s,n):
        from PIL import Image
        for b,e in((s.f,''),(s.m,'m')): a=np.ndarray((H,W,4),np.uint8,b.get_data())[...,[2,1,0,3]]; Image.fromarray(a if e=='' else a[...,:3]).save(f'{OUT}/stoff{e}_{n}.png',compress_level=2)
def kaya():
    t=Tuch(); GO,TE,NA,WE,DU='#e9bd6a','#49c5bd','#34436f','#fbf9f6','#26304f'; T,A,B='torso','arm','bein'
    # bodice: light centre panel, buttons, seams
    t.feld(T,[(-15,1000),(-24,1100),(-30,1180),(-20,1300),(20,1300),(30,1180),(24,1100),(15,1000)],'#46598f'); 
    for sx in(1,-1): t.linie(T,[(sx*15,995),(sx*24,1100),(sx*30,1180),(sx*20,1300)],2.6,GO); t.linie(T,[(sx*62,995),(sx*58,1080),(sx*70,1150)],1.6,'#5f78b5',0.)
    for y in(1030,1065,1100,1135,1170): t.stern(T,0,y,8.5,GO); t.stern(T,0,y,3.2,'#c8fff2',0.,glut=.5)
    # jacket: decorative seam beside the edge, badge on the back
    for sx in(1,-1): t.linie(T,[(sx*66,1070),(sx*50,1130),(sx*56,1200),(sx*60,1290)],2.2,TE,0.); t.linie(T,[(sx*128,1070),(sx*124,1150),(sx*110,1235)],1.3,'#c9cede',0.)
    x=250.
    for sx in(1,-1): t.linie(T,[(x+sx*3,1235),(x+sx*30,1222),(x+sx*52,1185),(x+sx*40,1150)],4.2,TE,0.); t.linie(T,[(x+sx*3,1215),(x+sx*24,1200),(x+sx*36,1172)],3.0,GO); t.linie(T,[(x+sx*3,1195),(x+sx*15,1180),(x+sx*20,1160)],2.4,TE,0.)
    t.stern(T,x,1190,34,GO); t.stern(T,x,1190,13,'#8ff0e2',0.,glut=.35); t.linie(T,[(x,1155),(x,1080)],2.2,GO); [t.linie(T,[(sx*66,1076),(sx*150,1076),(sx*262,1076)],3.0,TE,0.) for sx in(1,-1)]
    t.falten(T,9,1012,46,7,1,schraeg=.5); t.falten(T,5,1072,40,7,4,110,235); t.falten(T,5,1072,40,7,5,-235,-110)
    for sx in(1,-1): t.falte(T,[(sx*96,1215),(sx*74,1200),(sx*58,1165)],9); t.falte(T,[(sx*100,1190),(sx*86,1160),(sx*84,1120)],8)
    # sleeve and glove (y = mm from the shoulder)
    t.stern(A,24,78,19,TE,0.); t.stern(A,24,78,9,GO); t.linie(A,[(24,104),(24,150)],2.,GO); t.linie(A,[(24,18),(24,52)],2.,GO); t.falten(A,7,30,46,7,7,schraeg=.6); t.falten(A,8,205,-52,8,9,schraeg=.9); t.falten(A,6,238,60,7,10)
    for y in(392,402): t.ring(A,y,2.4,GO)
    t.linie(A,[(20,405),(20,445)],3.,TE,0.,glut=.25)
    # legs: stockings with a side ornament, boots
    t.linie(B,[(66,880),(66,560)],2.2,TE,0.)
    for i,y in enumerate((800,735,670,605)): t.stern(B,66,y,15 if i%2 else 20,TE,0.); t.stern(B,66,y,6,GO)
    t.falten(B,7,585,-34,7,14,schraeg=.8); t.falten(B,7,560,40,7,15,schraeg=.7); t.falten(B,9,840,-60,9,16,schraeg=.5)
    t.feld(B,[(-30,478),(0,500),(30,478),(20,300),(0,140),(-20,300)],TE); t.feld(B,[(-19,470),(0,484),(19,470),(12,310),(0,190),(-12,310)],'#8fe3da')
    for sx in(1,-1): t.linie(B,[(0,502),(sx*31,479),(sx*21,300),(0,136)],4.,GO,1.,False)
    t.stern(B,0,418,24,GO); t.stern(B,0,418,9,'#c8fff2',0.,glut=.6)
    for y in(360,325,290,255): t.linie(B,[(-13,y+5),(0,y-5),(13,y+5)],2.4,GO,1.,False)
    t.feld(B,[(-170,500),(-60,500),(-38,520),(38,520),(60,500),(170,500),(170,600),(-170,600)],None) if False else None
    for y,b in((118,4.5),(128,1.8)): t.ring(B,y,b,GO,1.,-8)
    for sx in(1,-1): t.linie(B,[(sx*60,490),(sx*54,300),(sx*46,140)],1.6,'#cfd4e4',0.); t.falte(B,[(sx*30,150),(sx*48,175),(sx*70,185)],9); t.falte(B,[(sx*36,190),(sx*52,215),(sx*72,220)],7)
    t.falte(B,[(100,330),(118,380),(112,450)],10); t.falte(B,[(-100,330),(-118,380),(-112,450)],10)
    # shoe from above: cap
    F='fuss'; t.feld(F,[(-60,190),(-26,186),(0,172),(26,186),(60,190),(60,260),(-60,260)],NA); t.linie(F,[(-60,190),(-26,186),(0,172),(26,186),(60,190)],4.,GO); t.linie(F,[(-60,60),(-30,66),(0,60),(30,66),(60,60)],2.4,TE,0.)
    return t
def held(jacke,hemd,hell,akz,akz2,gold,glanz,n=4,hose=None,zu=False,arm='eng',stiefel=.5,schien=None,naht='#c9cede',mann=False):
    """general painting; n = points of the badge"""
    t=Tuch(); T,A,B='torso','arm','bein'; k=1.22 if mann else 1.
    if not zu:
        t.feld(T,[(-13*k,1000),(-22*k,1100),(-26*k,1180),(-18*k,1300),(18*k,1300),(26*k,1180),(22*k,1100),(13*k,1000)],hell)
        for sx in(1,-1): t.linie(T,[(sx*13*k,995),(sx*22*k,1100),(sx*26*k,1180),(sx*18*k,1300)],2.4,gold); t.linie(T,[(sx*78*k,1075),(sx*62*k,1140),(sx*66*k,1220),(sx*62*k,1290)],2.2,akz,0.)
        for y in(1040,1080,1120,1160,1200): t.stern(T,0,y,7.5,gold,n=n)
    else:
        for sx in(1,-1): t.linie(T,[(sx*20*k,1000),(sx*34*k,1100),(sx*58*k,1210),(sx*40*k,1295)],3.0,gold); t.linie(T,[(sx*28*k,1000),(sx*44*k,1100),(sx*70*k,1205),(sx*56*k,1290)],2.2,akz,0.)
        for y in(1040,1085,1130,1175): t.linie(T,[(-18*k,y+4),(0,y),(18*k,y+4)],3.0,gold); t.stern(T,-20*k,y+4,7,gold,n=n); t.stern(T,20*k,y+4,7,gold,n=n)
        t.linie(T,[(0,1000),(0,1290)],1.6,akz,0.)
    x=250.
    for a in range(n): w=a*2*math.pi/n; t.linie(T,[(x+math.sin(w)*40,1180+math.cos(w)*40),(x+math.sin(w+.5)*52,1180+math.cos(w+.5)*52),(x+math.sin(w+2*math.pi/n)*40,1180+math.cos(w+2*math.pi/n)*40)],2.4,akz,0.)
    t.stern(T,x,1180,36,gold,n=n); t.stern(T,x,1180,14,akz2,0.,n=n,glut=.35); t.linie(T,[(x,1140),(x,1060)],2.2,gold)
    for sx in(1,-1): t.linie(T,[(sx*66*k,1076),(sx*150,1070),(sx*262,1072)],2.6,akz,0.); t.linie(T,[(sx*128*k,1070),(sx*124*k,1150),(sx*110*k,1235)],1.3,naht,0.); t.falte(T,[(sx*96*k,1215),(sx*74*k,1200),(sx*58*k,1165)],9); t.falte(T,[(sx*100*k,1190),(sx*86*k,1160),(sx*84*k,1120)],8)
    t.falten(T,9,1012,46,7,1,schraeg=.5); t.falten(T,5,1072,40,7,4,110,235); t.falten(T,5,1072,40,7,5,-235,-110)
    t.stern(A,24,78,18,akz2,0.,n=n); t.stern(A,24,78,8,gold,n=n); t.falten(A,7,30,46,7,7,schraeg=.6); t.falten(A,8,205,-52,8,9,schraeg=.9); t.falten(A,6,238,60,7,10); t.linie(A,[(20,405),(20,445)],3.,akz,0.,glut=.25)
    if arm=='eng':
        for y in(330,340): t.ring(A,y,2.4,gold)
        t.linie(A,[(24,104),(24,320)],2.4,akz,0.); [t.linie(A,[(-60,y),(0,y+10),(60,y)],1.8,gold) for y in(352,366)]
    t.linie(B,[(66,880),(66,int(stiefel*1000)+50)],2.6,akz,0.); [t.stern(B,66,y,15,akz2,0.,n=n) for y in(780,690,600)]; t.falten(B,7,585,-34,7,14,schraeg=.8); t.falten(B,7,int(stiefel*1000)+60,40,7,15,schraeg=.7); t.falten(B,9,840,-60,9,16,schraeg=.5)
    o=int(stiefel*1000)-6; u=140; sc=schien or akz; t.feld(B,[(-26,o-20),(0,o),(26,o-20),(17,(o+u)/2),(0,u),(-17,(o+u)/2)],sc); 
    for sx in(1,-1): t.linie(B,[(0,o+2),(sx*27,o-19),(sx*18,(o+u)/2),(0,u-4)],3.6,gold,1.,False); t.falte(B,[(sx*30,150),(sx*48,175),(sx*70,185)],9); t.falte(B,[(sx*36,190),(sx*52,215),(sx*72,220)],7)
    t.stern(B,0,o-(70 if stiefel>.4 else 50),17,gold,n=n)
    for y,b in((118,4.5),(128,1.8)): t.ring(B,y,b,gold,1.,-8)
    F='fuss'; t.feld(F,[(-60,190),(-26,186),(0,172),(26,186),(60,190),(60,260),(-60,260)],hemd); t.linie(F,[(-60,190),(-26,186),(0,172),(26,186),(60,190)],4.,gold); return t
def aus(wer,**k):
    from farben import FARB; c=FARB[wer]; return lambda:held(c['jacke'],c['hemd'],c['hemd2'],c['akzent'],c['akzent2'],c['gold'],c['glanz'],**k)
ALLE={'kaya':kaya,'riku':aus('riku',n=3,mann=True,stiefel=.42,naht='#5a4a52'),'yuna':aus('yuna',n=6,arm='',stiefel=.46),'shin':aus('shin',n=4,mann=True,stiefel=.44,naht='#6a58a0'),'mira':aus('mira',n=6,zu=True,stiefel=.54),'taro':aus('taro',n=3,mann=True,arm='',stiefel=.36),'selene':aus('selene',n=5,arm='',stiefel=.52,naht='#5a4488'),'arion':aus('arion',n=4,zu=True,mann=True,stiefel=.5),'mei':aus('mei',n=5,arm='',stiefel=.34),'bram':aus('bram',n=4,mann=True,arm='',stiefel=.34)}

if __name__=='__main__':
    for n in sys.argv[1:] or ALLE: ALLE[n]().speicher(n)
