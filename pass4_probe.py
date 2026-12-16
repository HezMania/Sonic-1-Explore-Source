"""Run selected Pass 4 ROM instructions using the project probe. No VDP emulation."""
from pathlib import Path
import runpy,struct
from pass3_probe import Lab,check,signed
from probe import unpack_kos

ROOT=Path(__file__).resolve().parent

class Pass4Lab(Lab):
    def step(self):
        op=self.get(self.pc,2)
        if op==0xc001: # AND.B d1,d0, playback edge detection
            self.pc+=2
            self.put(~0,1,self.flags(self.r[0]&self.r[1],1))
            return
        if op==0xe0e9: # ASR.W disp(a1), midpoint on junction capture
            self.pc+=2
            addr=self.ea(5,1,2)
            v=self.get(addr,2)
            self.put(addr,2,self.flags(signed(v,2)>>1,2))
            self.c=bool(v&1)
            return
        if op==0xe559: # ROL.W #2,d1 in the layout reader
            self.pc+=2
            v=self.r[1]&65535
            self.put(~1,2,self.flags((v<<2)|(v>>14),2))
        elif op==0x588c or op==0x598c: # ADDQ/SUBQ.L #4,a4
            self.pc+=2
            self.r[12]+=4 if op==0x588c else -4
        elif op in (0x584c,0x594c): # ADDQ/SUBQ.W #4,a4
            self.pc+=2
            self.r[12]+=4 if op==0x584c else -4
        elif op==0xc342: # EXG d1,d2
            self.pc+=2
            self.r[1],self.r[2]=self.r[2],self.r[1]
        else:
            super().step()

def zone(rom,s):
    p=Pass4Lab(rom,s)
    obj=p.r[8]
    check(s['LevSel_PtrsEnd']-s['LevSel_Ptrs']==44 and s['levsel_sndtest_row']==21,'menu count')
    a=s['LevelMenuText']+20*24
    check(rom[a:a+24]==bytes([0x11+ord(x)-65 if x!=' ' else 255 for x in 'TEST STAGE'.ljust(24)]),'row text')
    start=s['CBZoneObjects']
    end=s['CBZoneObjectsEnd']
    rows=list(struct.iter_unpack('>HHBB',rom[start:end]))
    check(rom[start-6:start]==rom[end:end+6]==bytes.fromhex('ffff00000000'),'object sentinels')
    check(rows==sorted(rows) and all(0x500<=r[0]<0x1000 for r in rows),'object range and order')
    bg=set((ROOT/'levels/ghzbg.bin').read_bytes()[2:])-{0}
    chunks=unpack_kos((ROOT/'map256/GHZ.kos').read_bytes())
    used={v&1023 for n in bg for v, in struct.iter_unpack('>H',chunks[(n-1)*512:n*512])}
    check(not bg.intersection({5,26}) and not used.intersection({1,10}),'test modifies background')
    for j in range(8):
        a0=0xa440+128*j
        p.ram[a0:a0+64]=bytes([j+1])*64
    before=p.ram[:]
    p.execute('CBTestMapSet')
    for j in range(8):
        a0=0xa440+128*j
        check(p.ram[a0:a0+64]==before[a0:a0+64],'background preservation')
    for i in range(256):
        patch=0x200a if 12<=i//16<15 and i%16<4 else 0
        floor=0x2001 if i//16==8 else 0
        if s.get('CB_TestTerrain'):
            if patch and i//16==12:patch=0x2001
            if i//16 in (9,10):floor=0xa
        check(p.get(0xff3200+2*i,2)==patch,'4x3 patch')
        check(p.get(0xff0800+2*i,2)==floor,'floor span')
    for mode,x,y in [(1,0x620,0x16b),(2,0xee0,0x16c)]:
        p.write('cbTestZoneMode',mode)
        p.execute('CBZoneStart')
        check((p.r[1]&65535,p.r[0]&65535)==(x,y),'camera origin')
        check((p.get(s['v_player']+8,2),p.get(s['v_player']+12,2))==(x,y),'stage start')
        check(p.read('scralim_left',2)==0x500 and p.read('scralim_right',2)==0xec0,'bounds')
        check(p.read('scralim_down',2)==0x170 and p.read('scralim_n_down',2)==0x170,'Y limits')
        p.write('scra_h_posit',x-160,2)
        p.execute('OPL_Main',stop=('OPL_ClrList',))
        check(p.read('asetadr',4)==start,'custom layout selected')
        card=Pass4Lab(rom,s)
        card.write('cbTestZoneMode',mode)
        card.execute('Card_CheckSBZ3',stop=('Card_ChkPos',))
        check([card.get(obj+64*j+26,1) for j in range(4)]==[12,13,6+mode,10],'test card selection')
        loader=Pass4Lab(rom,s)
        loader.write('cbTestZoneMode',mode)
        loader.write('scra_h_posit',x-160,2)
        loader.execute('OPL_Main')
        edge=(x-160)&0xff80
        expected=[(a,b,c&127,d) for a,b,c,d in rows if edge-128<=a<edge+640]
        actual=[(loader.get(k+8,2),loader.get(k+12,2),loader.get(k,1),loader.get(k+40,1))
                 for k in range(obj,obj+96*64,64) if loader.get(k,1)]
        check(actual==expected,'streamed objects at test start')
    p.write('cbTestZoneMode',0)
    p.execute('OPL_Main',stop=('OPL_ClrList',))
    check(p.read('asetadr',4)==s['ObjPos_GHZ1'],'regular layout unchanged')
    if s['CB_EnemyTest']:
        p.r[8]=obj
        p.r[7]=93
        for x in [0x620,0xee0,0xf80,0x5a0,0x800,0x830,0xb18,0xe38]:
            p.spawn(x,0xa0)
            for _ in range(60):
                p.run('enemy00')
                if p.sample()[4]==0: break
            check(p.sample()[1]+14==(0xbf if x in (0x800,0x830,0xb18,0xe38) else 0x17f),'terrain contact')
    print('Test Stage menu, both starts, bounds, terrain, backdrop and',len(rows),'placements checked')

