# icons for the display (system Python with cairo)
import cairo, math, os
from math import pi, sin, cos
O = os.path.join(os.path.dirname(__file__), "../assets/ui"); N = 160
F = dict(wind=(.30, .86, .70), glut=(1, .47, .20), frost=(.42, .78, 1), blitz=(.70, .46, 1))
def neu():
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, N, N); c = cairo.Context(s); c.translate(N/2, N/2); c.scale(N/2, N/2); c.set_line_cap(1); c.set_line_join(1); return s, c
def zu(s, n): s.write_to_png(f"{O}/{n}.png")
def hell(f, k): return tuple(x + (1-x)*k if k > 0 else x*(1+k) for x in f)
def fuell(c, f, rand=.07, rf=(1, 1, 1), y0=-.8, y1=.8):
    p = c.copy_path(); g = cairo.LinearGradient(0, y0, 0, y1); g.add_color_stop_rgb(0, *hell(f, .45)); g.add_color_stop_rgb(1, *hell(f, -.12))
    if rand: c.set_source_rgb(*rf); c.set_line_width(rand*2); c.stroke_preserve()
    c.set_source(g); c.fill()
def stern(c, x, y, r, i=.4, n=4, d=0):
    for k in range(2*n): w = k*pi/n - pi/2 + d; q = r if k % 2 == 0 else r*i; (c.line_to if k else c.move_to)(x+cos(w)*q, y+sin(w)*q)
    c.close_path()
def flamme(c, x, y, s):
    c.move_to(x, y+s); c.curve_to(x-.85*s, y+.95*s, x-.80*s, y+.1*s, x-.38*s, y-.18*s); c.curve_to(x-.34*s, y+.05*s, x-.22*s, y+.12*s, x-.14*s, y+.10*s); c.curve_to(x-.30*s, y-.45*s, x+.02*s, y-.75*s, x+.18*s, y-1.0*s); c.curve_to(x+.14*s, y-.55*s, x+.75*s, y-.25*s, x+.70*s, y+.35*s); c.curve_to(x+.66*s, y+.8*s, x+.35*s, y+1.0*s, x, y+s); c.close_path()
def blitz(c, x, y, s): 
    for k, (a, b) in enumerate([(.22, -1), (-.55, .12), (-.06, .12), (-.24, 1), (.58, -.22), (.08, -.22), (.46, -1)]): (c.line_to if k else c.move_to)(x+a*s, y+b*s)
    c.close_path()
def flocke(c, x, y, s, f, b=.11):
    for ww, ff in ((b*2.1, (1, 1, 1)), (b, f)):
        c.set_source_rgb(*ff); c.set_line_width(ww*s)
        for k in range(6):
            w = k*pi/3; c.move_to(x, y); c.line_to(x+cos(w)*s*.92, y+sin(w)*s*.92)
            for q, l in ((.52, .30), (.74, .18)):
                for d in (-1, 1): c.move_to(x+cos(w)*s*q, y+sin(w)*s*q); c.line_to(x+cos(w)*s*q+cos(w+d*1.0)*s*l, y+sin(w)*s*q+sin(w+d*1.0)*s*l)
        c.stroke()
def wirbel(c, x, y, s, f, b=.15):
    for ww, ff in ((b*2.0, (1, 1, 1)), (b, f)):
        c.set_source_rgb(*ff); c.set_line_width(ww*s)
        for (yy, x1, r, d) in ((-.30, .30, .30, -1), (.05, .55, .26, -1), (.38, .10, .25, 1)):
            c.move_to(x-.85*s, y+yy*s); c.line_to(x+x1*s, y+yy*s); cy = y+(yy+d*r)*s
            (c.arc_negative if d < 0 else c.arc)(x+x1*s, cy, r*s, pi/2 if d < 0 else -pi/2, -pi*.95 if d < 0 else pi*.95)
        c.stroke()
