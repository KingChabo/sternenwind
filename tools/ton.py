# all sounds and the music from formulas -> assets/audio/*.ogg     tools/ton.py [musik|klang]
import numpy as np, os, sys, subprocess, wave, io
from concurrent.futures import ThreadPoolExecutor as TP
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100; O = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/audio"); os.makedirs(O, exist_ok=True); R = np.random.default_rng(3)
T = lambda d: np.arange(int(d*SR))/SR
def bp(x, a, b, o=2): return sosfilt(butter(o, [max(a, 20)/(SR/2), min(b, SR*.49)/(SR/2)], "band", output="sos"), x)
def tp(x, f, o=2): return sosfilt(butter(o, min(f, SR*.49)/(SR/2), output="sos"), x)
def hp(x, f, o=2): return sosfilt(butter(o, f/(SR/2), "high", output="sos"), x)
def ra(d): return R.normal(0, 1, int(d*SR))
def hk(d, a=.005, k=5.0): t = T(d); return np.minimum(t/a, 1)*np.exp(-t/d*k)
def gl(f0, f1, d, k=1.0): t = T(d); f = f0*(f1/f0)**((t/d)**k); return np.sin(2*np.pi*np.cumsum(f)/SR)
def mix(*L): n = max(len(x)+int(o*SR) for x, o in L); y = np.zeros(n); [y.__setitem__(slice(int(o*SR), int(o*SR)+len(x)), y[int(o*SR):int(o*SR)+len(x)]+x) for x, o in L]; return y
def hall(x, d=1.6, m=.25, f=5200):
    n = int(d*SR); t = np.arange(n)/SR; y = np.zeros((len(x)+n, 2))
    for k in (0, 1): i = tp(np.random.default_rng(k).normal(0, 1, n)*np.exp(-t*6.2/d), f); i /= np.sqrt((i**2).sum()); w = fftconvolve(x if x.ndim == 1 else x[:, k], i); y[:len(w), k] += w*m; y[:len(x), k] += x if x.ndim == 1 else x[:, k]
    return y
def aus(n, x, laut=.8, q=4):
    x = np.nan_to_num(x); x = x/np.abs(x).max()*laut; x = x if x.ndim == 2 else x[:, None]; b = io.BytesIO(); w = wave.open(b, "wb"); w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype("<i2").tobytes()); w.close()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), f"{O}/{n}.ogg"], input=b.getvalue(), check=True)