def encounters(rom,s):
    p=Pass4Lab(rom,s);o=p.r[8];pl=s['v_player']
    if s['CB_SaveRings']:
        for count,flags in [(0,0),(77,1),(208,7)]:
            p.write('plring_s',count,2);p.write('plring_f2_s',flags)
            p.execute('playload')
            check(p.read('plring',2)==count and p.read('plring_f2')==flags,'checkpoint restore')
    if s['CB_SBZBarriers']:
        a=s['ObjPos_SBZ2'];n=0
        while p.get(a,2)!=65535:
            x,y,t,b=struct.unpack_from('>HHBB',rom,a);a+=6
            if t!=0xa6 or b not in (17,19,21,23): continue
            n+=1
            p.spawn(x,y,38,b)
            p.write('stageno',0x501,2);p.put(o+35,1,n)
            p.execute('Mon_Main',stop=('Invis_Solid',))
            check(p.get(o,1)==0x71 and p.get(o+25,1)==16 and p.get(o+22,1)==(b-15)*8,'barrier size')
            p.put(s['flagworkcnt']+2+n,1,128)
            p.write('scra_h_posit',0,2)
            p.execute('Invis_Solid.delete')
            check(p.get(s['flagworkcnt']+2+n,1)==0 and not p.get(o,1),'barrier respawn bit')
        check(n==10,'expected 10 scoli entries')
        for z,t,i in ((0x501,6,2),(0x500,17,2),(0x501,17,0)):
            p.spawn(300,100,38,t);p.put(o+35,1,i);p.write('stageno',z,2)
            p.execute('Mon_Main',stop=('Mon_Solid','Invis_Solid'))
            check(p.get(o,1)==38,'ordinary monitor')
    if s['CB_LampTouch']:
        p.spawn(0,0,0x86)
        p.execute('BossPlasma_Main',stop=('BossPlasma_Generator',))
        check(p.get(o+32,1)==0x8b,'launcher collision')
    if s['CB_PlasmaTable']:
        p.spawn(0x2588,0x53c,0x86)
        shots=[]
        for i in range(8):
            for j in range(1,5):p.put(o+64*j,1,0)
            p.put(o+41,1,1)
            p.execute('lamp_fire',stop=('loc_1A954',))
            row=tuple(p.get(o+64*j+48,2)-s['boss_fz_x'] for j in range(1,5))
            check(all(-16<=x-(296-79*k)<=15 for k,x in enumerate(row)),'plasma lanes')
            check(p.get(o+56,2)==4,'plasma count')
            shots.append(row)
        check(shots[:4]==shots[4:] and len(set(shots))==4 and len(set(sum(shots,())))==12,'plasma cycle')
    print('Checkpoint rewards, barrier discrimination and plasma routines checked')

