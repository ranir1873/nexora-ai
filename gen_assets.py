#!/usr/bin/env python3
"""Original vector-style asset library for NEXORA AI (Flutter).
Palette only: Navy #101F2A, Emerald #0B6B4A, Bright Emerald #19A77A,
White #FFFFFF, Dark Surface #172B36, Light BG #F5F8F7.
No stock images, no third-party logos, no watermarks."""
import math, os, random
from PIL import Image, ImageDraw, ImageFont

BASE = os.path.expanduser("~/workspace/nexora-ai-flutter/assets")
NAVY = (16,31,42); EMERALD = (11,107,74); BRIGHT = (25,167,122)
WHITE = (255,255,255); DARK = (23,43,54); LIGHT = (245,248,247)
LIGHT_EM = (210,240,228); MID_EM = (120,200,170)
random.seed(42)

def font(size, bold=True):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        try: return ImageFont.truetype(p, size)
        except Exception: pass
    return ImageFont.load_default()

def lerp(a,b,t): return tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
def vgrad(w,h,top,bottom):
    img=Image.new("RGB",(w,h),top); d=ImageDraw.Draw(img)
    for y in range(h): d.line([(0,y),(w,y)], fill=lerp(top,bottom,y/max(1,h-1)))
    return img
def hgrad(w,h,left,right):
    img=Image.new("RGB",(w,h),left); d=ImageDraw.Draw(img)
    for x in range(w): d.line([(x,0),(x,h)], fill=lerp(left,right,x/max(1,w-1)))
    return img
def rrect(d,box,r,fill=None,outline=None,width=1):
    d.rounded_rectangle(box,radius=r,fill=fill,outline=outline,width=width)
def circle(d,cx,cy,r,fill=None,outline=None,width=1):
    d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=fill,outline=outline,width=width)
def save(img, rel):
    path=os.path.join(BASE,rel); os.makedirs(os.path.dirname(path),exist_ok=True)
    img.save(path,optimize=True)
    # WebP copy where supported
    try:
        wp=path.rsplit(".",1)[0]+".webp"
        img.save(wp,format="WEBP",quality=85,method=6)
    except Exception as e:
        print("webp skip",rel,e)
    print(rel, img.size, os.path.getsize(path))
    return path

