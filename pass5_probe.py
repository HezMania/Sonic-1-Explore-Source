"""Read-only Pass 5 tests. Check the same staged ROM that will be published."""
from pathlib import Path
import struct
from pass4_probe import Pass4Lab, check
from MappingAudit.romgfx import unpack_nem

ROOT=Path(__file__).resolve().parent

def pieces(rom,s,name,frame):
    ptr=s[name]
    ptr+=struct.unpack_from('>h',rom,ptr+2*frame)[0]
    return list(struct.iter_unpack('>bBHb',rom[ptr+1:ptr+1+rom[ptr]*5]))

class FiveLab(Pass4Lab):
    """Record VDP port writes. Substitute only the two Nemesis decoder calls."""
    def __init__(self,rom,s):
        self.vram=bytearray(65536)
        self.dest=None
        self.runs=[]
        super().__init__(rom,s)

    def put(self,a,n,v):
        if a>=0 and (a&0xffffff)==0xc00004:
            check(n==4 and (v&0xc000fffc)==0x40000000,'VRAM write command')
            self.dest=((v>>16)&0x3fff)|((v&3)<<14)
            check(self.dest%32==0,'pattern alignment')
            self.runs.append([self.dest//32,0])
        elif a>=0 and (a&0xffffff)==0xc00000:
            self.transfer((v&((1<<(8*n))-1)).to_bytes(n,'big'))
        else:
            super().put(a,n,v)

    def transfer(self,data):
        stop=self.dest+len(data)
        check(stop<=65536,'VRAM wrap')
        self.vram[self.dest:stop]=data
        self.runs[-1][1]+=len(data)
        self.dest=stop

    def step(self):
        if self.pc in (self.s['bitdevr'],self.s['bitdev']):
            px=unpack_nem(self.rom,self.r[8])
            data=bytes(a*16+b for a,b in zip(px[::2],px[1::2]))
            if self.pc==self.s['bitdevr']:
                check(self.r[12]&0xffffff==0xff0000,'temporary chunk RAM')
                self.ram[:len(data)]=data
            else:
                self.transfer(data)
            self.pc=self.get(self.ea(3,7,4),4)
            return
        if self.get(self.pc,2) in (0x0793,0x07d3):  # BCLR / BSET D3,(A3)
            op=self.fetch()
            addr=self.r[11]
            mask=1<<(self.r[3]&7)
            v=self.get(addr,1)
            self.z=not (v&mask)
            self.put(addr,1,v|mask if op==0x07d3 else v&~mask)
            return
        super().step()

def banks(rom,s):
    def art(name):
        return unpack_nem((ROOT/'artnem'/(name+'.nem')).read_bytes(),0)
    def reserved(zone):
        used=set()
        for cue in ('Main','Main2',zone,zone+'2',zone+'Animals','GameOver','Boss',
                    'Signpost','Explode','Warp','TitleCard'):
            a=s['PLC_'+cue]
            for j in range(1+struct.unpack_from('>H',rom,a)[0]):
                src,addr=struct.unpack_from('>IH',rom,a+2+j*6)
                count=struct.unpack_from('>H',rom,src)[0]&32767
                used.update(range(addr//32,addr//32+count))
        if zone=='GHZ':
            used.update(range(0x35c,0x380))
        return used
    for zone,mode in [(0,0),(0,1),(0,2),(1,0),(2,0),(4,0),(5,0)]:
        p=FiveLab(rom,s)
        p.write('stageno',zone)
        if s['CB_TestZone']:p.write('cbTestZoneMode',mode)
        p.execute('CBLoadPass5Art')
        def tiles(index,count):
            return bytes(int(c,16) for c in p.vram[32*index:32*(index+count)].hex())
        if zone not in (0,1):
            check(not p.runs,'other zone overwritten')
            continue
        busy=reserved('LZ' if zone else 'GHZ')
        if mode and s['CB_TestTerrain']:busy.difference_update(range(0x24b,0x33e))
        for index,n in p.runs:
            span=set(range(index,index+n//32))
            check(n%32==0 and not span.intersection(busy),'pattern overlap at $%03X'%index)
            busy.update(span)
        if not zone and s['CB_LogArt']:
            expected=art('Unused - GHZ Log')
            data=bytearray()
            for i in range(8):
                (y,shape,attr,x),=pieces(rom,s,'thashipat',i)
                check(x==-8 and shape in (5,6) and not attr&0xf800,'log shape')
                height=(1+(shape&3))*8
                g=tiles(attr,2*height//8)
                data+=g
                full=[y+r for r in range(height) if all(g[c*height*8+r*8+t]
                      for c in (0,1) for t in range(8))]
                check(full==list(range(-6,6)),'log alignment')
            check(bytes(data)==expected,'44 log tiles in frame order')
        if mode and s['CB_TestTerrain']:
            if s['CB_FlashButtons']:check(tiles(0x26f,12)==art('Switch'),'test switch')
            if s['CB_GatePieces'] or s['CB_HolePieces']:
                xs=tiles(0x27b,56)
                mask=[v!=1 for v in unpack_nem((ROOT/'EnemyX.nem').read_bytes(),0)[:64]]
                check([v!=1 for v in xs]==mask*56,'test X mask')
            ground=(ROOT/'artunc/Test Stage Terrain.bin').read_bytes()
            check(256<=len(ground)<=139*32 and len(ground)%32==0,'terrain dimensions')
            check(p.vram[0x2b3*32:0x2b3*32+len(ground)]==ground,'terrain copy')
            p.execute('CBTestMapSet')
            for j,block in enumerate((1,10)):
                vals=[p.get(s['blockwk']+8*block+2*k,2) for k in range(4)]
                check(vals==[0x42b3+j*4+k for k in range(4)],'ground block references')
        if s['CB_Goggles'] and (zone==1 or mode and s['CB_TestTerrain']):
            data=tiles(0x1c6,24)+tiles(0x2fa,4)+tiles(0x6c0,8) if zone else tiles(0x24b,36)
            check(data==art('Unused - Goggles'),'goggles load')
    print('Pass 5 art loads, protected VRAM, original tile order and terrain verified')

def mappings(rom,s):
    for flag,entry,number,name,frames in (
        ('GatePieces','CBGate',5,'CBGateMap',[
            [(-16,8,0xea,-12),(-8,8,0x10ea,-12),(0,8,0xea,-12),(8,8,0xed,-12)],
            [(-16,8,0xf0,-12),(-8,8,0x10f0,-12),(0,9,0xf3,-12)]]),
        ('HolePieces','CBHole',4,'CBHoleMap',[
            [(-16,10,0x89,-32),(-16,10,0x889,8),(-8,5,0x92,-8),(8,12,0x96,-16)],
            [(-24,15,0x9a,-32),(-24,15,0x89a,0),(8,13,0xaa,-32),(8,13,0x8aa,0)]])):
        if not s['CB_'+flag]:continue
        for i,frame in enumerate(frames):
            check(pieces(rom,s,name,i)==frame,name+' prototype frame')
        for mode in ([0,1,2] if s['CB_TestTerrain'] else [0]):
            p=FiveLab(rom,s)
            if mode:p.write('cbTestZoneMode',mode)
            a=p.r[8]
            for sub in range(2 if number==5 else 3):
                p.r[8]=a
                p.spawn(144,144,number,sub)
                p.execute(entry,('atariridesub','frameoutchk','rideonchk_h'))
                f=p.get(a+26,1)
                base=p.get(a+2,2)
                expected=(0x27b if mode else 0x3e8)-0xea+(0x4000 if sub else 0) if number==5 else (
                    0x428a-0x89 if mode else 0x43e8-(0x9a if sub==2 else 0x89))
                check(f==(sub==(1 if number==5 else 2)) and base==expected,'object frame/base')
                p.r[8]=s['v_player']
                p.r[10]=s['DebugList.GHZ']+2
                idx=next(i for i in range(p.read('DebugList.GHZ',2))
                         if rom[p.r[10]+8*i]==number and rom[p.r[10]+8*i+4]==sub)
                p.write('editno',idx)
                p.execute('Debug_ShowItem')
                check(p.get(p.r[8]+4,4)==(number<<24)+s[name] and p.get(p.r[8]+2,2)==base
                      and p.get(p.r[8]+26,1)==f,'edit preview '+name)
    print('Edge door and FHOLE piece records, object subtypes and debug previews checked')

def goggles(rom,s):
    p=FiveLab(rom,s)
    obj=s['v_player']
    p.r[8]=obj
    p.spawn(160,112,1)
    p.put(obj+4,4,s['playpat'])
    p.put(obj+2,2,0x780)
    p.put(obj+25,1,24)
    def render(i,flags):
        p.r[8]=obj
        p.put(obj+26,1,i)
        p.put(obj+1,1,4+flags)
        p.execute('actionsub')
        p.execute('patset')
        start=s['sprbuf']&65535
        return list(struct.iter_unpack('>HBBHH',p.ram[start:start+p.read('linkdata')*8]))
    p.write('stageno',1)
    p.r[0]=8
    p.execute('Pow_ChkGoggles',('plairset','soundset'))
    check(p.read('plpower_a') and s['plairset'] in p.calls,'aqualung activation')
    # Check every player pose with both flips, including no-face poses.
    count=0
    seen=set()
    check(s['CBLensEnd']-s['CBLens']==88*5,'player frame table')
    for i in range(88):
        y,size,rel,x=struct.unpack_from('>bBHb',rom,s['CBLens']+5*i)
        for flags in range(4):
            p.write('plpower_a',0)
            original=render(i,flags)
            p.write('plpower_a',1)
            result=render(i,flags)
            if rel==255:
                check(result==original,'suppressed mask '+str(i))
                continue
            seen.add(rel)
            check(original and len(result)==len(original)+1,'mask count '+str(i))
            base=0x1c6+rel if rel<24 else 0x2fa if rel==24 else 0x6c0+rel-28
            check(result[0]==(240+(-y-16 if flags&2 else y),5,1,base+(flags<<11),
                              288+(-x-16 if flags&1 else x)),'mask flip or tile '+str((i,flags,result[0])))
            check(result[1:]==[(a,b,c+1,d,e) for a,b,c,d,e in original],'changed body '+str(i))
            count+=1
    check(seen==set(range(0,36,4)),'unused goggles')
    p.write('stageno',0)
    check(render(1,0)[0][3]==0x780,'goggles leaked into ordinary GHZ')
    if s['CB_TestTerrain']:
        p.write('cbTestZoneMode',1)
        for i in range(88):
            rel=rom[s['CBLens']+i*5+3]
            if rel!=255:check(render(i,0)[0][3]==0x24b+rel,'test goggles')
    print('All 88 player frames and 4 flips checked,',count,'visible mask poses, all nine lenses')

def effects(rom,s):
    if s['CB_FlashButtons']:
        for zone in (1,2,4,5,0):
            if zone==0 and not s['CB_TestTerrain']:continue
            p=FiveLab(rom,s)
            a=p.r[8]
            p.spawn(128,112,s['switch2_act'],3)
            p.write('stageno',zone)
            if zone==0:p.write('cbTestZoneMode',1)
            p.execute('switch2',('actionsub',))
            blink=zone in (0,4,5)
            check(p.get(a+40,1)==(35 if blink else 3),'button scope')
            base=p.get(a+2,2)
            check(base==(0x273 if not zone else 0x4513 if zone==2 else 0x513),'button bank')
            for tick in range(40):
                held=16<=tick<28
                p.put(a+1,1,0x84)
                p.put(a+s['obSolid'],1,int(held))
                p.execute('But_Pressed',('atariridesub','soundset','actionsub'))
                f=p.get(a+26,1)
                check(f==int(held)+(2 if blink and tick//8%2==0 else 0),'8 tick toggle')
                check(p.get(s['switchflag']+3,1)==int(held),'button channel changed')
                tiles=[(base+q[2])&2047 for q in pieces(rom,s,'switch2pat',f)]
                offset=4 if held else -4 if f==2 else 0
                check(tiles==[(base&2047)+offset]*2,'pressed or flashing image')
    if s['CB_ShortStars']:
        p=FiveLab(rom,s)
        a=p.r[8]
        p.write('plpower_m',1)
        for i in range(64):
            p.put(s['playposiwk']+4*i,4,(i<<16)+i+256)
        for star in range(4):
            p.spawn(0,0,0x38)
            p.put(a+s['mstno'],1,star+1)
            for tick in range(16):
                p.write('plposiwkadr',tick*4,2)
                p.execute('Shi_Stars',('patchg','actionsub'))
                k=(tick-1-4*star-tick%4)&63
                check(p.get(a+8,2)==k and p.get(a+12,2)==k+256,'short trail sampling')
    if s['CB_TestTerrain']:
        for sub,flag in [(5,'CB_ShortStars'),(8,'CB_Goggles')]:
            if not s[flag]:continue
            p=FiveLab(rom,s)
            p.write('cbTestZoneMode',1)
            p.spawn(0x740,0x170,0x25,sub)
            p.execute('Mon_Main',stop=('Mon_Solid',))
            check(p.get(p.r[8]+s['mstno'],1)==sub,'fixed test monitor')
    print('Button bank selection, switch channel, blink timing, stars and test monitors checked')

def test_pass5(rom,s):
    if 'CBLoadPass5Art' in s:banks(rom,s)
    mappings(rom,s)
    if s['CB_Goggles']:goggles(rom,s)
    effects(rom,s)

if __name__=='__main__':
    from verify_restoration import symbols
    test_pass5((ROOT/'s1built.bin').read_bytes(),symbols())
