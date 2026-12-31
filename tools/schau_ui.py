from PIL import Image
import os,sys
Z=sys.argv[1]; H="kaya riku yuna shin mira taro selene arion".split(); o=Image.new('RGB',(8*240,560),(90,110,150))
for i,n in enumerate(H):
    for f,y,s in(('p',0,(240,240)),('v',240,(240,320))): a=Image.open(f'assets/ui/{f}_{n}.png').convert('RGBA').resize(s); o.paste(a,(i*240,y),a)
o.save(Z+'/p.png'); W=[f for f in os.listdir('assets/ui') if f.startswith('w_') and f.endswith('.png')]; o=Image.new('RGB',(1600,400),(90,110,150))
for i,n in enumerate(sorted(W)): a=Image.open('assets/ui/'+n).convert('RGBA').resize((200,200)); o.paste(a,(i%8*200,i//8*200),a)
o.save(Z+'/w.png')