def glocke(f, d=2.0, h=((1, 1), (2.01, .5), (3.0, .22), (4.2, .16), (5.4, .08))): t = T(d); return sum(a*np.sin(2*np.pi*f*k*t)*np.exp(-t*(2.2+k*1.2)/d*1.6) for k, a in h)*np.minimum(t/.003, 1)
def klaenge():
    K = {}
    def wusch(d, a, b, k=1.0): t = T(d); u = t/d; e = np.sin(np.pi*u**.7)**2; n = ra(d); y = np.zeros(len(t)); f = a+(b-a)*np.sin(np.pi*u); B = 6; g = [bp(n, a+(b-a)*i/B*.8, (a+(b-a)*(i+1)/B)*1.3) for i in range(B)]; s = np.clip((f-a)/(b-a)*B-.5, 0, B-1.001); i = s.astype(int); G = np.array(g); y = G[i, np.arange(len(t))]*(1-(s-i))+G[np.minimum(i+1, B-1), np.arange(len(t))]*(s-i); return y*e*k
    K["wusch"] = wusch(.24, 700, 5200); K["wuschschwer"] = wusch(.42, 180, 2400)+.35*tp(wusch(.42, 90, 600), 500); K["wuschspeer"] = wusch(.18, 1400, 8000); K["wurf"] = wusch(.30, 500, 3000); K["rolle"] = wusch(.34, 300, 2600)
    K["treffer"] = mix((tp(ra(.16), 2600)*hk(.16, .001, 7), 0), (gl(240, 70, .16)*hk(.16, .001, 6)*1.4, 0), (bp(ra(.10), 3000, 9000)*hk(.10, .001, 8)*.8, 0), (glocke(2400, .22)*.16, .004)); K["stein"] = mix((tp(ra(.2), 1500)*hk(.2, .001, 8), 0), (gl(420, 180, .12)*hk(.12, .001, 7), 0), (glocke(1150, .3)*.3, 0), (bp(ra(.25), 1800, 5000)*hk(.25, .01, 7)*.3, .03))
    K["wumm"] = mix((gl(120, 34, .7)*hk(.7, .002, 5)*2.0, 0), (tp(ra(.6), 700)*hk(.6, .002, 6)*1.6, 0), (bp(ra(.9), 300, 2600)*hk(.9, .02, 6)*.5, .02)); K["explosion"] = mix((gl(150, 28, 1.3)*hk(1.3, .002, 4)*2, 0), (tp(ra(1.5), 1600)*hk(1.5, .003, 5)*1.7, 0), (bp(ra(1.8), 700, 6000)*hk(1.8, .05, 5)*.5, .04))
    K["bruch"] = mix(*[(glocke(f, .5)*.4, o) for f, o in ((1900, 0), (2600, .03), (3300, .05), (1400, .08), (4100, .10))], (hp(ra(.35), 3000)*hk(.35, .001, 6), 0)); K["perfekt"] = hall(mix((glocke(1568, 1.0), 0), (glocke(2349, 1.0)*.8, .05), (wusch(.5, 400, 6000)*.5, 0)), 1.2, .3)
    K["schritt"] = mix((tp(ra(.09), 1400)*hk(.09, .002, 7), 0), (bp(ra(.10), 2500, 6000)*hk(.10, .01, 6)*.35, .01)); K["sprung"] = wusch(.18, 300, 1800); K["landung"] = mix((gl(130, 60, .14)*hk(.14, .002, 6), 0), (tp(ra(.16), 1800)*hk(.16, .002, 6), 0)); K["gleiter"] = mix((wusch(.45, 200, 1800), 0), (tp(ra(.10), 900)*hk(.10, .001, 6)*2, .05))
    K["platsch"] = mix((bp(ra(.8), 400, 4500)*hk(.8, .01, 5), 0), *[(gl(400+300*R.random(), 900+500*R.random(), .06)*hk(.06, .005, 4)*.4, .1+.45*R.random()) for _ in range(9)]); K["bogen"] = mix((gl(520, 160, .16)*hk(.16, .001, 6)*.9, 0), (bp(ra(.12), 900, 5000)*hk(.12, .001, 6), 0), (wusch(.22, 1200, 7000)*.6, .03)); K["wechsel"] = hall(mix((glocke(988, .5)*.6, 0), (glocke(1480, .6)*.6, .05), (wusch(.3, 600, 5000)*.5, 0)), .9, .25)
    t = T(.5); K["knurr"] = tp(np.sign(np.sin(2*np.pi*np.cumsum(62+14*np.sin(t*9))/SR))*(.6+.4*np.sin(2*np.pi*27*t))+ra(.5)*.4, 700)*np.sin(np.pi*t/.5)**.6; t = T(.24); K["quiek"] = tp(np.sin(2*np.pi*np.cumsum(620+260*np.sin(t*26))/SR)+.4*np.sin(4*np.pi*np.cumsum(620+260*np.sin(t*26))/SR), 3000)*np.sin(np.pi*t/.24)
    t = T(1.8); f = 78+34*np.sin(np.pi*t/1.8)+4*np.sin(t*38); s = np.cumsum(f)/SR; K["bruell"] = hall(tp(((s % 1)*2-1)+.6*((s*1.51 % 1)*2-1)+ra(1.8)*.7, 1500)*np.minimum(t/.12, 1)*np.minimum((1.8-t)/.6, 1), 1.8, .35); K["besiegt"] = hall(mix((gl(700, 180, .4)*hk(.4, .005, 4)*.5, 0), (hp(ra(.5), 2500)*hk(.5, .05, 5)*.5, .05), *[(glocke(f, .6)*.3, .1+i*.05) for i, f in enumerate((1175, 1568, 1976))]), 1, .25)
    K["aua"] = mix((gl(210, 90, .2)*hk(.2, .002, 5), 0), (tp(ra(.18), 1200)*hk(.18, .002, 6), 0)); K["tot"] = hall(mix((gl(330, 82, 1.2)*hk(1.2, .01, 3), 0), (gl(220, 55, 1.4)*hk(1.4, .02, 3), .1)), 1.6, .4)
    n = {"C": 523.25, "D": 587.33, "E": 659.25, "F": 698.46, "G": 783.99, "A": 880, "H": 987.77}
    K["heilung"] = hall(mix(*[(glocke(f, 1.0)*.5, i*.07) for i, f in enumerate((n["C"], n["E"], n["G"], n["C"]*2))]), 1.4, .35); K["aufstieg"] = hall(mix(*[(glocke(f, 1.6)*.6, o) for f, o in ((n["C"], 0), (n["E"], .11), (n["G"], .22), (n["C"]*2, .33), (n["E"]*2, .33), (n["G"]*2, .5))]), 2, .4); K["auftrag"] = hall(mix(*[(glocke(f, 1.5)*.6, o) for f, o in ((n["G"], 0), (n["C"]*2, .14), (n["D"]*2, .28), (n["G"]*2, .44))]), 2, .4); K["schrittweiter"] = hall(mix((glocke(n["E"], .8), 0), (glocke(n["A"], .9), .10)), 1.2, .3); K["geschafft"] = hall(mix(*[(glocke(f, 1.4)*.55, o) for f, o in ((n["D"], 0), (n["F"]*1.0595, .10), (n["A"], .20), (n["D"]*2, .32), (n["A"], .32))]), 1.9, .4)
    K["truhe"] = hall(mix((tp(ra(.22), 900)*hk(.22, .01, 5), 0), (gl(140, 230, .3)*hk(.3, .02, 3)*.4, .05), *[(glocke(f, 1.3)*.5, .28+i*.06) for i, f in enumerate((n["C"], n["E"], n["G"], n["H"], n["E"]*2))]), 1.8, .38); K["funke"] = hall(mix(*[(glocke(f, .9)*.5, i*.05) for i, f in enumerate((n["A"], n["C"]*2, n["E"]*2, n["A"]*2))]), 1.4, .35); K["splitter"] = hall(mix(*[(glocke(f, 2.4)*.5, i*.10) for i, f in enumerate((n["C"], n["G"], n["D"]*2, n["E"]*2, n["H"]*2, n["G"]*2))], (gl(130, 260, 1.6)*hk(1.6, .3, 2)*.4, 0)), 2.6, .5); K["saeule"] = hall(mix((gl(98, 392, 1.4, .6)*hk(1.4, .3, 2)*.6, 0), (glocke(n["D"], 2)*.6, .4), (glocke(n["A"], 2)*.6, .55), (wusch(1.4, 200, 3500)*.6, 0)), 2.4, .45); K["irrlicht"] = hall(mix((glocke(n["E"]*2, .7)*.6, 0), (glocke(n["H"]*2, .7)*.5, .08)), 1.4, .4); K["zuendet"] = mix((wusch(.4, 300, 3500), 0), (glocke(n["G"], .7)*.35, .05)); K["pflueck"] = mix((bp(ra(.08), 900, 4000)*hk(.08, .002, 5), 0), (glocke(1200, .25)*.3, .03)); K["falsch"] = mix((gl(300, 220, .14)*hk(.14, .005, 4), 0), (gl(230, 170, .18)*hk(.18, .005, 4), .10)); K["schmied"] = hall(mix(*[((glocke(1760, .8, ((1, 1), (2.76, .7), (5.4, .5), (8.9, .3)))+hp(ra(.8), 4000)*hk(.8, .001, 30)*.6), o) for o in (0, .22)]), 1, .25)
    for i, f in enumerate((n["C"], n["D"], n["E"], n["G"], n["A"])): K[f"klang{i}"] = hall(glocke(f, 2.2, ((1, 1), (2.0, .3), (2.76, .35), (5.4, .12)))+.3*np.sin(2*np.pi*f/2*T(2.2))*hk(2.2, .01, 3), 2, .35)
    K["klick"] = mix((glocke(1320, .16)*.6, 0), (bp(ra(.03), 2000, 7000)*hk(.03, .001, 4)*.3, 0)); K["tick"] = glocke(1760, .08); K["menue"] = hall(mix((glocke(880, .4)*.6, 0), (glocke(1318, .5)*.6, .05)), .8, .2); K["zurueck"] = hall(mix((glocke(1318, .3)*.6, 0), (glocke(880, .4)*.6, .05)), .8, .2)
    t = T(.9); K["kraft_wind"] = mix((wusch(.9, 250, 4500)*1.2, 0), (np.sin(2*np.pi*(520+60*np.sin(t*9))*t)*np.sin(np.pi*t/.9)**2*.12, 0)); K["kraft_glut"] = mix((tp(ra(.9), 1300)*np.sin(np.pi*(t/.9)**.5)**1.5*1.4, 0), (gl(160, 60, .5)*hk(.5, .005, 4), .05), (bp(ra(.9), 2000, 7000)*hk(.9, .05, 4)*.3*(R.random(len(t)) > .6), .03)); K["kraft_frost"] = hall(mix(*[(glocke(f, .8)*.35, o) for f, o in ((2093, 0), (2637, .05), (3136, .09), (3951, .14), (1568, .02))], (hp(ra(.5), 3500)*hk(.5, .01, 5)*.8, 0)), 1.4, .35)
    def zapp(d): t = T(d); return (np.sign(np.sin(2*np.pi*np.cumsum(90+900*np.abs(tp(ra(d), 60)))/SR))*.5+hp(ra(d), 1500))*hk(d, .001, 5)
    K["kraft_blitz"] = mix((zapp(.6), 0), (gl(1800, 200, .25)*hk(.25, .001, 5)*.5, 0)); K["blitz"] = mix((zapp(.5), 0), (gl(110, 36, .7)*hk(.7, .002, 5)*1.3, .03), (tp(ra(.9), 900)*hk(.9, .01, 5), .03)); t = T(1.3); K["sternenkraft"] = hall(mix((gl(110, 880, 1.0, 1.6)*(T(1.0)**2)*.6, 0), (wusch(1.1, 200, 6500), 0), *[(glocke(f, 1.4)*.5, .15+i*.09) for i, f in enumerate((n["D"], n["A"], n["D"]*2, n["F"]*1.0595*2, n["A"]*2))]), 1.8, .4)
    t = T(4.0); w = bp(ra(4.4), 180, 1500); w = w[:len(t)]*np.linspace(0, 1, len(t))+w[len(t)-1:0:-1][:len(t)]*0 if False else w; k = int(.4*SR); y = w[:len(t)].copy(); y[:k] = y[:k]*np.linspace(0, 1, k)+w[len(t):len(t)+k]*np.linspace(1, 0, k); K["wind_lang"] = y*(1+.35*np.sin(2*np.pi*t/4)+.2*np.sin(6*np.pi*t/4))
    # Star Call
    t = T(2.6); K["ruf_flug"] = hall(mix((wusch(2.4, 150, 5000), 0), (gl(220, 1760, 2.2, 1.4)*(T(2.2)/2.2)**2*.35, 0), *[(glocke(n[k]*o, 1.2)*.25, .2+i*.17) for i, (k, o) in enumerate((("C", 1), ("E", 1), ("G", 1), ("H", 1), ("D", 2), ("E", 2), ("G", 2), ("H", 2), ("C", 4)))]), 2, .4); K["ruf_einschlag"] = hall(mix((K["explosion"]*.6, 0), (glocke(n["C"], 2), .02), (glocke(n["G"], 2), .02)), 2.2, .45)
    for s, L in ((3, "CEG"), (4, "DFAC"), (5, "CEGHD")): K[f"ruf_{s}"] = hall(mix(*[(glocke(n[k]*(1 if i < 3 else 2), 1.2+.5*(s-3))*.5, i*.075) for i, k in enumerate(L)], *([(glocke(n[k]*2, 2.6)*.4, .5) for k in "CEG"] if s == 5 else []), (hp(ra(.6), 5000)*hk(.6, .1, 4)*.2*(s-2), .1)), 1.6+.6*(s-3), .4)
    K["ruf_auf"] = hall(mix((K["truhe"][:, 0]*.8, 0), (wusch(.8, 300, 7000)*.7, .1)), 1.6, .4)
    with TP(8) as p: list(p.map(lambda kv: aus(kv[0], kv[1], .8 if kv[0] not in ("klick", "tick", "schritt") else .5, 3), K.items()))
    print(len(K), "sounds")
