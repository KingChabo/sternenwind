"""Overview from studio pictures: front and back view only. tafel.py target.png columns name ..."""
import sys; from PIL import Image
z,sp,N=sys.argv[1],int(sys.argv[2]),sys.argv[3:]; w,h=496,496; o=Image.new('RGB',(w*sp,h*-(-len(N)//sp)))
for i,n in enumerate(N): o.paste(Image.open(f'shots/{n}.png').crop((0,0,1240,1240)).resize((w,h)),((i%sp)*w,(i//sp)*h))
o.save(z)
