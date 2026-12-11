import re,csv,sys,math
from pathlib import Path
S=str(Path(__file__).parent)+'/'  # cần ball.xml, tpl.xml (giải zlib từ DDTank41 Tank.Request)
def items(path,tag='Item'):
    t=open(path,encoding='utf8',errors='replace').read();return [dict(re.findall(r'(\w+)="([^"]*)"',m.group(1))) for m in re.finditer(r'<Item ([^>]*?)/?>',t)]
ball={a['ID']:a for a in items(S+'ball.xml')}
tpl={a['TemplateID']:a for a in items(S+'tpl.xml') if a.get('CategoryID')=='7'}
NAMES={0:'Lựu đạn',1:'Pháo',2:'Tủ thuốc',3:'Lu gạch',4:'Tủ lạnh (TV)',5:'Phi tiêu',7:'Giỏ đồ',8:'VIP Thương Cổ',9:'Sấm sét',10:'Búa phá đá',11:'Tên nỏ',12:'AK-48',13:'Túi vũ khí',14:'Túc cầu',15:'Boomerang',16:'Kiếm Thánh',17:'Bazooka',18:'Ná Thần',19:'Búa Minotaure'}
PAIRS={0:(101,111),1:(161,171),2:(341,351),3:(381,391),4:(321,331),5:(121,131),7:(401,411),8:(482,492),9:(141,151),10:(20,21),11:(18,19),12:(22,23),13:(361,371),14:(261,271),15:(461,471),16:(221,231),17:(241,251),18:(281,291),19:(661,671)}
IMPACT={8:(481,491),10:(20,20),11:(18,18),18:(282,291)}
TPL={0:'7016',1:'7015',2:'7021',3:'7019',4:'7023',5:'7017',7:'7020',8:'70361',9:'7018',10:'7001',11:'7002',12:'7003',13:'7022',14:'7039',15:'7035',16:'7031',17:'7032',18:'7040',19:'7037'}
PRICE=[0,650,950,450,550,800,0,700,600,1200,180,220,300,250,280,0,0,0,0,0]
GET={0:'Shop (mặc định)',8:'Nhiệm vụ Tà Thần Siêu khó',15:'TT: Vua bắn ngược ×50',16:'TT: Kỹ thuật siêu phàm ×30',17:'TT: BPOW thành công ×100',18:'TT: Tự tay hạ 100 địch',19:'TT: Hạt nhân thần chưởng ×20'}
# gunny-online Battle.java rules
thrown=lambda w:w in(1,2,3,4,5,7,8,10,13,14,15,16,18,19)
amin=lambda w:0 if w==5 else 15 if w==4 else 20 if w==2 else 10 if w==7 else 15 if w==1 else 10 if w==3 else 15 if w==9 else 20
amax=lambda w:90 if w in(3,5,8,9) else 70 if w==4 else 75 if w==2 else 80 if w==7 else 60 if w==1 else 65
dmg=lambda w:{0:290,1:390,2:300,4:370,8:410,7:315}.get(w,330)
rad=lambda w:{0:15,1:10,2:10,4:17,7:14}.get(w,12)
grav=lambda w:{4:14,2:10,7:12}.get(w,11)
windd=lambda w:{4:11,2:5,7:8,1:9}.get(w,7)
def direc(w,p):return w in(11,12,16,17,9,2) or (w==19 and p) or (w==8 and not p) or (p and w==0)
def spin(w,p):return 10 if (w in(1,7,13,14,15) or p and w in(3,4,8)) else 2
def ddt(p7,lv):return round(p7*1.1**lv-p7)+p7
def go(base,lv):return base*(lv+1)//2
rows=[]
for w in sorted(NAMES):
    t=tpl[TPL[w]];n,p=PAIRS[w];bn,bp=ball[str(n)],ball[str(p)]
    imp=IMPACT.get(w,(n,p))
    P7=int(t['Property7'])
    rows.append(dict(id=w,ten=NAMES[w],nhan=GET.get(w,'Shop %d'%PRICE[w] if PRICE[w] else ''),
      go_dmg=dmg(w),go_bpow_dmg=dmg(w)*170//100,go_r=rad(w),go_r_bpow=max(20,rad(w)+5),go_goc=f'{amin(w)}–{amax(w)}',go_nem='ném' if thrown(w) else 'bắn',
      go_trongluc=grav(w),go_gio=f'gió/{windd(w)}',go_quay=('hướng bay' if direc(w,False) else f'xoay /{spin(w,False)} tick'),go_quay_bpow=('hướng bay' if direc(w,True) else f'xoay /{spin(w,True)} tick'),
      go_p10=go(dmg(w),10),go_p12=go(dmg(w),12),go_p15=go(dmg(w),15),
      dan=f'{n}/{p}',no=f'{imp[0]}/{imp[1]}',
      power=f"{bn['Power']}/{bp['Power']}",radii=f"{bn['Radii']}/{bp['Radii']}",amount=f"{bn['Amount']}/{bp['Amount']}",
      flyfx=f"{bn['FlyingPartical']}/{bp['FlyingPartical']}",spinv=f"{bn['SpinV']}/{bp['SpinV']}",snd=f"{bn['ShootSound']}-{bn['BombSound']} / {bp['ShootSound']}-{bp['BombSound']}",
      ddt_tpl=TPL[w],ddt_ten=t['Name'],ddt_pic=t['Pic'],atk=t['Attack'],dfn=t['Defence'],agi=t['Agility'],luk=t['Luck'],
      ddt_goc=f"{t['Property5']}–{t['Property6']}",p7=P7,delay=t['Property8'],p7_10=ddt(P7,10),p7_12=ddt(P7,12),p7_15=ddt(P7,15)))
out=sys.argv[1]
with open(out+'/thong-so.csv','w',newline='') as f:
    wr=csv.DictWriter(f,fieldnames=list(rows[0]));wr.writeheader();wr.writerows(rows)
def md(cols,hdr):
    s='| '+' | '.join(hdr)+' |\n|'+'---|'*len(hdr)+'\n'
    for r in rows:s+='| '+' | '.join(str(r[c]) for c in cols)+' |\n'
    return s
open(out+'/bang-ddtank41.md','w').write(md(['id','ten','ddt_tpl','ddt_ten','ddt_pic','atk','dfn','agi','luk','ddt_goc','p7','delay','p7_10','p7_12','p7_15'],['ID','Vũ khí','Template','Tên DDTank','Pic','Công','Thủ','Nhanh','May','Góc (P5–P6)','ST gốc (P7)','Delay (P8)','+10','+12','+15']))
open(out+'/bang-balllist.md','w').write(md(['id','ten','dan','no','power','radii','amount','spinv','flyfx','snd'],['ID','Vũ khí','Đạn thường/Bpow','Nổ thường/Bpow','Power','Radii','Amount (số viên)','SpinV','FlyingPartical','Âm bắn-nổ']))
open(out+'/bang-gunny-online.md','w').write(md(['id','ten','nhan','go_nem','go_goc','go_dmg','go_bpow_dmg','go_r','go_r_bpow','go_trongluc','go_gio','go_quay','go_quay_bpow','go_p10','go_p12','go_p15'],['ID','Vũ khí','Nhận','Kiểu','Góc','ST gốc','ST Bpow (×1,7)','Bán kính','BK Bpow','Trọng lực','Gió','Hình đạn thường','Hình đạn Bpow','+10','+12','+15']))
print('ok')