def klinge(c, x, y, s, w, b=.16):
    c.save(); c.translate(x, y); c.rotate(w); c.move_to(0, -s); c.line_to(b*s, -.72*s); c.line_to(b*.8*s, .45*s); c.line_to(-b*.8*s, .45*s); c.line_to(-b*s, -.72*s); c.close_path(); c.rectangle(-.34*s, .45*s, .68*s, .11*s); c.rectangle(-.07*s, .56*s, .14*s, .38*s); c.restore()
def pfeil(c, x, y, s, w):
    c.save(); c.translate(x, y); c.rotate(w); c.move_to(0, -s); c.line_to(.26*s, -.52*s); c.line_to(.07*s, -.58*s); c.line_to(.07*s, .55*s); c.line_to(.24*s, .95*s); c.line_to(0, .78*s); c.line_to(-.24*s, .95*s); c.line_to(-.07*s, .55*s); c.line_to(-.07*s, -.58*s); c.line_to(-.26*s, -.52*s); c.close_path(); c.restore()
def kristall(c, x, y, s, w=0):
    c.save(); c.translate(x, y); c.rotate(w); c.move_to(0, -s); c.line_to(.34*s, -.45*s); c.line_to(.26*s, .7*s); c.line_to(0, s); c.line_to(-.26*s, .7*s); c.line_to(-.34*s, -.45*s); c.close_path(); c.restore()
W = (1, 1, 1)
for e, f in F.items():
    s, c = neu()
    if e == "wind": wirbel(c, .0, 0, .92, f)
    elif e == "glut": flamme(c, 0, 0, .84); fuell(c, f); flamme(c, .03, .40, .40); c.set_source_rgb(1, .88, .5); c.fill()
    elif e == "frost": flocke(c, 0, 0, .92, f)
    else: blitz(c, 0, 0, .86); fuell(c, f)
    zu(s, "e_"+e)
def sym(n, e, tu):
    s, c = neu(); tu(c, F[e]); zu(s, n)
def S(n, e, a, b): sym(f"s_{n}_e", e, a); sym(f"s_{n}_q", e, b)
def z1(c, f): wirbel(c, -.05, .12, .78, f, .13); klinge(c, .30, -.18, .62, .7); fuell(c, W, .07, f)
def z2(c, f):
    for ww, ff in ((.24, W), (.12, f)):
        c.set_source_rgb(*ff); c.set_line_width(ww)
        for k in range(5): y = .72-k*.33; r = .16+k*.17; c.save(); c.translate(.05*sin(k*1.7), y); c.scale(1, .34); c.arc(0, 0, r, .3, 2*pi-.5); c.restore(); c.stroke()
def r1(c, f):
    for k, q in enumerate((.42, .55, .72)): flamme(c, -.55+k*.55, .72-q, q); fuell(c, f, .06)
def r2(c, f): c.arc(.12, .22, .50, 0, 2*pi); fuell(c, f); [stern(c, .12+cos(w)*.86, .22+sin(w)*.86, .13, .5, 3, w+pi/2) or fuell(c, f, .03) for w in (-2.9, -2.4, -1.9)]; flamme(c, .12, .26, .34); c.set_source_rgb(1, .9, .5); c.fill()
def y1(c, f):
    for k in range(6): kristall(c, cos(k*pi/3-pi/2)*.42, sin(k*pi/3-pi/2)*.42, .42, k*pi/3); fuell(c, f, .05)
    c.arc(0, 0, .16, 0, 7); fuell(c, W, .05, f)
def y2(c, f):
    for x, y, q in ((-.45, .1, .62), (.05, -.12, .74), (.52, .22, .55)): pfeil(c, x, y, q, pi+.28); fuell(c, f, .06)
def sh1(c, f): blitz(c, -.18, .05, .72); fuell(c, f); c.move_to(.1, .3); c.line_to(.85, .3); c.move_to(.25, 0); c.line_to(.85, 0); c.move_to(.4, -.3); c.line_to(.85, -.3); c.set_source_rgb(*W); c.set_line_width(.11); c.stroke()
def sh2(c, f):
    c.arc(0, 0, .80, 0, 7); c.set_source_rgb(*W); c.set_line_width(.20); c.stroke(); c.arc(0, 0, .80, 0, 7); c.set_source_rgb(*f); c.set_line_width(.10); c.stroke(); blitz(c, 0, 0, .56); fuell(c, f)
