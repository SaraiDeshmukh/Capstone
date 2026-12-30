"""The drawings for the games and pages, before they are coloured in."""
import math
R,OR,Y,G,T,B,S_,P,K,BR,C,GR='#e2463b','#f68b33','#fcc62b','#55b060','#2fa497','#3a8bd6','#7fcaf0','#8a63cf','#f386ab','#9a6440','#fff0cf','#a5abb3'
def o(w=3.8): return f'stroke="#000" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"'
def f(d,c,w=3.8,x=''): return f'<path d="{d}" fill="{c}" {o(w)} {x}/>'
def n(d,w=3.8,c='#000'): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def fat(d,c,w,e=6): return n(d,w+e)+n(d,w,c)                 # a thick coloured line with an outline
def dot(x,y,r,c,w=0): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" '+(o(w) if w else 'stroke="none"')+'/>'
def box(x,y,w,h,r,c,l=3.8): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{c}" {o(l)}/>'
def g(t,*s): return f'<g transform="{t}">'+''.join(s)+'</g>'
def star(cx,cy,ro,ri,k=5,a0=-90):
    p=[]
    for i in range(2*k):
        r=ro if i%2==0 else ri; a=math.radians(a0+i*180/k); p.append(f'{cx+r*math.cos(a):.1f} {cy+r*math.sin(a):.1f}')
    return 'M'+' L'.join(p)+'Z'
