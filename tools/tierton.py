# animal voices and paw sounds -> assets/audio/*.ogg : tools/py.sh tierton.py
from ton import *
def stimme(d, f, form, rau=.3, atem=.15):      # f(u) base tone, form = resonances [(Hz, width, strength)]
    t = T(d); u = t/d; h = f(u)*(1+.012*np.sin(2*np.pi*6.5*t)); p = np.cumsum(h)/SR; s = ((p % 1)*2-1)*(1+rau*np.sin(2*np.pi*31*t+3*np.sin(2*np.pi*7*t)))+ra(d)*atem; return sum(bp(s, a-b/2, a+b/2)*g for a, b, g in form)
K = {}; h = lambda u, a, b: np.minimum(u/a, 1)*np.minimum((1-u)/b, 1)
t = T(.32); u = t/.32; K["biss"] = mix((stimme(.30, lambda u: 210-70*u, ((700, 500, 1), (1700, 900, .5)), .7, .5)*h(T(.30)/.30, .1, .5)*.6, 0), (tp(ra(.05), 3500)*hk(.05, .001, 6)*2.2, .13), (gl(900, 240, .06)*hk(.06, .001, 5)*1.4, .13), (glocke(3100, .08)*.3, .13))
def riss(d, o): return bp(ra(d), 2200+o, 8000)*hk(d, .004, 6)
K["kratz"] = mix((riss(.14, 0), 0), (riss(.13, 500), .022), (riss(.12, 1000), .044), (tp(ra(.18), 1500)*hk(.18, .01, 5)*.7, 0))
K["fauch"] = mix((bp(ra(.7), 1500, 7000)*h(T(.7)/.7, .12, .6), 0), (stimme(.7, lambda u: 120-20*u, ((600, 500, 1), (1500, 700, .6)), .9, .8)*h(T(.7)/.7, .12, .6)*.8, 0))
u = T(1.7)/1.7; K["heul"] = hall(stimme(1.7, lambda u: 330+250*np.sin(np.pi*np.minimum(u*1.5, 1)*.5)-150*np.maximum(u-.65, 0)/.35, ((520, 260, 1), (1050, 420, .5), (2600, 900, .10)), .04, .05)*h(u, .14, .30), 2.2, .4)
u = T(1.5)/1.5; K["baer"] = hall(mix((stimme(1.5, lambda u: 74+30*np.sin(np.pi*u)-14*u, ((330, 300, 1), (720, 420, .8), (1500, 800, .3)), .9, .5)*h(u, .10, .45), 0), (gl(70, 38, .9)*hk(.9, .03, 3)*.8, .05)), 1.8, .35)
u = T(1.0)/1.0; K["katze"] = hall(stimme(1.0, lambda u: 150+80*np.sin(np.pi*u)-30*u, ((560, 420, 1), (1250, 600, .8), (2900, 1200, .3)), .85, .5)*h(u, .08, .5), 1.4, .3)
K["keck"] = mix(*[(stimme(.10, lambda u, q=q: q*(1+.35*np.sin(np.pi*u)), ((1300, 700, 1), (2700, 1000, .5)), .2, .1)*h(T(.10)/.10, .15, .4), i*.12) for i, q in enumerate((620, 700, 840))])
K["tapp"] = mix((tp(ra(.07), 900)*hk(.07, .004, 6), 0), (bp(ra(.05), 1800, 4200)*hk(.05, .004, 7)*.18, .008))
for n, x in K.items(): aus(n, x, .8 if n != "tapp" else .5, 3)
print(len(K), "animal sounds")