def m1(c, f):
    for ww, ff in ((.24, W), (.13, f)): c.set_source_rgb(*ff); c.set_line_width(ww); c.arc(0, .05, .66, -2.8, 1.6); c.stroke()
    klinge(c, -.05, 0, .60, .4); fuell(c, W, .07, f)
def m2(c, f):
    for x, h, w in ((-.62, .42, -.5), (.62, .42, .5), (-.32, .6, -.25), (.32, .6, .25), (0, .78, 0)): kristall(c, x, .72-h, h, w); fuell(c, f, .055)
def t1(c, f): flamme(c, -.42, .18, .52); fuell(c, f, .06); pfeil(c, .22, -.12, .78, .85); fuell(c, W, .07, f)
def t2(c, f):
    for k in range(3): w = k*2*pi/3-pi/2; c.save(); c.translate(cos(w)*.48, sin(w)*.48); c.rotate(w+pi*.9); flamme(c, 0, 0, .44); c.restore(); fuell(c, f, .055)
def se1(c, f):
    P = [(-.7, .5), (-.2, -.25), (.28, .30), (.72, -.45)]
    for ww, ff in ((.20, W), (.09, f)): c.set_source_rgb(*ff); c.set_line_width(ww); [(c.line_to if k else c.move_to)(*p) for k, p in enumerate(P)]; c.stroke()
    for p in P: stern(c, *p, .27, .42); fuell(c, f, .05)
def se2(c, f): 
    c.save(); c.scale(1, .42); c.arc(0, -1.25, .85, 0, 7); c.restore(); fuell(c, (.30, .22, .55), .06, f)
    for x, y, q in ((-.4, .25, .26), (.1, .62, .34), (.5, .1, .24)): c.move_to(x+.1, -.5); c.line_to(x, y); c.set_source_rgba(*W, .8); c.set_line_width(.07); c.stroke(); stern(c, x, y, q, .42); fuell(c, f, .05)
def a1(c, f): c.move_to(0, -.85); c.curve_to(.35, -.62, .6, -.6, .74, -.6); c.curve_to(.76, .2, .4, .65, 0, .88); c.curve_to(-.4, .65, -.76, .2, -.74, -.6); c.curve_to(-.6, -.6, -.35, -.62, 0, -.85); fuell(c, f, .08); wirbel(c, -.02, -.02, .45, W, .17)
def a2(c, f): klinge(c, 0, -.02, .92, pi, .20); fuell(c, f, .07); [(c.move_to(d*.42, .55), c.line_to(d*.78, .30), c.move_to(d*.36, .82), c.line_to(d*.80, .75)) for d in (-1, 1)]; c.set_source_rgb(*W); c.set_line_width(.11); c.stroke()
def pfote(c, x, y, s, w=0.):
    c.save(); c.translate(x, y); c.rotate(w); c.scale(s, s); c.new_path(); c.move_to(0, .02); c.curve_to(.30, .0, .52, .34, .50, .58); c.curve_to(.48, .86, .20, .82, 0, .74); c.curve_to(-.20, .82, -.48, .86, -.50, .58); c.curve_to(-.52, .34, -.30, .0, 0, .02); c.close_path()
    for (a, b, r, d) in ((-.60, .02, .19, -.4), (-.24, -.38, .21, -.12), (.24, -.38, .21, .12), (.60, .02, .19, .4)): c.save(); c.translate(a, b); c.rotate(d); c.scale(r, r*1.35); c.new_sub_path(); c.arc(0, 0, 1, 0, 2*pi); c.close_path(); c.restore()
    c.restore()
def risse(c, x, y, s, w, n=3):      # claw marks
    c.save(); c.translate(x, y); c.rotate(w); c.new_path()
    for k in range(n): q = (k-(n-1)/2)*.42*s; l = s*(1-.12*abs(k-(n-1)/2)); c.move_to(q-.05*s, -l); c.curve_to(q+.16*s, -.4*l, q+.16*s, .3*l, q-.02*s, l); c.curve_to(q-.0*s, .3*l, q-.02*s, -.4*l, q-.05*s, -l); c.close_path()
    c.restore()
