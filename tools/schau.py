"""Quick preview without the game: mesh -> PNG with simple cartoon lighting (numba)"""
import numpy as np, zlib, struct
from numba import njit
@njit(cache=True,fastmath=True)
def raster(S,T,N,C,w,h,z,img,L,licht2):
    for t in range(len(T)):
        a,b,c=T[t]; x0,y0,x1,y1,x2,y2=S[a,0],S[a,1],S[b,0],S[b,1],S[c,0],S[c,1]; d=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0)
        if abs(d)<1e-9: continue
        for y in range(max(0,int(min(y0,y1,y2))),min(h-1,int(max(y0,y1,y2))+1)+1):
            for x in range(max(0,int(min(x0,x1,x2))),min(w-1,int(max(x0,x1,x2))+1)+1):
                u=((x-x0)*(y2-y0)-(x2-x0)*(y-y0))/d; v=((x1-x0)*(y-y0)-(x-x0)*(y1-y0))/d
                if u<-1e-4 or v<-1e-4 or u+v>1.0001: continue
                q=S[a,2]*(1-u-v)+S[b,2]*u+S[c,2]*v
                if q<z[y,x]:
                    z[y,x]=q; n0=N[a,0]*(1-u-v)+N[b,0]*u+N[c,0]*v; n1=N[a,1]*(1-u-v)+N[b,1]*u+N[c,1]*v; n2=N[a,2]*(1-u-v)+N[b,2]*u+N[c,2]*v; l=(n0*n0+n1*n1+n2*n2)**.5+1e-9
                    s=(n0*L[0]+n1*L[1]+n2*L[2])/l; k=min(1.,max(0.,(s-.02)/.16)); k=k*k*(3-2*k); r=licht2*(.5+.5*s)+(1-licht2)*k
                    for i in range(3): cc=C[a,i]*(1-u-v)+C[b,i]*u+C[c,i]*v; img[y,x,i]=cc*((.74 if i==0 else (.66 if i==1 else .76))*(1-r)+r)
def bild(P,T,N,C,az=0.,el=0.,mitte=(0,.85,0),hoch=1.9,w=500,h=900,ss=2,licht=(-.45,.55,-.75),weich=.25,grund=(.80,.86,.90)):
    """az degrees: 0 from the front (the figure faces -Z), 90 from its right side"""
    a,e=np.radians(az),np.radians(el); f=np.array([np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)]); r=np.cross([0,1.,0],f); r/=np.linalg.norm(r); u=np.cross(f,r); W,H=w*ss,h*ss; k=H/hoch; q=np.asarray(P,float)-mitte
    S=np.stack([W/2-(q@r)*k*-1,H/2-(q@u)*k,-(q@f)],1); z=np.full((H,W),1e9); im=np.empty((H,W,3)); im[:]=grund; l=np.array(licht,float); l=l[0]*-r*-1+l[1]*u-l[2]*f; l/=np.linalg.norm(l)
    raster(S,np.asarray(T,np.int64),np.asarray(N,float),np.broadcast_to(np.asarray(C,float),(len(P),3)).copy(),W,H,z,im,l,weich)
    m=z<1e8; d=np.zeros_like(m); d[1:]|=m[1:]!=m[:-1]; d[:,1:]|=m[:,1:]!=m[:,:-1]; zz=np.where(m,z,0); d[1:-1,1:-1]|=m[1:-1,1:-1]&((np.abs(zz[2:,1:-1]-zz[1:-1,1:-1])>.03)|(np.abs(zz[1:-1,2:]-zz[1:-1,1:-1])>.03)); im[d]*=.45
    return im.reshape(h,ss,w,ss,3).mean((1,3))
def png(f,im):
    a=(np.clip(im,0,1)*255+.5).astype(np.uint8); h,w,_=a.shape; raw=np.concatenate([np.zeros((h,1),np.uint8),a.reshape(h,-1)],1).tobytes(); ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)); open(f,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+ch(b'IDAT',zlib.compress(raw,4))+ch(b'IEND',b''))
