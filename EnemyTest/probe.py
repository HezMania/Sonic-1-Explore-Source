"""Narrow 68000 routine test for the ENEMY.ASM ROM. No console or VDP emulation.
Runs only instructions reached by these tests. Unknown opcodes fail closed.
"""
from pathlib import Path
import json, struct
from build_enemy import HERE, ROOT, check, tile_mask, COLORS

def signed(v,n):
    sign=1<<(8*n-1)
    return ((v & (2*sign-1))^sign)-sign

def unpack_kos(buf):
    out=bytearray()
    cursor=0
    def read():
        nonlocal cursor
        b=buf[cursor]
        cursor+=1
        return b
    desc=read()+256*read()
    left=16
    def bit():
        nonlocal left,desc
        value=desc&1
        desc>>=1
        left-=1
        if not left:
            desc=read()+256*read()
            left=16
        return value
    while True:
        if bit():
            out.append(read())
            continue
        if bit():
            lo=read()
            hi=read()
            ptr=(lo|((hi&0xf8)<<5))-8192
            n=hi&7
            if not n:
                n=read()
                if n==0:
                    return out
                if n==1:
                    continue
                n+=1
            else:
                n+=2
        else:
            n=bit()*2+bit()+2
            ptr=read()-256
        for _ in range(n):
            out.append(out[ptr])

