"""Pictures side by side: mont.py out.png a.png b.png ... [-w width]"""
import sys; from PIL import Image
a=sys.argv[1:]; w=700
if '-w' in a: i=a.index('-w'); w=int(a[i+1]); del a[i:i+2]
c=2
if '-n' in a: i=a.index('-n'); c=int(a[i+1]); del a[i:i+2]
I=[Image.open(p).convert('RGB') for p in a[1:]]; I=[i.resize((w,int(i.height*w/i.width)),Image.LANCZOS) for i in I]; n=c if len(I)>1 else 1; r=(len(I)+n-1)//n; h=max(i.height for i in I); o=Image.new('RGB',(w*n,h*r)); [o.paste(i,(w*(k%n),h*(k//n))) for k,i in enumerate(I)]; o.save(a[0])
