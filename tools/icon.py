"""Makes the launcher icons out of the last painting of the story: the sect on its peak, at dusk, with the moon behind it.

    pip install opencv-python-headless pillow && python3 tools/icon.py [large.png]

Android shows the middle 288 of 432 points and may cut a circle out of that.
"""
import cv2,numpy as np,math,os,sys
from PIL import Image,ImageDraw
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art',''); K=2; W=432*K
rng=np.random.default_rng(5)
def scene(cx,cy,view):
    """The sect on its peak: (cx,cy) of the painting in the middle, `view` of its points across the part that shows."""
    im=np.array(Image.open(R+'pictures/story/chapter-5.png').convert('RGB'))
    P=260; im=cv2.copyMakeBorder(im,P,P,P,P,cv2.BORDER_REFLECT_101)
    k=288*K/view; M=np.float32([[k,0,W/2-(cx+P)*k],[0,k,W/2-(cy+P)*k]])
    im=cv2.warpAffine(im,M,(W,W),flags=cv2.INTER_LANCZOS4)
    b=cv2.GaussianBlur(im,(0,0),2.2); im=cv2.addWeighted(im,1.7,b,-.7,0)
    f=im.astype(np.float32)/255
    g=f.mean(2,keepdims=True); f=g+(f-g)*1.32; f=np.clip(f,0,1); f=f*f*(3-2*f)*.55+f*.45
    return np.clip(f*np.float32([1.06,1.0,.93]),0,1)
def screen(a,b): return 1-(1-a)*(1-np.clip(b,0,1))
yy,xx=np.mgrid[0:W,0:W].astype(np.float32)/K
def glow(x,y,r,col,p=2.): return (np.exp(-(((xx-x)**2+(yy-y)**2)/r**2)**(p/2)))[...,None]*np.float32(col)
def img(f): return Image.fromarray((np.clip(f,0,1)*255).astype(np.uint8))
def petals(im,pts):
    for x,y,s,a in pts:
        q=Image.new('RGBA',(120,120)); d=ImageDraw.Draw(q)
        d.polygon([(60+44*math.cos(t)*(1 if math.cos(t)<0 else .8),60+20*math.sin(t)) for t in np.linspace(0,2*math.pi,40)],fill=(255,190,205,255),outline=(176,78,104,255))
        d.ellipse((26,50,70,64),fill=(255,232,238,220))
        q=q.rotate(a,resample=Image.BICUBIC).resize((int(s*K),)*2,Image.LANCZOS); im.alpha_composite(q,(int(x*K-s*K/2),int(y*K-s*K/2)))
def save(back,front):
    b=back.convert('RGBA'); f=b.copy(); f.alpha_composite(front); f=f.crop((72*K,72*K,360*K,360*K)).convert('RGB')
    b.convert('RGB').resize((432,432),Image.LANCZOS).save(R+'icon_back.png'); front.resize((432,432),Image.LANCZOS).save(R+'icon_front.png')
    f.resize((192,192),Image.LANCZOS).save(R+'icon.png')
    if len(sys.argv)>1: f.save(sys.argv[1])

def paint():
    f=scene(383,158,262)
    im=(f*255).astype(np.uint8)
    # what is in front of the light: the hall and the rock
    m=np.full((W,W),2,np.uint8); k=288*K/262
    T=lambda x,y:(int((x-383)*k+W/2),int((y-158)*k+W/2))
    m[:T(0,54)[1]]=0
    cv2.fillPoly(m,[np.array([T(383,62),T(356,78),T(334,100),T(330,135),T(314,150),T(300,220),T(250,320),T(520,320),T(478,230),T(470,150),T(456,130),T(452,95),T(440,92),T(415,100)])],3)
    cv2.fillPoly(m,[np.array([T(383,74),T(362,88),T(345,118),T(330,190),T(440,190),T(455,150),T(420,120),T(405,88)])],1)
    b=np.zeros((1,65));g=np.zeros((1,65)); cv2.grabCut(cv2.cvtColor(im,cv2.COLOR_RGB2BGR),m,None,b,g,5,cv2.GC_INIT_WITH_MASK)
    a=(((m==1)|(m==3)).astype(np.float32)); n,l,st,_=cv2.connectedComponentsWithStats(a.astype(np.uint8)); a=(l==1+np.argmax(st[1:,4])).astype(np.float32); a=cv2.GaussianBlur(a,(0,0),1.6)[...,None]
    X,Y,r=216,176,88
    d=np.hypot(xx-X,yy-Y); disc=np.clip((r-d)*1.2,0,1)[...,None]; fade=np.clip((262-yy)/70,0,1)[...,None]
    lum=f.mean(2,keepdims=True); dusk=(lum**1.35)*np.float32([.50,.62,.86])+np.float32([.02,.05,.11])  # the same clouds, after sunset
    low=np.clip((yy-205)/110,0,1)[...,None]; dusk=dusk*(1-low*.6)+f*np.float32([.95,.8,.72])*low*.6
    near=np.exp(-(np.hypot(xx-X,yy-Y)/125)**2)[...,None]; sky=screen(dusk*(1-near*.45)+f*near*.45,glow(X,Y,128,[.72,.44,.15]))
    face=np.float32([1,.955,.79])-np.clip(d/r,0,1)[...,None]**3*np.float32([.02,.13,.32]); tex=cv2.GaussianBlur(f,(0,0),7)-cv2.GaussianBlur(f,(0,0),40)
    sky=sky*(1-disc*fade*.93)+np.clip(face+tex*.28,0,1)*disc*fade*.93
    f=np.clip(f*np.float32([1.12,1.05,1.03]),0,1)*a+sky*(1-a)
    f=f*(1-.55*np.clip((np.hypot(xx-216,yy-206)-112)/130,0,1)[...,None]*np.float32([.8,.9,.75]))
    front=Image.new('RGBA',(W,W))
    petals(front,[(112,140,17,30),(318,142,15,-40),(100,206,13,70),(150,318,16,-15),(256,336,14,50)])
    save(img(f),front)

paint()
