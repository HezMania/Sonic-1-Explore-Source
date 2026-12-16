"""Pass 3 targeted checks. Run after building with python -B pass3_probe.py.
The instruction harness is deliberately small. No VDP, interrupt or audio emulation.
"""
import sys, runpy, struct
from pathlib import Path
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'EnemyTest'))
from probe import Probe, check, signed, read_patterns, collect
from build_enemy import tile_mask, nemesis, COLORS

class Lab(Probe):
    def step(self):
        op=self.get(self.pc,2)
        # Instructions beyond the standalone ENEMY test's subset.
        if op==0x56f8:  # SNE abs.w
            self.pc+=2
            self.put(self.ea(7,0,1),1,0 if self.z else 255)
        elif op&0xffc0==0x0840: # BCHG #n,ea
            self.pc+=2
            bit=self.fetch()
            size=4 if (op&56)==0 else 1
            dest=self.ea((op>>3)&7,op&7,size)
            x=self.get(dest,size)
            self.z=not (x&(1<<bit))
            self.put(dest,size,x^(1<<bit))
        elif op&0xff00 in (0x0000,0x0a00): # ORI, EORI
            self.pc+=2
            n=(1,2,4)[op>>6&3]
            y=self.get(self.ea(7,4,n),n)
            addr=self.ea(op>>3&7,op&7,n)
            x=self.get(addr,n)
            self.put(addr,n,self.flags(x^y if op&0xa00 else x|y,n))
        elif op&0xfff8==0x51c8: # DBF
            self.pc+=2
            base=self.pc
            off=signed(self.fetch(),2)
            reg=~(op&7)
            val=(self.get(reg,2)-1)&65535
            self.put(reg,2,val)
            if val!=65535:
                self.pc=base+off
        elif op==0xb0fc: # CMPA.W #n,a0
            self.pc+=2
            self.arith(self.r[8],signed(self.fetch(),2)&0xffffffff,4,True)
        elif op==0x588f: # ADDQ.L #4,sp
            self.pc+=2
            self.r[15]+=4
        else:
            super().step()

    def execute(self,entry,stubs=(),stop=()):
        self.pc=self.s[entry]
        top=self.r[15]
        self.put(self.ea(4,7,4),4,0xffffff)
        jumps={self.s[x]:x for x in stubs}
        exits={self.s[x]:x for x in stop}
        self.calls.clear()
        for _ in range(5000):
            self.calls.add(self.pc)
            if self.pc in exits:
                check(self.r[15]==top-4,entry+' exit stack')
                self.r[15]=top
                return exits[self.pc]
            if self.pc==0xffffff:
                check(self.r[15]==top,entry+' stack')
                return
            if self.pc in jumps:
                if jumps[self.pc]=='emycol_d':
                    self.r[1]=0
                self.pc=self.get(self.ea(3,7,4),4)
            else:
                self.step()
        raise RuntimeError('timeout in '+entry)

    def read(self,name,n=1):
        return self.get(self.s[name],n)

    def write(self,name,value,n=1):
        self.put(self.s[name],n,value)

