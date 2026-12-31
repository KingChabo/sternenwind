"""Picture boards for the base body from the studio photos (system Python with PIL)"""
from PIL import Image,ImageDraw,ImageFont
F=lambda g:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',g) if __import__('os').path.exists('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf') else ImageFont.load_default(g)
def tafel(teile,ziel,breite):
    L=[]
    for t,p,k in teile:
        i=Image.open(p).convert('RGB'); i=i.crop(k) if k else i; i=i.resize((breite,round(i.height*breite/i.width)),Image.LANCZOS); L.append((t,i))
    o=Image.new('RGB',(breite,sum(i.height+64 for _,i in L)),(203,219,232)); y=0; d=ImageDraw.Draw(o)
    for t,i in L: d.text((26,y+16),t,font=F(28),fill=(52,64,92)); o.paste(i,(0,y+64)); y+=i.height+64
    o.save(ziel)
tafel([('Woman: front, angled, side, back','shots/leib_w.png',(0,60,2240,1240)),('Man: front, angled, side, back','shots/leib_m.png',(0,60,2240,1240))],'shots/koerper_ganz.png',1700)
tafel([('Woman: face, hand, feet','shots/leib_w_nah.png',None),('Man: face, hand, feet','shots/leib_m_nah.png',None)],'shots/koerper_nah.png',1500)
tafel([('Old and new at the same scale','shots/leib_vergleich.png',None),('Walk, run, climb, crouch, arms up','shots/leib_probe.png',None)],'shots/koerper_bewegung.png',1700)
