"""Base body: load the MakeHuman base shape hm08 (CC0), shape it as an adult, convert it to cartoon proportions"""
import json,gzip,os,re,numpy as np
M=os.environ.get('MPFB_DATA','mpfb/data')+'/'      # data folder of the free MPFB add-on (CC0)
def lade():
    V=[];F=[];g=''
    for l in open(M+'3dobjs/base.obj'):
        if l[:2]=='v ': V.append([float(x) for x in l.split()[1:4]])
        elif l[:2]=='g ': g=l[2:].strip()
        elif l[:2]=='f ' and g=='body': F.append([int(x.split('/')[0])-1 for x in l.split()[1:]])
    return np.array(V),F
def ziel(n,nv):
    D=np.zeros((nv,3))
    for l in gzip.open(M+'targets/%s.target.gz'%n,'rt'):
        if l[0]=='#' or not l.strip(): continue
        i,x,y,z=l.split()[:4]; D[int(i)]=[float(x),float(y),float(z)]
    return D
def grund(mann,muskel=.5,gewicht=.5,extra={}):
    """adult base shape, facing -Z, right hand +X, in metres, feet at 0"""
    V,F=lade(); nv=len(V); s='male' if mann else 'female'; D=0
    for r in('caucasian','asian'): D=D+.5*ziel(f'macrodetails/{r}-{s}-young',nv)
    mu={'minmuscle':max(0,1-2*muskel),'averagemuscle':1-abs(2*muskel-1),'maxmuscle':max(0,2*muskel-1)}; ge={'minweight':max(0,1-2*gewicht),'averageweight':1-abs(2*gewicht-1),'maxweight':max(0,2*gewicht-1)}
    for a,x in mu.items():
        for b,y in ge.items():
            if x*y>0: D=D+x*y*ziel(f'macrodetails/universal-{s}-young-{a}-{b}',nv)
    for n,x in extra.items(): D=D+x*ziel(n,nv)
    V=(V+D)*.1; V*=[-1,1,-1]; V[:,1]-=V[:13380,1].min(); return V,F
def gelenke(V):
    g=json.load(open(M+'mesh_metadata/basemesh_vertex_groups.json')); J={}
    for k,v in g.items():
        if k.startswith('joint-'): J[k[6:]]=np.concatenate([V[a:b+1] for a,b in v]).mean(0)
    return J
def gewichte(nv=13380):
    w=json.load(open(M+'rigs/standard/weights.game_engine.json'))['weights']; W={}
    for k,v in w.items():
        a=np.zeros(nv)
        for i,x in v:
            if i<nv: a[int(i)]=x
        W[k]=a
    s=sum(W.values()); return {k:a/np.maximum(s,1e-9) for k,a in W.items()}
def drei(F): F=[f for f in F]; return np.array([t for f in F for t in([f[0],f[1],f[2]],)+(([f[0],f[2],f[3]],) if len(f)>3 else ())])
if __name__=='__main__':
    import sys; from schau import bild,png; from netz import vnormals; Z=__import__('os').environ.get('TMPDIR','/tmp')+'/'
    R=[]
    for m in(0,1):
        V,F=grund(m); T=drei(F); P=V[:13380]; N=vnormals(P,T); J=gelenke(V)
        print(m,'height',P[:,1].max(),{k:np.round(v,3).tolist() for k,v in J.items() if k.startswith('r-') and ('hand-2' in k or 'hand' in k or 'should' in k or 'knee' in k or 'leg' in k or 'ankle' in k or 'elbow' in k) or k in('pelvis','spine-1','spine-2','spine-3','spine-4','neck','head','head-2')}); print((N*(P-[0,.9,0])).sum(1).mean())
        R+=[bild(P,T,N,(.93,.93,.95),az=a,hoch=1.95,mitte=(0,.88,0),w=420,h=800) for a in(0,90)]
    png(Z+'leib0.png',np.concatenate(R,1))
