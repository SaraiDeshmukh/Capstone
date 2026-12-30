"""The hand that waves hello, in three drawings that differ a little, and the
lines beside it."""
import math

from crayon import *
from crayon import _inside, _lay, _shake, _smooth

U=S/100
YY=YY+3.2*U      # a little room below the cuff
def seg(p0,p1,p2,r0,r1,k=40):
    d=np.full((S,S),1e9)
    for i in range(k+1):
        t=i/k; x=(1-t)**2*p0[0]+2*t*(1-t)*p1[0]+t*t*p2[0]; y=(1-t)**2*p0[1]+2*t*(1-t)*p1[1]+t*t*p2[1]
        d=np.minimum(d,np.hypot(XX/U-x,YY/U-y)-(r0+(r1-r0)*t))
    return d
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def poly(pts,w):
    d=np.full((S,S),1e9); pts=np.array(pts,float)
    for a,b in zip(pts[:-1],pts[1:]):
        v=b-a; t=np.clip(((XX/U-a[0])*v[0]+(YY/U-a[1])*v[1])/(v@v),0,1); d=np.minimum(d,np.hypot(XX/U-a[0]-t*v[0],YY/U-a[1]-t*v[1])-w/2)
    return d
def curve(p0,p1,p2,w,k=14): return poly([((1-t)**2*p0[0]+2*t*(1-t)*p1[0]+t*t*p2[0],(1-t)**2*p0[1]+2*t*(1-t)*p1[1]+t*t*p2[1]) for t in np.linspace(0,1,k)],w)
on=lambda d:np.clip(.5-d*U/1.5,0,1)
def under(c,m,colour):
    """Solid paper under a drawing, so a coloured card never shows through it."""
    m=gaussian_filter(m,1.2); _lay(c,m,np.ones((S,S,3))*hexrgb(colour))
def fingers(n):
    if n==5: return [seg((37,52),(32.5,38),(27.5,23),7.4,7.0),seg((47,49),(45.5,31),(44,13),7.7,7.3),seg((58,49.5),(60,33),(62.5,16),7.4,7.0),seg((67,56),(73,45),(79.5,33),6.8,6.3)], seg((41,71),(27,67),(15,50),9,7.2)
    return [seg((38,53),(33,38),(29,23),9.3,9.0),seg((52,50),(52,32),(52,15),9.6,9.3),seg((66,54),(71,39),(75,25),9.2,8.9)], seg((40,72),(24,68),(12.5,51),9.6,8.4)
def hand(seed,n=5,skin='#eeb488',pale='#f9d9bd',line_c='#b8744a',face=False,out=300,cuffc=('#fcc62b','#e2463b')):
    c=np.zeros((S,S,4)); boil=lambda k:np.random.default_rng([99,k,seed])
    f,th=fingers(n)
    d=(np.hypot((XX/U-52.5)/19.5,(YY/U-63)/17.5)-1)*17.5
    for x in f: d=smin(d,x,3.0)
    d=smin(d,th,5.5); d=smin(d,seg((52,70),(52,75),(52,82),12.5,11.5),5)
    skinm=_shake(on(d),np.random.default_rng([99,1,seed]),1.0*K,.5*K); sd=_inside(skinm)/U
    under(c,(sd>-.6).astype(float),pale)
    fill(c,skinm,skin,boil(1),angle=50,press=.86,width=9,neat=.9)
    if face:
        for x in (45.5,60): line(c,on(np.hypot(XX/U-x,YY/U-60)-2.5),INK,boil(3+int(x)),passes=2,press=1.0)
        line(c,on(curve((45,67),(52.5,75),(60.5,67),2.9)),INK,boil(5),passes=1,press=1.0)
        for x in (39.5,66): fill(c,on(np.hypot(XX/U-x,YY/U-66)-3.1),'#f0788f',boil(6+int(x)),press=.8)
    else:
        line(c,on(curve((45,55),(54,63),(47,78),2.0)),line_c,boil(3),passes=1); line(c,on(curve((50,56),(58,61),(68,57),2.0)),line_c,boil(4),passes=1)
    line(c,np.clip(.5-(np.abs(sd)-1.55)*U/1.5,0,1),INK,boil(7),press=.95,passes=1); line(c,np.clip(.5-(np.abs(sd+.3)-1.0)*U/1.5,0,1),INK,boil(17),press=.8,passes=1)
    cuff=np.maximum(np.abs(XX/U-52)-17.5,np.abs(YY/U-89.5)-5.6)-2.4
    under(c,on(cuff),'#fff3cf'); fill(c,on(cuff),cuffc[0],boil(8),angle=20,press=.86)
    for x in (41,52,63): fill(c,on(np.maximum(np.abs(XX/U-x)-2.4,cuff+1)),cuffc[1],boil(9+x),angle=80,press=.88,width=6)
    line(c,on(np.abs(cuff)-1.55),INK,boil(10),press=.95,passes=1)
    return finish(c,out)


def marks():
    """Shown a quarter larger than the hand, so the lines end up around it."""
    c = np.zeros((S, S, 4))
    for k, (r, a0, a1) in enumerate(((49, -149, -132), (57, -146, -135), (52, -48, -31), (57, -46, -36))):
        points = [(51 + r * math.cos(math.radians(a)), 74.8 + r * math.sin(math.radians(a))) for a in np.linspace(a0, a1, 16)]
        line(c, on(poly(points, 3.4)), '#fffaf0', np.random.default_rng([5, k]), passes=2, press=.97)
    return finish(c, 300)