# ------------------------------------------------ Music
def hz(m): return 440*2**((m-69)/12)
def zupf(m, d=1.6, hell=.5):   # harp / string (Karplus-Strong)
    f = hz(m); N = int(SR/f); n = int(d*SR); b = np.random.default_rng(int(m*7)).uniform(-1, 1, N); b = tp(b, 1200+6000*hell); y = np.zeros(n+N); y[:N] = b; k = .996-.0006*(m-40)/10
    for i in range(N, n+N, N): s = y[i-N:i]; z = (s+np.roll(s, 1))*.5*k; e = min(N, n+N-i); y[i:i+e] = z[:e]
    return y[:n]*np.minimum((n-np.arange(n))/(SR*.08), 1)
def klavier(m, d=2.2, v=.7): t = T(d); f = hz(m); y = sum(np.sin(2*np.pi*f*k*(1+.0003*k*k)*t)*np.exp(-t*(1.3+k*.75+(m-50)*.02))*a for k, a in enumerate((1, .5*v+.2, .32*v, .2*v, .12*v, .07*v), 1)); return y*np.minimum(t/.004, 1)*np.minimum((d-t)/.12, 1)*v
def geige(m, d, v=.6, an=.18): t = T(d+.25); f = hz(m)*(1+.0045*np.sin(2*np.pi*5.3*t)*np.minimum(t/.5, 1)); y = sum((((np.cumsum(f*dt)/SR+q) % 1)*2-1) for dt, q in ((1, 0), (1.004, .3), (.996, .7))); y = tp(y, 900+hz(m)*2.4*v+900*v); return y*np.minimum(t/an, 1)*np.clip((d+.25-t)/.25, 0, 1)*v*.3
def floete(m, d, v=.6): t = T(d+.10); f = hz(m)*(1+.005*np.sin(2*np.pi*5.0*t)*np.clip((t-.2)/.4, 0, 1)); p = 2*np.pi*np.cumsum(f)/SR; y = np.sin(p)+.28*np.sin(2*p)+.10*np.sin(3*p)+bp(np.random.default_rng(int(m)).normal(0, 1, len(t)), hz(m)*.9, hz(m)*2.2)*.10; return y*np.minimum(t/.05, 1)*np.clip((d+.10-t)/.10, 0, 1)*v*.7
def horn(m, d, v=.6): t = T(d+.2); p = 2*np.pi*hz(m)*t; e = np.minimum(t/.07, 1)*np.clip((d+.2-t)/.2, 0, 1); y = sum(np.sin(p*k)*a for k, a in enumerate((1, .8, .6, .42, .28, .18, .10), 1)); return tp(y, 700+1500*v)*e*v*.45
def bass(m, d, v=.7): t = T(d+.05); p = 2*np.pi*hz(m)*t; return (np.sin(p)+.4*np.sin(2*p)+.15*np.sin(3*p))*np.minimum(t/.01, 1)*np.exp(-t*1.1)*np.clip((d+.05-t)/.06, 0, 1)*v
TR = {"kick": lambda: gl(130, 42, .32)*hk(.32, .001, 5)*1.5, "taiko": lambda: mix((gl(105, 50, .8)*hk(.8, .001, 5)*1.6, 0), (tp(ra(.2), 900)*hk(.2, .001, 6)*.6, 0)), "snare": lambda: mix((bp(ra(.2), 900, 7000)*hk(.2, .001, 6)*.7, 0), (gl(220, 160, .1)*hk(.1, .001, 5)*.6, 0)), "hat": lambda: hp(ra(.05), 7500)*hk(.05, .001, 5)*.32, "schell": lambda: hp(ra(.12), 6000)*hk(.12, .01, 5)*.25, "becken": lambda: hp(ra(2.2), 3800)*hk(2.2, .002, 5)*.5}
SK = dict(dur=(0, 2, 4, 5, 7, 9, 11), moll=(0, 2, 3, 5, 7, 8, 10), dor=(0, 2, 3, 5, 7, 9, 10), lyd=(0, 2, 4, 6, 7, 9, 11), har=(0, 2, 3, 5, 7, 8, 11), phr=(0, 1, 4, 5, 7, 8, 10))
# song: base tone, scale, tempo, chord steps per bar, melody (step, length in beats), instruments
L = {
 "titel": (62, "dur", 76, 3, [0, 4, 5, 2, 3, 0, 3, 4, 0, 4, 5, 2, 3, 4, 0, 0], "4:2 5:1 7:2 4:1 5:1.5 4:.5 2:1 4:3 5:2 4:1 2:2 0:1 1:2 2:1 1:3 4:2 5:1 7:2 8:1 9:1.5 8:.5 7:1 5:3 7:2 5:1 4:1 2:1 1:1 0:3 0:3", "klavier geige floete harfe"),
 "region0": (67, "dur", 88, 4, [0, 5, 3, 4, 0, 2, 3, 4, 5, 2, 3, 0, 3, 4, 0, 4], "4:1.5 5:.5 4:1 2:1 0:3 r:1 3:1.5 4:.5 5:1 7:1 4:4 7:1.5 8:.5 9:1 7:1 6:2 4:2 5:1 4:1 3:1 5:1 4:4 9:2 7:1 5:1 6:2 4:2 5:1.5 4:.5 3:1 1:1 2:3 r:1 3:1 4:1 5:1 7:1 6:2 8:2 7:4 r:4", "harfe klavier floete geige schell"),
 "region1": (64, "moll", 72, 4, [0, 5, 6, 4, 3, 0, 5, 6, 0, 2, 5, 4, 3, 6, 0, 0], "4:2 7:1 6:1 4:3 r:1 3:1 4:1 6:1 4:1 2:4 3:2 4:1 3:1 2:2 0:2 5:1.5 4:.5 2:1 4:1 3:4 7:2 9:1 8:1 6:3 4:1 5:2 4:1 2:1 4:4 3:1 4:1 5:1 7:1 6:2 4:2 7:4 r:4", "harfe floete geige klavier"),
 "region2": (62, "dor", 100, 4, [0, 3, 0, 6, 0, 3, 6, 0, 2, 3, 0, 6, 5, 6, 0, 0], "0:1 2:1 4:1.5 5:.5 6:2 4:2 7:1 6:1 5:.5 4:.5 2:1 3:4 0:1 2:1 4:1 6:1 7:2 5:2 6:1 5:1 3:1 1:1 0:4 9:1.5 8:.5 7:1 6:1 5:2 7:2 4:1 5:1 6:1 4:1 3:4 5:1 4:1 2:1 4:1 6:2 8:2 7:4 r:4", "zupf bass floete geige schell trommel"),
 "region3": (69, "moll", 66, 4, [0, 5, 2, 6, 3, 5, 0, 4, 0, 5, 2, 6, 3, 4, 0, 0], "7:3 6:1 4:4 6:2 4:1 2:1 1:4 3:2 4:2 5:2 7:2 4:4 3:2 1:2 7:2 9:2 8:3 7:1 6:2 4:2 6:4 5:2 3:2 4:2 6:2 7:4 r:4", "klavier glocke geige"),
 "region4": (60, "phr", 92, 4, [0, 1, 0, 6, 0, 1, 3, 0, 5, 1, 0, 6, 5, 6, 0, 0], "0:2 1:1 2:1 1:3 r:1 0:1 1:1 2:1 4:1 3:4 5:2 4:1 2:1 1:2 2:1 1:1 3:1.5 2:.5 1:2 0:4 7:2 5:1 4:1 5:3 r:1 4:2 2:1 1:1 3:4 5:1 4:1 2:1 1:1 1:2 -1:2 0:4 r:4", "bass horn trommel geige tief"),
 "region5": (66, "lyd", 80, 4, [0, 1, 0, 4, 5, 1, 3, 4, 0, 1, 5, 4, 3, 1, 0, 0], "4:3 7:1 8:2 5:2 7:1 6:1 4:2 8:4 9:2 7:2 8:1 7:1 5:2 5:2 7:2 8:4 11:2 9:1 7:1 8:2 5:2 9:2 7:2 8:4 5:1 7:1 9:1 11:1 8:2 10:2 11:4 r:4", "harfe geige floete klavier horn"),
 "region6": (61, "lyd", 60, 4, [0, 4, 5, 1, 0, 2, 5, 4, 3, 1, 0, 4, 5, 1, 0, 0], "7:3 9:1 8:4 6:2 4:2 5:3 r:1 7:1.5 8:.5 9:2 11:3 9:1 8:2 6:2 7:4 9:2 10:1 9:1 8:3 6:1 7:2 4:2 5:1 6:1 8:2 9:3 8:1 5:4 4:2 6:2 7:4", "glocke geige klavier harfe"),
 "region7": (57, "phr", 84, 4, [0, 0, 1, 0, 3, 1, 0, 6, 0, 3, 1, 0, 6, 1, 0, 0], "4:1.5 5:.5 4:1 2:1 1:2 0:2 2:1 4:1 5:1 4:1 7:3 r:1 8:1.5 7:.5 5:1 4:1 5:2 4:2 2:1 1:1 2:1 4:1 0:4 7:1 8:1 9:2 8:1 7:1 5:2 4:1.5 5:.5 7:1 5:1 4:3 r:1 2:1 4:1 1:1 2:1 0:2 1:2 0:4 r:4", "zupf bass trommel schell floete"),
 "boss": (62, "har", 148, 4, [0, 0, 5, 4, 0, 0, 3, 4, 5, 6, 0, 0, 3, 5, 4, 4], "0:.5 0:.5 2:1 4:1 5:1 4:2 2:1 4:1 5:1.5 7:.5 5:1 4:1 6:2 4:2 7:1 7:.5 6:.5 7:1 9:1 7:2 4:2 5:1 4:1 3:1 5:1 4:3 r:1 9:1.5 8:.5 7:1 5:1 8:1.5 7:.5 6:1 8:1 9:2 7:2 11:4 10:1 9:1 7:1 5:1 7:1 5:1 4:1 2:1 4:2 6:2 4:4", "kampf bass horn geige trommel"),
 "nyxar": None, "ruf": (64, "lyd", 104, 4, [0, 1, 5, 4, 0, 1, 3, 4], "4:1 5:1 7:2 8:1 7:1 5:2 7:1 9:1 11:2 8:3 r:1 11:1 9:1 7:2 8:1 9:1 5:2 5:1 7:1 9:1 10:1 8:3 r:1", "harfe glocke klavier schell"),
 "sieg": (67, "dur", 120, 4, [0, 3, 4, 0], "4:.5 4:.5 4:.5 r:.5 7:1.5 r:.5 5:1 6:1 7:1 8:1 9:2 8:2 7:4", "horn geige trommel klavier")}