def rays(cx,cy,r1,r2,k,w,c,a0=0): return ''.join(n(f'M{cx+r1*math.cos(a):.1f} {cy+r1*math.sin(a):.1f}L{cx+r2*math.cos(a):.1f} {cy+r2*math.sin(a):.1f}',w,c) for a in [math.radians(a0+i*360/k) for i in range(k)])
ICONS={
'act_read': g('rotate(36 52 52)', box(39,48,24,50,9,B), box(34,43,34,11,4,Y), dot(51,22,23,R,3.8), n('M33 15q18 11 36 0M32 30q19 11 38 0',2.8)) + n('M31 41q-10 -13 1 -28',5,OR)+n('M18 46q-15 -20 1 -41',5,P),
'act_twist': dot(50,44,35,Y,3.8)+dot(37,36,4.6,'#000')+n('M56 37q7 -8 14 0')+f('M32 51q18 17 36 0q-4 -3 -18 -3q-14 0 -18 3Z','#8c2f2f',3.4)+fat('M47 58C40 72 63 70 56 81C51 91 68 97 74 86',K,9.5,6)+n('M49 62C45 70 60 71 57 78',1.8,'#c9527c'),
'act_punct': fat('M14 34C10 8 50 6 46 33C44 47 30 46 30 63',B,10,6.5)+dot(30,82,7.4,B,3.4)+fat('M75 12L70 60',R,12,6.5)+dot(69,82,8,R,3.4),
'act_story': f('M5 28Q28 17 50 30Q72 17 95 28V84Q72 73 50 87Q28 73 5 84Z',B)+f('M12 23Q32 12 50 26V78Q32 65 12 74Z',C)+f('M88 23Q68 12 50 26V78Q68 65 88 74Z',C)+n('M21 33q10 -4 20 3M21 44q10 -4 20 3M21 55q10 -4 20 3',3.4,GR)+dot(67,35,7.5,Y)+f('M55 64Q62 47 71 55Q78 47 84 62Q68 54 55 64Z',G,2.4),
'act_tf': fat('M9 54L26 74L50 24',G,11,6.5)+fat('M62 38L90 76',R,10,6.5)+fat('M90 38L62 76',R,10,6.5)+n('M62 38L90 76',10,R),
'act_next': dot(50,46,27,Y,3.8)+dot(39,43,4,'#000')+dot(61,43,4,'#000')+dot(32,53,4.6,K)+dot(68,53,4.6,K)+f('M43 48H57L50 58Z',OR,3)+f('M16 62L28 72L39 61L50 72L61 61L72 72L84 62C86 85 71 98 50 98C29 98 14 85 16 62Z',C)+dot(34,85,4.6,S_)+dot(52,89,4,K)+dot(68,83,4.6,G)+f('M25 29C27 11 41 0 50 0C59 0 73 11 75 29L66 21L58 31L50 21L42 31L34 21Z',C)+dot(50,10,3.6,S_),
'act_flash': g('rotate(-17 50 60)',box(25,14,50,68,7,P))+g('rotate(11 50 60)',box(27,15,50,68,7,OR))+g('rotate(-3 50 52)',box(24,18,52,70,7,C),f('M50 44C41 34 30 42 32 55C34 69 44 75 50 70C56 75 66 69 68 55C70 42 59 34 50 44Z',R),n('M50 43q1 -7 5 -10',3.6,BR),f('M52 37q9 -9 14 -2q-6 7 -14 2Z',G,2.4)),
'act_syn': rays(33,35,23,31,9,5,OR,10)+dot(33,35,17,Y,3.8)+f('M72 40A28 28 0 1 0 95 78A23 23 0 0 1 72 40Z',B)+dot(82,53,3.4,Y)+dot(92,64,2.6,Y),
'act_wotd': f(star(50,53,45,22),Y,4.2)+dot(41,50,3.9,'#000')+dot(59,50,3.9,'#000')+n('M41 60q9 9 18 0',3.6)+dot(33,58,4,K)+dot(67,58,4,K),
'act_match': fat('M19 60C14 10 86 10 81 60',P,8.5,6.5)+box(8,52,23,34,10,T)+box(69,52,23,34,10,T)+n('M45 74V46L63 41V68',4.2)+f('M45 74q-1 7 -8 6q-6 -2 -3 -7q4 -5 11 1Z',R,3)+f('M63 68q-1 7 -8 6q-6 -2 -3 -7q4 -5 11 1Z',R,3),
'act_fill': g('rotate(42 57 45)',box(46,-2,22,14,6,K),box(46,11,22,8,1,GR),box(46,18,22,42,1,Y),f('M46 60L57 84L68 60Z',C),f('M53 75.5L57 84L61 75.5Z','#000',2),n('M54 22V57M61 22V57',2.4,OR))+n('M4 95H24',6.4,R)+n('M38 95H58',6.4,B)+n('M72 95H92',6.4,G),
'act_jspell': g('rotate(-3 28 70)',box(7,50,42,42,7,R),n('M18 82L28 60L38 82M22 74H34',5,C))+g('rotate(4 72 70)',box(52,50,42,42,7,B),n('M64 60V82H74C84 82 84 71 74 71H64M74 71C82 71 82 60 74 60H64',5,C))+g('rotate(-9 50 27)',box(29,5,42,42,7,G),n('M60 18C50 9 39 16 39 26C39 37 51 43 61 34',5,C)),
'act_jumble': f('M8 34H27C21 18 47 18 41 34H60V53C76 47 76 73 60 67V86H8V68C23 74 23 47 8 53Z',B)+f('M66 6H93V34H83C87 47 69 47 73 34H62V25C51 29 51 12 62 16V6Z',OR),
'act_fix': g('rotate(42 50 50)',box(4,35,92,30,15,K),box(36,35,28,30,2,C,2.8))+g('rotate(-42 50 50)',box(4,35,92,30,15,'#f0a878'),box(36,35,28,30,2,C,2.8),*[dot(x,y,2.0,BR) for x,y in((15,46),(15,55),(24,50),(76,50),(85,46),(85,55))]),
'act_verb': f('M50 6C63 14 76 17 89 15C92 52 80 82 50 95C20 82 8 52 11 15C24 17 37 14 50 6Z',R)+f('M59 20L30 55H47L39 82L70 44H54Z',Y),
'ui_flame': f('M50 5C57 22 80 34 82 61C83 82 69 95 50 95C31 95 17 82 18 63C18 50 27 43 28 30C37 34 42 40 44 48C51 37 53 21 50 5Z',OR)+'<path d="M51 50C57 62 66 66 66 78C66 88 58 91 50 91C42 91 34 88 34 78C34 68 46 63 51 50Z" fill="'+Y+'"/>',
'ui_goal': dot(47,54,40,R,3.8)+dot(47,54,29,C,2.8)+dot(47,54,18,R,2.8)+dot(47,54,7.5,C,2.8)+n('M47 54L86 14',4.6)+f('M78 22L80 9L91 2L92 11L99 13L91 22Z',Y,3),
'ui_rainbow': ''.join(n(f'M{50-r} 78A{r} {r} 0 0 1 {50+r} 78',7.4,c) for r,c in((44,R),(37,OR),(30,Y),(23,G),(16,B),(9,P)))+f('M-1 84C-3 73 7 69 11 73C13 62 29 63 29 73C38 72 39 87 30 88H5C1 88 -1 87 -1 84Z',C)+f('M61 84C59 73 69 69 73 73C75 62 91 63 91 73C100 72 101 87 92 88H67C63 88 61 87 61 84Z',C),
'ui_level': f('M5 74H27V94H5Z',R)+f('M27 60H49V94H27Z',OR)+f('M49 46H71V94H49Z',Y)+f('M71 32H93V94H71Z',G)+n('M81 32V4',4.4)+f('M81 4L99 11L81 19Z',R,3.2),
}
