# painted map from the world data, 1 pixel = 2 m: karte.py [selun | solmar]
import numpy as np, zlib, json, os, sys
ART = sys.argv[1] if len(sys.argv) > 1 else "haupt"
from scipy.ndimage import gaussian_filter as G, zoom
D = os.path.join(os.path.dirname(__file__), "../assets/world/" + ("" if ART == "haupt" else ART + "/")); W = json.load(open(D+"welt.json")); N = W["n"]; M = N//2; HA = N/2.; PZ = 4*((N//128)**2+1)
def lies(n, t, s): return np.frombuffer(zlib.decompress(open(D+n+".bin", "rb").read()), t).reshape(s)
H = lies("hoehe", np.float32, (N, N)); h = H.reshape(M, 2, M, 2).mean((1, 3)); R = lies("region", np.uint8, (N//4, N//4, 4)).repeat(2, 0).repeat(2, 1).astype(np.float32)/255; B = lies("boden", np.uint8, (M, M, 2)).astype(np.float32)/255
R = np.stack([G(R[..., k], 3) for k in range(4)], -1); li = np.clip(1-R.sum(-1), 0, 1)
F = np.array(dict(haupt=[[.62, .82, .47], [.96, .73, .76], [.95, .80, .48], [.90, .95, .99], [.62, .47, .48]], selun=[[.44, .58, .78], [.66, .54, .84], [.5]*3, [.70, .78, .95], [.5]*3], solmar=[[.66, .76, .44], [.5]*3, [.97, .74, .46], [.5]*3, [.86, .50, .40]])[ART], np.float32); c = li[..., None]*F[0]
for k in range(4): c = c + R[..., k:k+1]*F[k+1]
g = G(h, 1.6); gy, gx = np.gradient(g, 2.0); n = 1/np.sqrt(gx**2+gy**2+1); l = (-gx*-.55 + -gy*-.65 + .55)*n; steil = 1-n
c = c*np.where(l > .60, 1.05, np.where(l > .42, 1.0, np.where(l > .22, .90, .80)))[..., None]; fels = np.clip((steil-.16)/.10, 0, 1)[..., None]; c = c*(1-fels*.55) + fels*.55*np.array([.66, .62, .70])*np.where(l > .4, 1.12, .84)[..., None]
hl = (g/22) % 1; kont = np.exp(-((hl-.5)/np.maximum(np.hypot(gx, gy)*2/22, .002)*.9)**2)*(np.hypot(gx, gy) > .05); c = c*(1-.10*kont[..., None])
w = (g < .15); yy, xx = np.mgrid[0:M, 0:M]; X = xx*2-HA; Z = yy*2-HA
for s in W["seen"]: w |= (np.hypot(X-s[0], Z-s[1]) < s[2]*1.6) & (g < s[3]-.05)
wd = G(w.astype(np.float32), 5); we = np.array([.50, .77, .92])*(1-.0)+0; tief = np.clip(G(w.astype(np.float32), 26)*1.3-.45, 0, 1)[..., None]; wa = np.array(dict(haupt=[.62, .86, .94], selun=[.50, .52, .86], solmar=[.98, .76, .62])[ART])*(1-tief)+np.array(dict(haupt=[.40, .66, .88], selun=[.24, .24, .56], solmar=[.72, .44, .56])[ART])*tief
rand = np.exp(-((wd-.62)/.05)**2)*w; wa = wa*(1-rand[..., None]*.6)+rand[..., None]*.6; c = np.where(w[..., None], wa, c); ufer = np.exp(-((wd-.42)/.10)**2)*(~w); c = c*(1-ufer[..., None]*.35)+np.array([.98, .92, .74])*ufer[..., None]*.35
wg = np.clip(G(B[..., 0], .9)*1.4, 0, 1)*(~w); wgr = np.clip(G(B[..., 0], 2.0)*1.8, 0, 1)*(~w); c = c*(1-wgr[..., None]*.22); c = c*(1-wg[..., None]*.9)+np.array([.97, .90, .74])*wg[..., None]*.9
# trees as dabs
b = open(D+"pflanzen.bin", "rb").read(); at = 0
for k, nn in W["pflanzen"].items():
    d = np.frombuffer(b[at+PZ:at+PZ+nn*20], np.float32).reshape(nn, 5); at += PZ+nn*20
    f = dict(linde=(.36, .62, .34), birke=(.50, .68, .34), kirsche=(.93, .52, .64), ginkgo=(.86, .55, .22), tanne=(.38, .60, .58), dorn=(.38, .28, .34)).get(k) if ART != 'selun' else dict(linde=(.30, .44, .70), birke=(.40, .54, .80), kirsche=(.76, .58, .95), tanne=(.42, .56, .86), kristall=(.62, .95, 1.)).get(k)
    if not f: continue
    px = ((d[:, 0]+HA)/2).astype(int); pz = ((d[:, 2]+HA)/2).astype(int)
    for dy in range(-4, 5):
        for dx in range(-3, 4):
            r = np.hypot(dx, dy)
            if r > 3.6: continue
            y = np.clip(pz+dy, 0, M-1); x = np.clip(px+dx, 0, M-1); q = .86 if dx-dy*.0 > 0 and dy > 0 else (1.18 if dx < 0 and dy < 0 else 1.0); c[y, x] = np.minimum(np.array(f)*q, 1)
c = np.clip(c, 0, 1)
import struct
raw = np.concatenate([np.zeros((M, 1), np.uint8), (c*255+.5).astype(np.uint8).reshape(M, -1)], 1).tobytes(); K = lambda t, d: struct.pack(">I", len(d))+t+d+struct.pack(">I", zlib.crc32(t+d))
open(os.path.join(os.path.dirname(__file__), "../assets/ui/karte%s.png" % ("" if ART == "haupt" else "_"+ART)), "wb").write(b"\x89PNG\r\n\x1a\n"+K(b"IHDR", struct.pack(">IIBBBBB", M, M, 8, 2, 0, 0, 0))+K(b"IDAT", zlib.compress(raw, 6))+K(b"IEND", b"")); print("Karte fertig")