def test(rom,s):
    w=lambda off: int.from_bytes(rom[off:off+2],'big')
    p=Lab(rom,s)
    obj=p.r[8]
    pl=s['v_player']
    if s['CB_SelectDebug']:
        # Start at the real row dispatcher. Stop before entering another mode.
        count=0
        for row,off in enumerate(range(s['LevSel_Ptrs'],s['LevSel_PtrsEnd'],2)):
            tgt=w(off)
            for keys in (0,0x80,0x40,0xc0,0x10,0x20,0x60,0x50):
                p.write('advacnt',row,2)
                p.write('swdata1',keys)
                p.write('v_jpadpress1',keys&0xf0)
                p.write('debugflag',0x5500,2)
                p.write('f_debugcheat',0)
                p.write('soundcnt',0,2)
                dest=p.execute('LevSel_SelectionMade',('soundset',),('LevelSelect','PlayLevel'))
                check(p.read('f_debugcheat')==0,'unlocked cheat')
                if dest=='LevelSelect':
                    check(p.read('debugflag')==0x55 and s['LevSel_Debug'] not in p.calls,'non-stage debug')
                    continue
                check(s['LevSel_Debug'] in p.calls,'missed debug')
                check(p.read('debugflag')==int(bool(keys&64)),f'row {row} keys {keys}')
                p.write('swdata1',0)
                if tgt==0x700:
                    if s['CB_TestStages']:
                        check(p.read('cbSSRequest')==keys&0x30,'test stage request')
                else:
                    expected=tgt&0x3fff
                    if s.get('CB_TestZone'):
                        stage=expected==0x600
                        check(p.read('cbTestZoneMode')==((2 if keys&32 else 1) if stage else 0),'test stage start')
                        if stage: expected=0
                    check(dest=='PlayLevel' and p.read('stageno',2)==expected,'selected stage')
                    p.execute('Level_ChkDebug',stop=('Level_ChkWater',))
                    check(p.read('debugflag')==int(bool(keys&64)),'A released during card')
                count+=1
        check(count>=128,'level select coverage')
        print(count,'valid row/button combinations, release after selection and Sound Test checked')
    for slot,flag,label in [(2,'EnemyTest','enemy00'),(3,'EnemyTest','enemy01'),(4,'FHole','CBHole'),
                              (5,'SwitchDoor','CBGate'),(6,'ACTTests','CBTestSprite'),(7,'MarbleTests','CBMarble')]:
        enabled=s['CB_'+flag] or (slot==6 and s['CB_Scenery'])
        addr=struct.unpack_from('>I',rom,s['Obj_Index']+4*(slot-1))[0]
        check(addr==s[label if enabled else 'speedset'],'dispatch '+label)
    if s['CB_EnemyTest']:
        read_patterns(rom,s)
        collect(rom,s)
        print('ENEMY launch, terrain, poses and original X mask checked')
    for zone,name,start,size in [('GHZ','EnemyXcg',0x3e8,24),('MZ','MarbleXcg',0x371,12)]:
        if name not in s: continue
        compressed=nemesis(tile_mask(),COLORS[:size//4])
        check(rom[s[name]:s[name]+len(compressed)]==compressed,'X mask '+zone)
        seen=0
        for cue in ('Main','Main2',zone,zone+'2','GameOver','Boss','Signpost','Explode',zone+'Animals','Warp','TitleCard'):
            a=s['PLC_'+cue]
            for i in range(w(a)+1):
                ptr,pos=struct.unpack_from('>IH',rom,a+2+i*6)
                tiles=w(ptr)&0x7fff
                if ptr==s[name]:
                    seen+=1
                    check(pos==32*start and tiles==size,'PLC location')
                else:
                    check(pos>=32*(start+size) or pos+32*tiles<=32*start,'overlap '+cue)
        check(seen==1,'missing cue '+zone)
    for name,frames,limit in [('CBGateMap',2,24),('CBHoleMap',2,24),('CBActMap',20,24),
                              ('CBSceneryMap',5,24),('CBMarbleMap',6,12),('thashipat',8,28)]:
        if name not in s: continue
        if name=='CBGateMap' and s.get('CB_GatePieces'):limit=0xf9
        if name=='CBHoleMap' and s.get('CB_HolePieces'):limit=0xb2
        if name=='thashipat' and s.get('CB_LogArt'):limit=0x7b0
        for i in range(frames):
            f=s[name]+w(s[name]+2*i)
            check(0<rom[f]<=16,name+' piece count')
            for j in range(rom[f]):
                _,shape,tile,_=struct.unpack_from('>bBHb',rom,f+1+j*5)
                if name=='CBSceneryMap' and s.get('CB_SceneryArt') and i==3:
                    check((tile&2047)+(1+shape//4)*(1+shape%4)<=0x3b,'palm tiles')
                    continue
                check((tile&2047)+(1+shape//4)*(1+shape%4)<=limit,name+' tile span')
    print('Object dispatch, placeholder cues and mapping footprints checked')
    p.write('stageno',0,2)
    p.write('scra_h_posit',0,2)
    if s['CB_Diagonal']:
        for sub in (13,14):
            for phase in range(129):
                p.spawn(0x100,0x180,0x18,sub)
                p.put(obj+0x32,2,0x100);p.put(obj+0x34,2,0x180)
                p.put(obj+0x26,1,phase)
                p.execute('Plat_Move')
                check(p.get(obj+8,2)==256+(phase-64)*(1 if sub==13 else -1),'diagonal X')
                check(p.get(obj+0x2c,2)==384+phase-64,'diagonal Y')
    if s['CB_SwitchDoor']:
        p.spawn(0xc0,0x3c0,0x1d,0)
        p.put(pl+8,2,0xc0);p.put(pl+12,2,0x3ac);p.put(pl+22,1,19)
        p.write('switchflag',0xabcd,2)
        for x,pressed in ((0xc0,1),(0xc0,1),(0xe0,0),(0xc0,1)):
            p.put(pl+8,2,x)
            p.execute('switch',('actionsub',))
            check(p.read('cbDoorSwitch',2)==pressed and p.get(obj+12,2)==0x3c0+2*pressed,'switch')
        check(p.read('switchflag',2)==0xabcd,'shared switches')
        p.spawn(0x128,0x3b0,5)
        for tick in range(1,33):
            p.execute('CBGate',('atariridesub','frameoutchk','frameout'))
            check(p.get(obj+12,2)==0x3b0-tick and (s['frameout'] in p.calls)==(tick==32),'door lift')
            if tick==7:
                p.write('cbDoorSwitch',0,2)
                p.execute('CBGate',('atariridesub','frameoutchk'))
                check(p.get(obj+12,2)==0x3a9,'door paused')
                p.write('cbDoorSwitch',1,2)
    if s['CB_FHole']:
        for sub in range(3):
            p.spawn(0x100,0x200,4,sub)
            p.put(pl+8,2,0x100);p.put(pl+12,2,0x201);p.put(pl+22,1,19);p.put(pl+34,1,0)
            p.execute('CBHole',('frameoutchk',))
            check(p.get(obj+36,1)==(4 if sub else 6),'hole landing')
            p.execute('CBHole',('frameoutchk',))
            check(bool(p.get(pl+34,1)&8)==bool(sub) and p.get(pl+12,2)==0x201,'hole inside')
            p.put(pl+8,2,0x120)
            p.execute('CBHole',('frameoutchk',))
            check(p.get(obj+36,1)==(2 if sub else 6),'hole exit')
    if s['CB_SpikeBridge']:
        for free in (0,2,6,7,15):
            tmp=Lab(rom,s)
            tmp.spawn(0x100,0x200,0x17,8)
            for slot in range(free+1,96):
                tmp.put(obj+64*slot,1,0x55)
            tmp.execute('thashi',('actionsub',))
            if free>=7:
                check(tmp.get(obj+40,1)==8,'log count')
                coords=sorted((tmp.get(obj+64*j+8,2),tmp.get(obj+64*j+62,1)) for j in range(8))
                check(coords==[(192+i*16,i) for i in range(8)],'log offsets')
                tmp.write('scra_h_posit',0x1000,2)
                tmp.execute('thashi',('actionsub',))
            check(all(tmp.get(obj+64*j,1)==(0 if j<=free else 0x55) for j in range(96)),
                  'orphan or clobbered object on failed spawn or unload')
        p.spawn(0x100,0x200,0x17,8)
        p.put(obj+36,1,2)
        p.put(pl+8,2,0x100);p.put(pl+12,2,0x1e5);p.put(pl+22,1,19);p.put(pl+34,1,0)
        if s.get('CB_LogArt'):p.put(obj+s['patbase'],4,s['thashipat'])
        for tick in range(96 if s.get('CB_LogArt') else 8):
            phase=tick//12 if s.get('CB_LogArt') else tick
            p.write('sys_patno',tick&7)
            p.execute('Hel_Action',('actionsub',))
            check(p.get(obj+36,1)==4 and p.get(obj+32,1)==(0x84 if phase==0 else 0),'spike ride')
        p.put(pl+8,2,0x138)
        p.execute('Hel_Action',('actionsub',))
        check(p.get(obj+36,1)==2,'bridge exit')
    print('Diagonal motion, switch, gate, hole and bridge states checked')
    if s['CB_NormalBounce']:
        p.spawn(0,0)
        p.put(obj+34,1,6)
        for angle,x,y,expected in [(0,300,900,(300,-450)),(64,-512,100,(256,100)),
                                    (128,100,-768,(100,384)),(192,1024,200,(-512,200)),
                                    (32,-768,768,(384,-384)),(32,512,512,(512,512))]:
            p.r[3]=angle
            p.put(obj+16,2,x);p.put(obj+18,2,y)
            p.execute('CBReflect')
            check(all(abs(signed(p.get(obj+16+i*2,2),2)-v)<=2 for i,v in enumerate(expected)),'normal '+str(angle))
        if s['CB_EarlyMotion']:
            for key,y,expected in [(0,800,800),(16,511,511),(16,800,-400)]:
                p.write('cbStartKeys',key)
                p.r[3]=0
                p.put(obj+18,2,y)
                p.execute('CBTestBounce')
                check(signed(p.get(obj+18,2),2)==expected,'floor threshold')
    if s['CB_OldAnimations']:
        p.write('cbStartKeys',16)
        p.r[8]=pl
        for bank in range(4):
            for speed,start in ((0x6ff,8+bank*6),(0x700,30+bank*4)):
                p.spawn(0,0,1)
                p.put(pl+34,1,1);p.put(pl+38,1,bank*32);p.put(pl+20,2,speed)
                p.execute('patchgmain')
                check(p.get(pl+26,1)==start,'animation speed bank')
        p.spawn(0,0,1)
        p.put(pl+28,1,s['id_Stop'])
        for i in range(65):
            p.execute('patchgmain')
            check(p.get(pl+26,1)==(55+(i//8)%2 if i<64 else 1),'skid pose')
        p.r[8]=obj
    if s['CB_HogCycle']:
        p.spawn(0x100,0x180)
        p.put(obj+0x30,2,0)
        for _ in range(256):
            p.execute('Hog_Action',('emycol_d','frameoutchk'))
        check(p.get(obj+8,2)==0x140 and p.get(obj+0x30,2)==255 and p.get(obj+0x33,1)==0,'hog patrol')
    print('Bounce projections, animation banks, skid and Ball Hog timing checked')

    if s['CB_EarlyTitle']:
        p.spawn(0,0)
        for tick in range(42):
            p.execute('advasp0',('patchg','actionsub'))
            check(s['actionsub'] in p.calls,'missing title frame')
            check(p.get(obj+8,2)==0xf8 and p.get(obj+10,2)==256-max(tick-29,0)*8,'title rise')
        check(p.get(obj+36,1)==6,'title final pose')
    if s['CB_ACTTests']:
        for sub,period,base in ((0,17,0),(1,0,3),(2,21,3)):
            p.spawn(128,64,6,sub)
            for i in range(80):
                p.execute('CBTestSprite',('frameoutchk',))
                check(p.get(obj+26,1)==base^(i//period&1 if period else 0),'ACT sprite timing')
    if s['CB_Scenery']:
        p.spawn(0x100,0x180,6,128)
        p.execute('CBTestSprite',('actionsub',))
        check(p.get(obj+8,4)==0xff8000,'cloud motion')
        p.put(obj+8,4,(-44)<<16)
        p.execute('CBTestSprite',('actionsub',))
        check(p.get(obj+8,4)==(467<<16)+0x8000,'cloud wrap')
    if s['CB_MarbleTests']:
        for sub,width in enumerate((16,64,8)):
            p.spawn(128,64,7,sub)
            for i in range(32):
                p.write('gametimer',i,2)
                p.execute('CBMarble',('atariridesub','frameoutchk'))
                check(p.get(obj+s['sprhsize'],1)==width,'Marble width')
                check(p.get(obj+26,1)==(sub if sub<2 else 2+i//8),'Marble pose')
                check((s['atariridesub'] in p.calls)==(sub<2),'Marble solidity')
    if s['CB_PhotoStages']:
        for zone in range(6):
            p.write('stageno',zone*256+2,2)
            p.write('plflag',1)
            p.execute('CBPhotoNext')
            check(p.read('stageno',2)==((zone+1)%6)*256 and p.read('plflag')==0,'photo zone')
            check(p.read('cbPhotoRequest')==1 and p.read('gmmode')==s['gamemd'],'photo reload')
    if s['CB_PhotoStep']:
        p.spawn(160,112,16)
        p.put(obj+26,1,1)
        p.put(obj+0x32,1,1)
        p.write('swdata1',0x30)
        p.write('v_jpadpress1',0x30)
        p.execute('play02',('playwrt','actionsub'))
        check(p.get(obj+26,1)==82,'reverse wrap in PHOTO')
    print('Title, ACT, scrolling, Marble tests and PHOTO controls checked')

if __name__=='__main__':
    test((ROOT/'s1built.bin').read_bytes(),runpy.run_path(str(ROOT/'verify_restoration.py'))['symbols']())