class Probe:
    def __init__(self,rom,s):
        self.rom,self.s=rom,s
        self.ram=bytearray(65536)
        self.r=[0]*16
        self.r[8]=0xffffd800
        self.r[15]=0xfffff300
        self.r[7]=93
        self.c=self.z=self.n=self.v=False
        def resource(path):
            data=(ROOT/path).read_bytes()
            check(rom.find(data)>=0,'ROM input '+path)
            return data
        chunks=unpack_kos(resource('map256/GHZ.kos'))
        check(len(chunks)<=0xa400 and len(chunks)%512==0,'GHZ chunks')
        self.ram[:len(chunks)]=chunks
        level=resource('levels/ghz1.bin')
        w,h=level[0]+1,level[1]+1
        for y in range(h):
            self.ram[0xa400+128*y:0xa400+128*y+w]=level[2+w*y:2+w*(y+1)]
        self.put(0xfffff796,4,rom.index(resource('collide/GHZ.bin')))
        self.put(s['scralim_down'],2,0x500)
        self.put(s['dirstk'],4,0x18549823)
        self.put(s['playerwk']+8,2,0x50)
        self.calls=set()

    def get(self,a,n):
        if a<0:
            return self.r[~a]&((1<<(8*n))-1)
        a&=0xffffff
        if a>=0xff0000:
            b=self.ram
            a&=65535
        else:
            b=self.rom
        if a+n>len(b) or (n>1 and a&1):
            raise ValueError(('read',hex(a),n))
        return int.from_bytes(b[a:a+n],'big')

    def put(self,a,n,v):
        mask=(1<<(8*n))-1
        v&=mask
        if a<0:
            self.r[~a]=(self.r[~a]&~mask)|v
        else:
            if (a&0xffffff)<0xff0000 or (n>1 and a&1):
                raise ValueError(('write',hex(a),n))
            self.ram[a&65535:(a&65535)+n]=v.to_bytes(n,'big')

    def fetch(self,n=2):
        a=self.pc
        self.pc+=n
        return self.get(a,n)

    def ea(self,mode,i,n):
        base=self.r[8+i]
        if mode<2:
            return ~(mode*8+i)
        if mode==2:
            return base
        if mode==3:
            self.r[8+i]+=n
            return base
        if mode==4:
            self.r[8+i]-=n
            return base-n
        if mode==5:
            return (base+signed(self.fetch(),2))&0xffffffff
        if mode==6 or (mode,i)==(7,3):
            b=self.pc if mode==7 else base
            ex=self.fetch()
            return (b+signed(ex,1)+signed(self.r[ex>>12],2))&0xffffffff
        if (mode,i)==(7,0):
            return signed(self.fetch(),2)&0xffffffff
        if (mode,i)==(7,1):
            return self.fetch(4)
        if (mode,i)==(7,2):
            return self.pc+signed(self.fetch(),2)
        if (mode,i)==(7,4):
            self.pc+=max(n,2)
            return self.pc-n
        raise ValueError(('ea',mode,i))

    def flags(self,v,n):
        self.c=self.v=False
        self.z=signed(v,n)==0
        self.n=signed(v,n)<0
        return v

    def arith(self,x,y,n,sub):
        out=self.flags(x-y if sub else x+y,n)
        wide=signed(x,n)+(-1 if sub else 1)*signed(y,n)
        self.v=wide!=signed(wide,n)
        self.c=out<0 or out>=(1<<(8*n))
        return out

    def step(self):
        pc=self.pc
        op=self.fetch()
        hi=op>>12
        a,m,d=(op>>9)&7,(op>>3)&7,op&7
        mid=(op>>6)&7
        size=[1,2,4,None][mid&3]
        if hi in (1,2,3):                 # MOVE, MOVEA
            n=[0,1,4,2][hi]
            v=self.get(self.ea(m,d,n),n)
            if mid==1:
                self.r[8+a]=signed(v,n)&0xffffffff
            else:
                self.put(self.ea(mid,a,n),n,self.flags(v,n))
        elif hi==6:
            cc=(op>>8)&15
            at=self.pc
            off=signed(op,1) if op&255 else signed(self.fetch(),2)
            if cc==1:
                self.put(self.ea(4,7,4),4,self.pc)
            if (True,True,not self.c and not self.z,self.c or self.z,not self.c,self.c,
                not self.z,self.z,not self.v,self.v,not self.n,self.n,self.n==self.v,
                self.n!=self.v,not self.z and self.n==self.v,self.z or self.n!=self.v)[cc]:
                self.pc=at+off
        elif hi==7:
            self.r[a]=self.flags(signed(op,1)&0xffffffff,4)
        elif op==0x4e75:
            self.pc=self.get(self.ea(3,7,4),4)
        elif op&0xffc0 in (0x4e80,0x4ec0):
            addr=self.ea(m,d,4)
            if not op&64:
                self.put(self.ea(4,7,4),4,self.pc)
            self.pc=addr
        elif op&0xf1c0==0x41c0:
            self.r[a+8]=self.ea(m,d,4)
        elif op&0xffb8==0x4880:
            n=4 if op&64 else 2
            self.put(~d,n,self.flags(signed(self.r[d],n//2),n))
        elif op&0xff00 in (0x4200,0x4400,0x4600,0x4a00):
            dest=self.ea(m,d,size)
            x=self.get(dest,size)
            if op>>8==0x4a:
                self.flags(x,size)
            else:
                self.put(dest,size,self.flags({0x42:0,0x44:-x,0x46:~x}[op>>8],size))
        elif hi==0 and (op>>8==8 or op==0x0b04):
            i=self.r[a] if op&256 else self.fetch()
            n=4 if m==0 else 1
            dest=self.ea(m,d,n)
            x=self.get(dest,n)
            self.z=not (x&(1<<i))
            if mid in (2,3):
                self.put(dest,n,x&~(1<<i) if mid==2 else x|(1<<i))
        elif hi==0 or hi==5:
            y=(a or 8) if hi==5 else self.get(self.ea(7,4,size),size)
            dest=self.ea(m,d,size)
            x=self.get(dest,size)
            if op>>8==2:
                value=self.flags(x&y,size)
            else:
                value=self.arith(x,y,size,bool(op&256) if hi==5 else (op>>8 in (4,12)))
            if op>>8!=12:
                self.put(dest,size,value)
        elif hi==13 and mid==3:
            self.r[8+a]=(self.r[8+a]+signed(self.get(self.ea(m,d,2),2),2))&0xffffffff
        elif hi in (8,9,11,13):
            src,dest=self.ea(m,d,size),~a
            if mid&4:
                src,dest=dest,src
            x,y=self.get(dest,size),self.get(src,size)
            if hi==11 and mid&4:
                v=self.flags(x^y,size)
            elif hi==8:
                v=self.flags(x|y,size)
            else:
                v=self.arith(x,y,size,hi!=13)
            if hi!=11 or mid&4:
                self.put(dest,size,v)
        elif hi==14:
            n=a or 8
            x=self.get(~d,size)
            if op==0xee59:                 # ROR.W #7,D1
                v=(x>>7)|(x<<9)
            elif op&256:
                v=x<<n
            else:
                v=(x if op&8 else signed(x,size))>>n
            self.put(~d,size,self.flags(v,size))
        elif op&0xf1c0==0xc1c0:
            v=signed(self.r[a],2)*signed(self.get(self.ea(m,d,2),2),2)
            self.put(~a,4,self.flags(v,4))
        else:
            raise ValueError(('opcode',hex(pc),hex(op)))

    def run(self,key):
        self.pc=self.s[key]
        self.put(self.ea(4,7,4),4,0xffffff)
        for _ in range(2500):
            self.calls.add(self.pc)
            if self.pc in (self.s['frameoutchk'],self.s['frameout']):
                self.pc=self.get(self.ea(3,7,4),4)
            if self.pc==0xffffff:
                check(self.r[7]==93 and self.r[15]==0xfffff300 and self.r[8]==0xffffd800,'object ABI')
                check(self.get(self.s['dirstk'],4)==0x18549823,'floor scratch')
                return
            self.step()
        raise RuntimeError('routine timeout')

    def spawn(self,x,y,id=2,sub=0):
        a=self.r[8]
        for i in range(0,64,4):
            self.put(a+i,4,0)
        self.put(a,1,id)
        self.put(a+8,2,x)
        self.put(a+12,2,y)
        self.put(a+40,1,sub)

    def sample(self):
        a=self.r[8]
        return tuple(signed(self.get(a+i,2),2) for i in (8,12,16,18))+tuple(
            self.get(a+i,1) for i in (37,26,31,34,1))

def read_patterns(rom,s):
    """Decode this test stream independently, then compare every 8x8 cell to the supplied X."""
    src=rom[s['EnemyXcg']:s['EnemyXend']]
    check(src[:3]==b'\0\x18\xff','inline packet header')
    bits=''.join(f'{v:08b}' for v in src[3:])
    pixels=[]
    for pos in range(0,len(bits),13):
        if len(pixels)==24*64:
            break
        check(bits[pos:pos+6]=='111111','expected inline run')
        pixels.extend([int(bits[pos+9:pos+13],2)]*(1+int(bits[pos+6:pos+9],2)))
    mask=tile_mask()
    check(len(pixels)==24*64,'tile length')
    for j in range(24):
        values=pixels[64*j:64*(j+1)]
        check(values==[COLORS[j//4] if v=='1' else 1 for v in mask],'tile mask or palette')
    return pixels

def collect(rom,s):
    from build_enemy import ADD
    p=Probe(rom,s)
    x,y,_,_=ADD[0]
    traces=[]
    for px in (80,290):
        p.spawn(x,y)
        p.put(s['playerwk']+8,2,px)
        result=[]
        for i in range(471):
            p.run('enemy00')
            result.append(p.sample())
            check(p.get(p.r[8]+32,2)==1,'collision properties')
        check(result[0][4:7]==(4,4,95),'initial fall')
        check(result[20][:5]==(240,945,0,0,0),'landing')
        check([a[5] for a in result[20:116]]==[i for i in [0,1,1,0,2,2]*2 for _ in range(8)],'idle loop')
        check(result[116][2:6]==((-512 if px<x else 512),-1536,2,3),'first hop')
        check(result[144][4:6]==(4,4),'apex')
        check(result[170][4:6]==(0,0),'second landing')
        for i,a in enumerate(result):
            if a[3]==-1536:
                check(a[2]==(512 if px>a[0] else -512),'face and launch')
                check((a[8]&1)==int(px>a[0]),'flip')
                check(all(k[4]==0 for k in result[i-96:i]) and result[i-97][4]==4,'wait length')
            if a[4]:
                check(a[5]==(3 if a[4]==2 else 4),'air animation')
        traces.append(result)
    check(all(s[k] in p.calls for k in ('speedset','fcol','scdchk','Sonic_Angle','enemy_patchg','frameoutchk')),'engine coverage')
    check(s['emy00_3'] not in p.calls and s['frameout'] not in p.calls,'unexpected state or delete')
    for x,y,obj,sub in ADD[1:]:
        p.spawn(x,y,obj,sub)
        p.calls.clear()
        for _ in range(120):
            p.run('enemy01')
            check(p.sample()[:6]==(x,y,0,0,0,sub),'static pose')
        check(s['enemy_patchg'] not in p.calls,'enemy01 animated')
        # Probe the terrain under both ends and the middle of each sample.
        half=[24,24,4][sub]
        for dx in (-half+1,0,half-1):
            p.spawn(x+dx,y)
            for _ in range(40):
                p.run('enemy00')
                if p.sample()[4]==0:
                    break
            check(p.sample()[4]==0 and p.sample()[1]+14 > y+half,'static pose crosses terrain')
    for direction,expected in [(0,(1024,0)),(64,(0,1024)),(128,(-1024,0)),(192,(0,-1024))]:
        p.put(p.r[8]+38,1,direction)
        p.run('enemy_levermove')
        check(p.sample()[2:4]==expected,'levermove')
    # Exercise the three extra commands with synthetic scripts in scratch RAM.
    for code in (254,253,252):
        p.spawn(240,888)
        script=0xffffc000
        for i,v in enumerate((0,2,7,2,code,1)):
            p.put(script+i,1,v)
        p.r[9]=script
        p.put(p.r[8]+27,1,1)
        p.run('enemy_patchg')
        check({254:p.get(p.r[8]+26,1)==2,253:p.get(p.r[8]+28,1)==1,
               252:p.get(p.r[8]+36,1)==2}[code],'animation command')
    return traces

def main():
    import csv
    rom=(HERE/'s1enemy.bin').read_bytes()
    s=json.loads((HERE/'symbols.json').read_text())
    pixels=read_patterns(rom,s)
    traces=collect(rom,s)
    print('Verified 24 placeholder tiles, 942 hopper updates, 360 static updates, placement clearance, levermove and the four patchg commands.')
    with (HERE/'enemy_trace.csv').open('w',encoding='ascii',newline='') as f:
        out=csv.writer(f)
        out.writerow(['player_x','tick','x','y','vx_8_8','vy_8_8','routine','frame','timer','cddat','actflg'])
        for px,trace in zip([80,290],traces):
            for tick,row in enumerate(trace):
                out.writerow([px,tick,*row])
    return rom,s,pixels,traces

def export_replay(rom,s,pixels,traces):
    import hashlib
    frames=[]
    for key,sizes in [('enemypat',[(40,40)]*5),('enemypat2',[(48,48),(48,32),(8,8)])]:
        a=s[key]
        for i,(w,h) in enumerate(sizes):
            f=a+struct.unpack_from('>h',rom,a+2*i)[0]
            pieces=[]
            for j in range(rom[f]):
                y,shape,t,x=struct.unpack_from('>bBHb',rom,f+1+j*5)
                pieces.append([x+w//2,y+(26 if key=='enemypat' else h//2),1+(shape>>2),1+(shape&3),t])
            frames.append([w,h,pieces])
    def line(name):
        values=struct.unpack_from('>16H',rom,s[name])
        return ['#'+''.join(f'{round((v>>k&14)*255/14):02x}' for k in (0,4,8)) for v in values]
    tiles=[''.join(format(v,'x') for v in pixels[i:i+64]) for i in range(0,len(pixels),64)]
    data=dict(frames=frames,traces=traces,tiles=tiles,palette=[line('Pal_Sonic'),line('Pal_GHZ')],
              hash=hashlib.sha256(rom).hexdigest())
    template=(HERE/'replay.in').read_text(encoding='utf-8')
    check(template.count('@@DATA@@')==1,'template')
    (HERE/'EnemyTrace.html').write_text(template.replace('@@DATA@@',json.dumps(data,separators=(',',':'))),encoding='utf-8')

if __name__=='__main__':
    export_replay(*main())