def musik(n):
    if L[n] is None: return
    g, sk, bpm, tz, ak, mel, bes = L[n]; bes = bes.split(); s = 60/bpm; D = len(ak)*tz*s; Y = np.zeros((int((D+4)*SR), 2)); S = SK[sk]
    st = lambda k, o=0: g+S[k % 7]+12*(k//7)+12*o
    def setz(x, t, v=1.0, p=0.0):
        i = max(int(t*SR), 0); e = min(len(x), len(Y)-i)
        if e > 0: Y[i:i+e, 0] += x[:e]*v*np.cos((p+1)*np.pi/4)*1.3; Y[i:i+e, 1] += x[:e]*v*np.sin((p+1)*np.pi/4)*1.3
    rg = np.random.default_rng(5); kampf = "kampf" in bes; led = "geige" if n in ("region3", "region4", "boss") else ("klavier" if n in ("titel", "ruf") else "floete")
    for k, a in enumerate(ak):
        t = k*tz*s; to = [a, a+2, a+4]; spaet = k >= len(ak)//2
        if "geige" in bes: [setz(geige(st(x, -1 if st(x, -1) > 47 else 0), tz*s, .55, .35 if not kampf else .05), t, .34 if not kampf else .26, p) for x, p in zip(to, (-.6, 0, .6))]
        if "bass" in bes or "tief" in bes or kampf:
            for q in (range(tz*2) if kampf else (0, 1.5, 2.5) if "trommel" in bes else (0, 2)): setz(bass(st(a, -3 if st(a, -3) > 28 else -2), s*(.45 if kampf else 1.3)), t+q*s*(.5 if kampf else 1), .42)
        else: setz(bass(st(a, -2), tz*s*.95, .6), t, .30)
        if "harfe" in bes or "zupf" in bes:
            M = [0, 2, 4, 7, 9, 7, 4, 2] if tz == 4 else [0, 4, 7, 9, 7, 4]; [setz(zupf(st(a+m, -1), 1.4, .45), t+i*s*.5+rg.normal(0, .004), .26 if "harfe" in bes else .34, -.4+.8*(i % 2)) for i, m in enumerate(M)]
        if "klavier" in bes: [setz(klavier(st(x, -1), tz*s*1.1, .45), t+i*.012, .22, .2) for i, x in enumerate(to)]; setz(klavier(st(a+4), s*1.5, .35), t+s*(tz-1.5), .16, .3) if spaet else None
        if "glocke" in bes: [setz(glocke(hz(st(a+m, 1)), 2.0)*.5, t+q*s, .11, p) for q, m, p in ((0, 4, -.5), (1.5, 7, .5), (3, 9, 0))]
        if "horn" in bes and (spaet or kampf or n == "sieg"): [setz(horn(st(x, -1), tz*s*.9, .5), t, .20, p) for x, p in zip(to[:2], (-.3, .3))]
        if "schell" in bes: [setz(TR["schell"](), t+i*s*.5, .28 if i % 2 else .5, .4) for i in range(tz*2)]
        if "trommel" in bes:
            if kampf: [setz(TR[w](), t+q*s, v) for q, w, v in ((0, "taiko", .75), (1, "snare", .5), (1.5, "kick", .6), (2, "taiko", .6), (2.5, "kick", .5), (3, "snare", .55), (3.5, "taiko", .4))]; [setz(TR["hat"](), t+i*s*.5, .4, .3) for i in range(8)]; [setz(zupf(st(a+(0, 4, 7, 4)[i % 4], -1), .3, .9), t+i*s*.25, .20, -.5) for i in range(16)]; setz(TR["becken"](), t, .4) if k % 4 == 0 else None
            else: [setz(TR["taiko"](), t+q*s, v) for q, v in ((0, .42), (2.5, .22), (3, .26))]
    t = 0.0
    for w in mel.split():
        a, d = w.split(":"); d = float(d)
        if a != "r": m = st(int(a)); f = {"floete": floete, "geige": lambda m, d, v: geige(m, d, 1.0, .06), "klavier": lambda m, d, v: klavier(m, max(d, 1.2), .85)}[led]; setz(f(m, d*s*.96, .6), t+rg.normal(0, .005), .52 if led != "klavier" else .5, -.1); (setz(horn(m-12, d*s*.9, .7), t, .26, .2) if kampf or n == "sieg" else None); (setz(geige(m, d*s, .7, .12), t, .30, .3) if t > D/2 and led == "floete" else None)
        t += d*s
    Y = hall(Y, 2.4, .24, 4200); n0 = int(D*SR)
    if n != "sieg": z = Y[n0:].copy(); Y = Y[:n0]; m = min(len(z), n0); Y[:m] += z[:m]      # seamless loop
    Y = np.tanh(Y/np.abs(Y).max()*1.5); aus("m_"+n, Y, .72, 4); print(n, round(D, 1), "s", flush=True)
if __name__ == "__main__":
    if "musik" not in sys.argv: klaenge()
    if "klang" not in sys.argv:
        from multiprocessing import Pool
        with Pool(6) as p: p.map(musik, [k for k in L if L[k] and (not [a for a in sys.argv if a.startswith("nur=")] or k in [a for a in sys.argv if a.startswith("nur=")][0][4:].split(","))])