def draw_N(d,cx,cy,size,color):
    f=font(size,bold=True)
    # centre text "N"
    try:
        bb=d.textbbox((0,0),"N",font=f); w=bb[2]-bb[0]; h=bb[3]-bb[1]
        d.text((cx-w/2-bb[0],cy-h/2-bb[1]),"N",font=f,fill=color)
    except Exception:
        d.text((cx-size//3,cy-size//2),"N",font=f,fill=color)

def logo_mark(size, splash=False):
    """N monogram: emerald gradient rounded square on navy rounded square."""
    img=vgrad(size,size,NAVY,DARK).convert("RGBA")
    d=ImageDraw.Draw(img)
    # outer rounded square inset
    rrect(d,[size*0.04,size*0.04,size*0.96,size*0.96],size*0.18,fill=None,outline=BRIGHT,width=max(4,size//128))
    # inner emerald gradient block
    inner=int(size*0.20); iw=size-2*inner
    grad=hgrad(iw,iw,EMERALD,BRIGHT).convert("RGBA")
    mask=Image.new("L",(iw,iw),0); md=ImageDraw.Draw(mask); md.rounded_rectangle([0,0,iw,iw],radius=iw*0.22,fill=255)
    img.paste(grad,(inner,inner),mask)
    d=ImageDraw.Draw(img)
    draw_N(d,size//2,size//2,int(size*0.42),WHITE)
    # neural dots
    for (x,y,r) in [(0.24,0.24,0.02),(0.76,0.24,0.02),(0.24,0.76,0.015),(0.76,0.76,0.015)]:
        circle(d,size*x,size*y,size*r,fill=BRIGHT)
    # small sparkle
    d.text((size*0.70,size*0.68),"✦",font=font(int(size*0.06)),fill=WHITE)
    return img

def neural(d, nodes, edges, line=BRIGHT, node_fill=BRIGHT, node_outline=WHITE):
    for a,b in edges:
        d.line([nodes[a],nodes[b]],fill=line,width=3)
    for (x,y) in nodes:
        circle(d,x,y,10,fill=node_fill,outline=node_outline,width=2)
        circle(d,x,y,4,fill=WHITE)

def light_canvas(w,h):
    img=Image.new("RGB",(w,h),LIGHT); return img

# --- LOGOS ---
save(logo_mark(1024),"logo/app_logo.png")
save(logo_mark(512),"logo/splash_logo.png")

# --- SPLASH ART 1080x1920 ---
W,H=1080,1920
img=vgrad(W,H,NAVY,(8,20,28)).convert("RGBA"); d=ImageDraw.Draw(img,"RGBA")
# emerald glow circles (translucent)
for cx,cy,r,alpha in [(540,620,420,28),(180,300,220,20),(900,1500,300,20),(540,1700,500,18)]:
    ov=Image.new("RGBA",(W,H),(0,0,0,0)); od=ImageDraw.Draw(ov)
    od.ellipse([cx-r,cy-r,cx+r,cy+r],fill=BRIGHT+(alpha,))
    img=Image.alpha_composite(img,ov); d=ImageDraw.Draw(img,"RGBA")
# neural network across upper + lower
nodes=[(140,260),(360,180),(620,260),(900,190),(260,460),(540,380),(820,470),(140,760),(940,780),(420,900),(680,920)]
edges=[(0,1),(1,2),(2,3),(0,4),(1,5),(2,6),(4,5),(5,6),(4,7),(6,8),(5,9),(5,10),(9,10)]
for a,b in edges: d.line([nodes[a],nodes[b]],fill=BRIGHT,width=4)
for x,y in nodes:
    circle(d,x,y,13,fill=BRIGHT,outline=WHITE,width=3); circle(d,x,y,5,fill=WHITE)
# centre logo (rounded corners transparent so no square seam on splash)
mark=logo_mark(520).convert("RGBA")
_m=Image.new("L",(520,520),0); _md=ImageDraw.Draw(_m); _md.rounded_rectangle([0,0,520,520],radius=94,fill=255)
mark.putalpha(_m); img.paste(mark,(280,620),mark); d=ImageDraw.Draw(img)
# title
f=font(92); txt="NEXORA AI"
bb=d.textbbox((0,0),txt,font=f); d.text(((W-(bb[2]-bb[0]))/2,1200),txt,font=f,fill=WHITE)
f2=font(42); txt2="Your AI companion"
bb=d.textbbox((0,0),txt2,font=f2); d.text(((W-(bb[2]-bb[0]))/2,1330),txt2,font=f2,fill=MID_EM)
# divider + dots
d.line([(340,1440),(740,1440)],fill=BRIGHT,width=4)
for i,x in enumerate([440,540,640]): circle(d,x,1520,12,fill=BRIGHT if i==1 else EMERALD)
# bottom emerald wave (polygons)
pts=[(0,1750),(180,1680),(360,1740),(540,1670),(720,1740),(900,1680),(1080,1740),(1080,1920),(0,1920)]
d.polygon(pts,fill=EMERALD)
pts2=[(0,1820),(270,1760),(540,1830),(810,1760),(1080,1830),(1080,1920),(0,1920)]
d.polygon(pts2,fill=BRIGHT)
save(img.convert("RGB"),"images/splash_art.png")

# --- AI BRAIN 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
circle(d,400,400,330,fill=(255,255,255),outline=LIGHT_EM,width=4)
circle(d,400,400,285,fill=(232,246,240))
# brain outline: overlapping arcs / rounded blob
d.ellipse([190,180,610,620],outline=NAVY,width=10)
d.arc([190,180,610,620],0,360,fill=NAVY,width=10)
# inner squiggles (brain folds)
for (x0,y0,x1,y1) in [(260,280,420,340),(430,300,560,370),(280,420,430,480),(450,430,560,490),(320,520,480,580)]:
    d.arc([x0,y0,x1,y1],200,340,fill=EMERALD,width=8)
# neural nodes inside
nodes=[(300,300),(400,250),(500,300),(280,400),(400,380),(520,400),(320,500),(430,520),(520,510)]
edges=[(0,1),(1,2),(0,3),(1,4),(2,5),(3,4),(4,5),(3,6),(4,7),(5,8),(6,7),(7,8)]
neural(d,nodes,edges)
circle(d,400,380,52,fill=NAVY,outline=BRIGHT,width=5); draw_N(d,400,378,64,WHITE)
# sparkles
for x,y in [(180,180),(640,200),(660,620),(150,600)]: d.text((x,y),"✦",font=font(36),fill=BRIGHT)
save(img,"images/ai_brain.png")

# --- EMPTY CHAT 800x600 ---
W,H=800,600; img=light_canvas(W,H); d=ImageDraw.Draw(img)
rrect(d,[180,90,620,210],28,fill=WHITE,outline=LIGHT_EM,width=3)
d.text((210,125),"Hi, I'm Nexora 👋",font=font(34),fill=NAVY)  # emoji may render as box on some systems; keep text simple below if needed
# Actually redraw clean without emoji risk: cover and rewrite
rrect(d,[180,90,620,210],28,fill=WHITE,outline=LIGHT_EM,width=3)
d.text((210,125),"Hi, I'm Nexora",font=font(34),fill=NAVY)
d.text((210,168),"Ask me anything to begin.",font=font(24),fill=(90,110,120))
rrect(d,[170,240,640,330],28,fill=EMERALD)
d.text((200,272),"Write a poem about the sea",font=font(25),fill=WHITE)
rrect(d,[180,360,520,450],28,fill=WHITE,outline=LIGHT_EM,width=3)
for i,x in enumerate([220,260,300]): circle(d,x,405,10,fill=BRIGHT)
d.text((340,382),"Nexora is typing...",font=font(24),fill=(90,110,120))
# avatar
circle(d,400,520,28,fill=NAVY,outline=BRIGHT,width=4); draw_N(d,400,518,36,WHITE)
save(img,"images/empty_chat.png")

# --- IMAGE GENERATOR 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
rrect(d,[110,140,690,620],36,fill=WHITE,outline=LIGHT_EM,width=4)
rrect(d,[140,170,660,480],24,fill=(16,31,42))
# sun + mountains inside frame
circle(d,520,260,52,fill=BRIGHT)
d.polygon([(140,480),(300,300),(430,480)],fill=EMERALD)
d.polygon([(340,480),(500,280),(660,480)],fill=BRIGHT)
d.polygon([(140,480),(660,480),(660,480)],fill=NAVY)
# sparkles / wand
for x,y,s in [(620,110,44),(150,120,36),(680,560,36),(120,580,30)]: d.text((x,y),"✦",font=font(s),fill=BRIGHT)
d.text((170,520),"Create any image from words",font=font(32),fill=NAVY)
d.text((170,565),"Describe it — Nexora draws it.",font=font(24),fill=(90,110,120))
save(img,"images/image_generator.png")

# --- VOICE ASSISTANT 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
circle(d,400,320,190,fill=(232,246,240)); circle(d,400,320,150,fill=WHITE,outline=LIGHT_EM,width=3)
# mic
rrect(d,[360,200,440,360],40,fill=EMERALD)
d.arc([330,300,470,430],0,180,fill=NAVY,width=10)
d.line([(400,430),(400,490)],fill=NAVY,width=10); d.line([(340,490),(460,490)],fill=NAVY,width=10)
# waveform
bars=[40,70,110,150,120,80,50,90,130,70,45]
for i,hb in enumerate(bars):
    x=130+i*52; col=BRIGHT if i%2==0 else EMERALD
    rrect(d,[x,580-hb//2,x+28,580+hb//2],14,fill=col)
d.text((250,650),"Speak — I'm listening",font=font(32),fill=NAVY)
save(img,"images/voice_assistant.png")

# --- CODING 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
rrect(d,[90,130,710,620],32,fill=NAVY)
# window dots
for i,c in enumerate([(255,95,86),(255,189,46),(25,167,122)]): circle(d,140+i*44,175,11,fill=c)
d.text((150,230),"</>",font=font(96,bold=True),fill=BRIGHT)
for i,(x,wdt) in enumerate([(150,320),(150,240),(150,380),(150,200)]):
    y=380+i*52; rrect(d,[x,y,x+wdt,y+16],8,fill=BRIGHT if i%2==0 else (70,110,130))
d.text((170,650),"Code, debug & explain",font=font(32),fill=NAVY)
save(img,"images/coding.png")

# --- BUILD HUB 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
# stacked blocks
rrect(d,[180,180,430,330],24,fill=EMERALD); rrect(d,[380,300,620,450],24,fill=NAVY)
rrect(d,[230,430,480,580],24,fill=BRIGHT)
d.text((210,225),"APP",font=font(56,bold=True),fill=WHITE); d.text((410,345),"BUILD",font=font(48,bold=True),fill=WHITE)
d.text((260,475),"HUB",font=font(56,bold=True),fill=WHITE)
# connectors / nodes
for x,y in [(580,180),(180,620),(640,580)]: circle(d,x,y,16,fill=BRIGHT,outline=WHITE,width=3)
d.line([(580,180),(620,300)],fill=BRIGHT,width=4); d.line([(180,620),(230,580)],fill=BRIGHT,width=4)
d.text((210,650),"Build apps, step by step",font=font(30),fill=NAVY)
save(img,"images/build_hub.png")

# --- WEBSITE BUILDER 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
rrect(d,[100,140,700,600],28,fill=WHITE,outline=LIGHT_EM,width=4)
rrect(d,[100,140,700,200],28,fill=NAVY)
for i in range(3): circle(d,140+i*36,170,8,fill=BRIGHT)
rrect(d,[140,230,660,290],14,fill=LIGHT_EM)
rrect(d,[140,320,380,470],18,fill=EMERALD); rrect(d,[410,320,660,390],18,fill=(232,246,240)); rrect(d,[410,410,660,470],18,fill=(232,246,240))
rrect(d,[140,500,660,560],14,fill=LIGHT_EM)
d.text((180,355),"Your",font=font(36,bold=True),fill=WHITE); d.text((180,400),"website",font=font(36,bold=True),fill=WHITE)
d.text((190,630),"Design a website in minutes",font=font(30),fill=NAVY)
save(img,"images/website_builder.png")

# --- GAME BUILDER 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
# controller body
rrect(d,[130,250,670,540],90,fill=NAVY)
circle(d,270,380,52,fill=DARK,outline=BRIGHT,width=5)
# d-pad
rrect(d,[230,360,310,400],8,fill=WHITE); rrect(d,[250,340,290,420],8,fill=WHITE)
for (x,y,c) in [(520,350,BRIGHT),(570,390,EMERALD),(520,430,WHITE),(470,390,(255,189,46))]: circle(d,x,y,22,fill=c)
circle(d,400,470,18,fill=BRIGHT)
d.text((230,590),"Make your own game",font=font(34),fill=NAVY)
d.text((250,640),"Characters, levels & play.",font=font(24),fill=(90,110,120))
save(img,"images/game_builder.png")

# --- EMPTY PROJECTS 800x600 ---
W,H=800,600; img=light_canvas(W,H); d=ImageDraw.Draw(img)
# folder
d.polygon([(220,220),(320,220),(350,260),(580,260),(580,460),(220,460)],fill=(232,246,240),outline=EMERALD)
# folder tab + front
rrect(d,[220,260,580,460],20,fill=WHITE,outline=EMERALD,width=5)
circle(d,400,360,52,fill=BRIGHT); d.text((378,330),"+",font=font(64,bold=True),fill=WHITE)
d.text((250,500),"No projects yet",font=font(36,bold=True),fill=NAVY)
d.text((210,545),"Start a new project to see it here.",font=font(24),fill=(90,110,120))
save(img,"images/empty_projects.png")

# --- DOCUMENT ASSISTANT 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
rrect(d,[180,120,560,620],24,fill=WHITE,outline=LIGHT_EM,width=4)
rrect(d,[180,120,560,180],24,fill=NAVY)
for i,y in enumerate([220,280,340,400,460]):
    rrect(d,[220,y,520,y+16],8,fill=LIGHT_EM if i%2 else MID_EM)
# check badge
circle(d,560,560,52,fill=BRIGHT,outline=WHITE,width=5)
d.line([(536,560),(552,578),(588,540)],fill=WHITE,width=10)
# chat bubble
rrect(d,[520,300,700,420],24,fill=EMERALD)
for i,x in enumerate([560,590,620]): circle(d,x,360,9,fill=WHITE)
d.text((190,660),"Summarise any document",font=font(30),fill=NAVY)
save(img,"images/document_assistant.png")

# --- SEARCH 800x800 ---
W=H=800; img=light_canvas(W,H); d=ImageDraw.Draw(img)
circle(d,360,340,180,fill=WHITE,outline=EMERALD,width=12)
circle(d,360,340,140,fill=(232,246,240))
d.line([(480,460),(620,600)],fill=NAVY,width=28)
# sparkle + nodes inside lens
for x,y in [(300,280),(380,260),(330,380),(420,360)]: circle(d,x,y,12,fill=BRIGHT,outline=WHITE,width=2)
d.line([(300,280),(380,260)],fill=BRIGHT,width=3); d.line([(330,380),(420,360)],fill=BRIGHT,width=3)
d.text((220,640),"Search the web, fast",font=font(32),fill=NAVY)
save(img,"images/search.png")

# --- ICONS 96x96 emerald on transparent ---
def icon_canvas():
    return Image.new("RGBA",(96,96),(0,0,0,0))
def icon_save(img,name):
    save(img,f"icons/{name}")

# home
im=icon_canvas(); d=ImageDraw.Draw(im)
d.polygon([(48,14),(88,48),(80,48),(80,82),(58,82),(58,60),(38,60),(38,82),(16,82),(16,48),(8,48)],fill=BRIGHT)
icon_save(im,"icon_home.png")
# chat
im=icon_canvas(); d=ImageDraw.Draw(im)
d.rounded_rectangle([10,16,86,66],radius=16,fill=BRIGHT)
d.polygon([(28,66),(28,84),(48,66)],fill=BRIGHT)
for x in [28,48,68]: circle(d,x,41,6,fill=WHITE)
icon_save(im,"icon_chat.png")
# create (pencil + sparkle)
im=icon_canvas(); d=ImageDraw.Draw(im)
d.polygon([(22,74),(22,58),(58,22),(74,38),(38,74)],fill=BRIGHT)
d.polygon([(58,22),(66,14),(74,22),(82,14),(74,38)],fill=EMERALD)  # tip accent simplified
d.text((62,52),"✦",font=font(28),fill=EMERALD)
icon_save(im,"icon_create.png")
# build (blocks)
im=icon_canvas(); d=ImageDraw.Draw(im)
d.rounded_rectangle([14,16,52,52],radius=8,fill=BRIGHT)
d.rounded_rectangle([44,44,82,80],radius=8,fill=EMERALD)
d.rounded_rectangle([14,58,40,82],radius=8,fill=NAVY)
icon_save(im,"icon_build.png")
# projects (folder)
im=icon_canvas(); d=ImageDraw.Draw(im)
d.polygon([(12,30),(36,30),(44,40),(84,40),(84,78),(12,78)],fill=BRIGHT)
d.rounded_rectangle([12,40,84,78],radius=8,fill=EMERALD)
icon_save(im,"icon_projects.png")
# settings (gear: circle + spokes)
im=icon_canvas(); d=ImageDraw.Draw(im)
for a in range(0,360,45):
    x1=48+int(26*math.cos(math.radians(a))); y1=48+int(26*math.sin(math.radians(a)))
    x2=48+int(38*math.cos(math.radians(a))); y2=48+int(38*math.sin(math.radians(a)))
    d.line([(x1,y1),(x2,y2)],fill=BRIGHT,width=10)
circle(d,48,48,24,fill=BRIGHT); circle(d,48,48,10,fill=WHITE)
icon_save(im,"icon_settings.png")

print("done")