def f1(c, f): risse(c, .30, -.22, .62, .55); fuell(c, W, .07, f); wirbel(c, -.12, .28, .66, f, .13)
def f2(c, f):
    for k in range(5): c.save(); c.translate(0, .78); c.rotate((k-2)*.36); c.move_to(0, 0); c.curve_to(-.34, -.55, -.24, -1.25, .02, -1.52); c.curve_to(.26, -1.2, .30, -.55, 0, 0); c.close_path(); c.restore()
    fuell(c, f, .05); pfote(c, 0, .42, .40); fuell(c, W, .05, f)
def b1(c, f): flamme(c, 0, .02, .86); fuell(c, f); pfote(c, .0, .28, .46); fuell(c, W, .04, f)
def b2(c, f):
    c.move_to(-.92, .80); c.line_to(-.34, -.10); c.line_to(-.12, .04); c.line_to(.12, -.08); c.line_to(.34, -.10); c.line_to(.92, .80); c.close_path(); fuell(c, (.45, .30, .34)); flamme(c, .0, -.38, .48); fuell(c, f, .05)
    for x, y, r in ((-.62, -.48, .12), (.64, -.40, .13), (.50, -.78, .09)): c.arc(x, y, r, 0, 7); fuell(c, f, .04)
def n1(c, f): flocke(c, .0, -.06, .90, f); pfote(c, .10, .16, .62, .25); fuell(c, W, .07, f)
def n2(c, f): [(kristall(c, x, y, s, w), fuell(c, f, .05)) for x, y, s, w in ((-.62, .30, .50, -.5), (.62, .30, .50, .5), (0, .36, .56, 0))]; risse(c, 0, -.30, .64, .5); fuell(c, W, .07, f)
def k1(c, f): [(klinge(c, x, y, .72, w), fuell(c, W if k == 1 else f, .07, f if k == 1 else W)) for k, (x, y, w) in enumerate(((-.44, .02, -.45), (0, -.10, 0), (.44, .02, .45)))]
def k2(c, f): blitz(c, 0, 0, .92); fuell(c, f); klinge(c, -.10, .10, .80, .8); fuell(c, W, .06, f); klinge(c, .10, .10, .80, -.8); fuell(c, W, .06, f)
def sichel(c, x, y, r, w): c.save(); c.translate(x, y); c.rotate(w); c.new_sub_path(); c.arc(0, 0, r, .643, 2*pi-.643); c.arc_negative(r*.42, 0, r*.71, 2*pi-1.006, 1.006); c.close_path(); c.restore()
def l1(c, f):
    for w in (-2.2, -.1, 2.0): sichel(c, cos(w)*.44, sin(w)*.44, .44, w+pi); fuell(c, W, .06, f)
    stern(c, 0, 0, .26, .36); fuell(c, f, .05)
def l2(c, f):
    c.move_to(-.55, -.95); c.line_to(-.02, .1); c.move_to(-.05, -.98); c.line_to(.22, -.1); c.move_to(.42, -.9); c.line_to(.48, -.3); c.set_source_rgba(*W, .8); c.set_line_width(.10); c.stroke()
    c.arc(.12, .22, .58, 0, 7); fuell(c, f, .07); sichel(c, .14, .22, .40, -.5); fuell(c, W, .0)
def besen(c, x, y, s, w):
    c.save(); c.translate(x, y); c.rotate(w); c.scale(s, s); c.new_path(); c.rectangle(-.07, -1.25, .14, 1.35); c.move_to(-.16, .05); c.line_to(.16, .05); c.curve_to(.22, .4, .42, .7, .46, .98); c.line_to(.20, .86); c.line_to(.02, 1.02); c.line_to(-.18, .86); c.line_to(-.46, .98); c.curve_to(-.42, .7, -.22, .4, -.16, .05); c.close_path(); c.restore()
