import base64, io, json, csv, sys
from PIL import Image
R="/Users/home/Desktop/Roblox_Arabdrift/assets/generated/ui/"
P="/Users/home/.claude/skills/synced/46498cbb-fc3b-4687-8888-c7cd4230cbaf_fb2f5dfb-5c5b-486d-9d1f-0c57d5668802/iphone-widget-builder/phosphor/drawings.tsv"
rows={}
for l in open(P):
    c=l.rstrip("\n").split("\t"); rows[c[0]]=c[1:]
names="crownsimple crown star diamond sketchlogo lightning circle squaresfour trophy fire flame tire steeringwheel speedometer gauge".split()
ph={}
for n in names:
    if n in rows: ph[n]=[x for x in rows[n]]
print({k:[len(x) for x in v] for k,v in ph.items()})
def car(p):
    im=Image.open(R+p).convert("RGBA"); im=im.crop(im.getchannel("A").point(lambda a:255 if a>20 else 0).getbbox())
    im.thumbnail((340,220),Image.LANCZOS); b=io.BytesIO(); im.save(b,"WEBP",quality=82); return "data:image/webp;base64,"+base64.b64encode(b.getvalue()).decode()
cars={}
for k,p in dict(shabah="packs/menu_vip.png",batrol="cars2/final/batrol.png",lekzas="cars2/final/lekzas.png",kruzer="cars2/final/kruzer80.png",fleet="cars2/final/krownvikfleet.png",kamri="cars2/final/kamri07.png").items():
    cars[k]=car(p)
t=open("page.html").read().replace("/*PH*/",json.dumps(ph)).replace("/*CARS*/",json.dumps(cars))
open("index.html","w").write(t); print(len(t))