def motion(rom,s):
    p=Pass4Lab(rom,s);o=p.r[8];pl=s['v_player']
    if s['CB_SineCater']:
        p.spawn(96,100,120);p.put(o+36,1,2)
        for t,h in [(0,100),(16,104),(32,100),(48,96)]:
            p.write('gametimer',t,2)
            p.execute('CBCaterBob',('actionsub',))
            check(p.get(o+12,2)==h,'Caterkiller offset')
            p.execute('imo',stop=('Cat_Head',))
            check(p.get(o+12,2)==100 and p.get(o+41,1)==0,'Caterkiller drift')
    if s['CB_LiveBat']:
        p.spawn(96,100);p.put(o+37,1,2)
        p.put(o+54,2,195);p.put(pl+12,2,108);p.put(pl+8,2,128)
        p.execute('Bas_Action.dropfly')
        check(p.get(o+37,1)==4 and p.get(o+16,2)==256 and not p.get(o+18,2),'bat live target')
    if s['CB_SineBubbles']:
        p.spawn(96,128);p.put(o+48,2,96)
        for phase,want in ((0,96),(32,100),(64,96),(96,92)):
            p.put(o+38,1,phase)
            p.execute('Bub_ChkWater.wobble',stop=('Bub_ChkWater.display',))
            check(p.get(o+8,2)==want,'bubble cycle')
    if s['CB_EarlyBurro']:
        for sub,routine in ((0,6),(128,8)):
            p.spawn(100,100,45,sub)
            p.execute('Burro_Main',stop=('Burro_Action',))
            check(p.get(o+37,1)==routine,'Burrobot spawn')
        p.spawn(0xc0,0x370,45,128)
        p.execute('Burro_Main',stop=('Burro_Action',))
        for _ in range(60):
            p.execute('Burro_Action.fall')
            if p.get(o+37,1)==0:break
        check(p.get(o+37,1)==0 and p.get(o+12,2)==0x3ac and not p.get(o+18,2),'Burrobot landing')
    if s['CB_RatchetBrick']:
        p.spawn(96,0x598,70,5);p.put(o+50,2,0x5c0)
        for i in range(1,257):
            p.execute('Brick_Step')
            check(p.get(o+12,2)==min(0x5c0,0x598+16*(i//64)),'brick interval or clamp')
    if s['CB_TouchSpikes']:
        for sub,ctype in ((8,0x83),(24,0x82),(0,0)):
            p.spawn(96,100,54,sub)
            target=p.execute('Spik_Main',stop=('Spik_Display','Spik_Upright'))
            check(p.get(o+32,1)==ctype and (target=='Spik_Display')==bool(ctype),'touch spike modes')
    if s['CB_SolidOrbit']:
        p.spawn(160,100);p.write('sysdirflag',0)
        p.put(s['sysdirflag']+34,1,0x55);p.put(s['sysdirflag']+38,1,0x5a)
        p.execute('Circ_Main',('atariridesub',))
        check([x&65535 for x in p.r[1:5]]==[35,8,9,160] and p.get(o+8,2)==165 and p.get(o+12,2)==110,'circling solid transfer')
    print('Enemy motion, bubble cycle, brick cadence, touch spikes and solid orbit checked')

def walls(rom,s):
    class Watch(Pass4Lab):
        def step(self):
            if self.pc in (self.s['loc_1B210'],self.s['CBSSBackCell']):
                self.visit.append((self.r[8]-(self.pc==self.s['CBSSBackCell']),self.r[12]))
            super().step()
    p=Watch(rom,s)
    base=s['v_ssbuffer1']+0x400
    order=[(base+y*128+x,s['v_ssbuffer3']+4*(y*16+x)) for y in range(16) for x in range(16)]
    for pos,_ in order:p.put(pos,1,0)
    for parity in [0,1]:
        p.visit=[]
        p.r[8]=base;p.r[12]=s['v_ssbuffer3'];p.r[7]=15
        p.write('v_vbla_byte',parity)
        p.execute('CBSSGrid',stop=('CBSSGridEnd',))
        check(p.visit==(order[::-1] if parity else order),'special stage grid order')
    print('All 256 map cells paired with the correct coordinate in both directions')

def recorder(rom,s):
    # Measure the live GHZ Enigma output, including every inline value.
    start=s['zone1blk']
    width=rom[start]+bin(rom[start+1]).count('1')
    bits=''.join(f'{x:08b}' for x in rom[start+6:start+0x4000])
    pos=output=0
    def get(n):
        nonlocal pos
        pos+=n
        return int(bits[pos-n:pos],2)
    while True:
        kind=(4+get(2)) if get(1) else get(1)
        count=1+get(4)
        if kind==7 and count==16:break
        if kind>=4:pos+=width*(count if kind==7 else 1)
        output+=count*2
    check(s['blockwk']+output<=s['cbTapeEnd'] and s['cbTape']+1024<=s['rotbuf'],'tape memory')
    p=Pass4Lab(rom,s)
    base=s['cbTape']
    p.put(base-2,2,0xaacc);p.put(base+1024,2,0x3355)
    p.execute('CBTapeInit')
    take=[0,0]+[8]*257+[8|32]*2+[8,0,4,0,4]
    for b in take:
        p.write('swdata1',b)
        p.execute('CBTapeInput')
    check(p.get(base,4)==0x000108ff and p.get(base+4,4)==0x08002801,'run-length split')
    check(p.read('cbTapeEnd',2)==18,'encoded take length')
    p.write('cbTapeMode',1)
    p.execute('CBTapeInit')
    prev=0
    for b in take:
        p.write('swdata1',0x55)
        p.execute('CBTapeInput')
        check(p.read('swdata1')==b and p.read('v_jpadpress1')==b&~prev,'replay edge or duration')
        prev=b
    p.write('swdata1',0x22)
    p.execute('CBTapeInput')
    check(p.read('cbTapeMode')==3 and p.read('swdata1')==0x22,'playback release')
    p.execute('CBTapeInit')
    for i in range(520):
        p.write('swdata1',4 if i&1 else 8)
        p.execute('CBTapeInput')
    check(p.read('cbTapeEnd',2)==1024 and p.read('cbTapeMode')==3,'capacity')
    check(p.get(base-2,2)==0xaacc and p.get(base+1024,2)==0x3355,'tape overrun')
    print('Recorder checked against GHZ block extent, 256-frame runs, press edges and 512-entry limit')

def junction(rom,s):
    """Exercise Obj66, actual side collision, edit placement and the sprite buffer."""
    def pieces(frame):
        a=s['mawarupat']
        a+=struct.unpack_from('>h',rom,a+2*frame)[0]
        return list(struct.iter_unpack('>bBHb',rom[a+1:a+1+5*rom[a]]))
    hub=[(y,10,(i<<11),x) for i,(x,y) in enumerate(((-24,-24),(0,-24),(-24,0),(0,0)))]
    check(pieces(17)==hub and len(pieces(16))==12,'junction center or rim')
    for i in range(16):
        dx,dy=struct.unpack_from('>bb',rom,s['Jun_ChgPos.data']+2*i)
        check(pieces(i)[2:]==[(y+dy,w,a,x+dx) for y,w,a,x in hub],'moving center %d'%i)
    base=0x4000+s['ArtTile_SBZ_Junction']
    rows=[]
    for a in range(s['ObjPos_SBZ1'],len(rom),6):
        x,y,kind,sub=struct.unpack_from('>HHBB',rom,a)
        if x==65535:break
        if kind&127==s['mawaru_act']:rows.append((x,y,sub))
    check(rows==[(0x590,0x470,0),(0x1490,0x170,2)],'SBZ junction placements')
    obj=s['v_lvlobjspace']
    step=s['actwide']
    player=s['v_player']
    def tick(p,count=3):
        for n in range(count):
            p.r[8]=obj+n*step
            p.execute('mawaru')
        p.execute('patset')
        check(p.read('linkdata')==(6,18,22)[count-1],'junction sprite count')
        if count==3:
            a=(s['sprbuf']&65535)+18*8
            tail=list(struct.iter_unpack('>HBBHH',p.ram[a:a+32]))
            check(tail==[(240+y,w,19+i,base+attr,288+x) for i,(y,w,attr,x) in enumerate(hub)],
                  'center moved or obscured the gap')
    def setup(x,y,sub):
        p=Pass4Lab(rom,s)
        p.spawn(x,y,s['mawaru_act'],sub)
        p.write('scra_h_posit',x-160,2)
        p.write('scra_v_posit',y-112,2)
        return p
    delay=2 if s['CB_FastJunction'] else 8
    for x,y,sub in rows:
        p=setup(x,y,sub)
        for i in range(16*delay):
            tick(p)
            check(p.get(obj+s['patno'],1)==(1+i//delay)%16,'junction rate')
        p.put(s['switchflag']+sub,1,1)
        for i in range(2*delay):
            tick(p)
            check(p.get(obj+s['patno'],1)==15-i//delay,'switch edge')
        p.write('scra_h_posit',x+1024,2)
        for n in range(3):
            p.r[8]=obj+n*step
            p.execute('mawaru')
            check(p.get(p.r[8],1)==0,'junction unload')
        for side in (-1,1):
            p=setup(x,y,sub)
            if sub:p.put(s['switchflag']+sub,1,1)
            tick(p)
            p.put(player,1,1)
            p.put(player+s['r_no0'],1,2)
            p.put(player+s['xposi'],2,x+46*side)
            p.put(player+s['yposi'],2,y)
            p.put(player+s['sprvs'],1,19)
            p.put(player+s['xspeed'],2,-side*0x200)
            held=False
            for i in range(32*delay):
                tick(p)
                if p.read('playerflag'):
                    if not held:
                        check(p.get(obj+s['patno'],1)==(14 if side<0 else 7),'entry angle')
                    held=True
                elif held:break
            check(held and not p.read('playerflag') and p.get(obj+s['r_no0'],1)==2,'junction release')
            vx=0x800 if sub and side<0 else 0
            check(p.get(player+s['xspeed'],2)==vx and p.get(player+s['yspeed'],2)==0x800,'exit velocity')
    for free in (0,1):
        p=setup(*rows[0])
        for a in range(obj+(1+free)*step,s['v_lvlobjend'],step):p.put(a,1,1)
        tick(p,1+free)
        check(p.get(obj+s['r_no0'],1)==2,'junction allocation fallback')
    p=Pass4Lab(rom,s)
    p.r[8]=player
    p.write('stageno',5)
    p.put(player,1,1)
    p.put(player+s['actflg'],1,4)
    p.put(player+s['xposi'],2,160)
    p.put(player+s['yposi'],2,112)
    def tap(buttons):
        for b in (buttons,0):
            p.write('swdata1',b)
            p.write('v_jpadpress1',b)
            p.execute('edit')
    tap(0)
    check(p.read('editno')==0,'initial SBZ item')
    tap((1<<s['bitA'])|(1<<s['bitC']))
    check(p.get(player+s['patno'],1)==17 and p.get(player+s['sproffset'],2)==base and
          p.get(player+s['patbase'],4)==(s['mawaru_act']<<24)|s['mawarupat'],'SBZ debug preview')
    tap(1<<s['bitC'])
    check(p.get(obj,1)==s['mawaru_act'] and p.get(obj+s['userflag'],1)==0,'debug placement')
    print('Junction verified at both SBZ1 sites, 16 angles, two entries, both exits, unloading and debug')

def test_pass4(rom,s):
    check(s.get('Pass4'),'Pass 4 is disabled')
    if s['CB_TestZone']:zone(rom,s)
    if s['CB_StageRecorder']:recorder(rom,s)
    encounters(rom,s)
    motion(rom,s)
    if s['CB_ReverseWalls']:walls(rom,s)
    if s.get('CB_JunctionCenter'):junction(rom,s)
    if s.get('CB_SceneryArt'):
        from scenery_probe import test_scenery
        test_scenery(rom,s)

if __name__=='__main__':
    test_pass4((ROOT/'s1built.bin').read_bytes(),runpy.run_path(str(ROOT/'verify_restoration.py'))['symbols']())