def em1(c, f): wirbel(c, -.20, .26, .62, f, .13); besen(c, .18, -.02, .74, .62); fuell(c, W, .06, f)
def em2(c, f):
    wirbel(c, 0, 0, .86, f, .13); besen(c, -.05, .02, .62, .7); fuell(c, W, .05, f); besen(c, .05, .02, .62, -.7); fuell(c, W, .05, f)
    for x, y, r in ((-.72, -.60, .20), (.76, -.52, .17), (.0, .82, .16)): stern(c, x, y, r, .34); fuell(c, (1, .95, .7), .04)
S("luna", "blitz", l1, l2); S("emi", "wind", em1, em2)
S("fenja", "wind", f1, f2); S("borok", "glut", b1, b2); S("nival", "frost", n1, n2); S("kiro", "blitz", k1, k2)
S("kaya", "wind", z1, z2); S("riku", "glut", r1, r2); S("yuna", "frost", y1, y2); S("shin", "blitz", sh1, sh2); S("mira", "frost", m1, m2); S("taro", "glut", t1, t2); S("selene", "blitz", se1, se2); S("arion", "wind", a1, a2)
s, c = neu(); stern(c, 0, 0, .92, .36); fuell(c, (.62, .74, 1), .06); stern(c, 0, 0, .45, .4, 4, pi/4); fuell(c, (1, .92, .7), .0); zu(s, "i_licht")
s, c = neu(); c.arc(0, 0, .78, 0, 7); fuell(c, (.98, .72, .26), .06, (1, .95, .8)); c.arc(0, 0, .58, 0, 7); c.set_source_rgb(.86, .56, .16); c.set_line_width(.06); c.stroke(); stern(c, 0, 0, .44, .42); c.set_source_rgb(1, .95, .75); c.fill(); zu(s, "i_taler")
s, c = neu(); c.move_to(-.8, .1); c.line_to(.75, -.25); c.line_to(.75, .45); c.line_to(-.8, .72); c.close_path(); fuell(c, (.96, .78, .48), .06); c.move_to(-.8, .1); c.curve_to(-.5, -.5, .3, -.8, .75, -.25); c.close_path(); fuell(c, (.96, .42, .50), .06); [(c.arc(x, y, .13, 0, 7), fuell(c, (.90, .22, .40), .03)) for x, y in ((-.2, -.22), (.18, -.38), (.42, -.28))]; zu(s, "i_essen")
s, c = neu(); [(c.arc(x, y, .34, 0, 7), fuell(c, (.96, .30, .42), .05)) for x, y in ((-.32, .2), (.34, .26), (.02, .52))]; c.move_to(0, -.1); c.curve_to(.1, -.7, .6, -.8, .8, -.7); c.curve_to(.7, -.3, .4, -.05, 0, -.1); fuell(c, (.45, .76, .40), .05); zu(s, "i_beere")
s, c = neu(); c.arc(0, -.12, .66, pi*.95, pi*.05); c.line_to(.42, .62); c.line_to(-.42, .62); c.close_path(); c.set_source_rgb(1, 1, 1); c.fill(); [(c.arc(x, -.02, .19, 0, 7), c.set_source_rgb(.80, .24, .34), c.fill()) for x in (-.28, .28)]; [(c.rectangle(x-.04, .40, .08, .24), c.fill()) for x in (-.18, 0, .18)]; zu(s, "m_boss")
# program icon
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, 512, 512); c = cairo.Context(s); c.scale(256, 256); c.translate(1, 1); c.arc(.62, -.62, .34, -pi/2, 0); c.arc(.62, .62, .34, 0, pi/2); c.arc(-.62, .62, .34, pi/2, pi); c.arc(-.62, -.62, .34, pi, 1.5*pi); c.close_path(); g = cairo.LinearGradient(0, -1, 0, 1); g.add_color_stop_rgb(0, .22, .42, .88); g.add_color_stop_rgb(.6, .50, .78, .98); g.add_color_stop_rgb(1, .72, .95, .88); c.set_source(g); c.fill(); wirbel(c, -.02, .30, .62, (.86, 1, .95), .10); stern(c, .05, -.18, .62, .34); fuell(c, (1, .84, .42), .045); s.write_to_png(O+"/symbol.png"); print("Symbole", len(os.listdir(O)))
