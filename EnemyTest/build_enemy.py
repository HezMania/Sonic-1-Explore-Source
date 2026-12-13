"""Build a standalone ENEMY.ASM test in a disposable copy of Sonic 1 Explore."""
from pathlib import Path
import hashlib, itertools, json, re, runpy, shutil, struct, subprocess, sys, tempfile
from struct import unpack_from, pack

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SOURCES = ('_anim','_maps','artkos','artnem','artunc','build_tools','CodeBook notes',
           'collide','demodata','levels','map16','map256','misc','objpos',
           'palette','sound','sslayout','startpos','tilemaps')
# Test coordinates only. These are additional to the existing restored boulder.
ADD = [(0xf0,0x378,2,0),(0x19c,0x370,3,0),(0x1d4,0x370,3,1),(0x1fc,0x370,3,2)]
COLORS = (6, 5, 15, 12, 10, 6)
def check(ok, message):
    if not ok:
        raise RuntimeError(message)

def tile_mask():
    # Read the user's PNG with the Windows bitmap decoder. Preserve its mask.
    ps = r"""
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$img=[System.Drawing.Bitmap]::new((Resolve-Path -LiteralPath 'placeholderX.png').Path)
try {
 if($img.Width -ne 8 -or $img.Height -ne 8){throw 'Expected an 8x8 tile'}
 $out=foreach($y in 0..7){foreach($x in 0..7){
    $c=$img.GetPixel($x,$y)
    if($c.A -ne 255){throw 'Expected opaque placeholderX.png'}
    if($c.G -gt $c.R -and $c.G -gt $c.B){1}
    elseif(($c.R+$c.G+$c.B) -eq 0){0}
    else{throw 'Expected the black and green source tile'}
 }}
 [Console]::Write($out -join '')
} finally {$img.Dispose()}
"""
    mask=subprocess.check_output([shutil.which('pwsh') or 'powershell.exe','-NoProfile','-NonInteractive',
                                  '-Command',ps],cwd=ROOT,text=True).strip()
    check(len(mask)==64 and set(mask)==set('01'),'Could not read placeholderX.png')
    return mask

def nemesis(mask, colors=COLORS):
    # Direct Nemesis run packets. An empty code table forces the inline path.
    bits=[]
    for color in colors:
        for _ in range(4):
            for value, group in itertools.groupby(mask):
                count=len(list(group))
                while count:
                    n=min(8,count)
                    bits.append('111111'+format(n-1,'03b')+format(color if value=='1' else 1,'04b'))
                    count-=n
    stream=''.join(bits)
    stream+='0'*(-len(stream)%8)
    return pack('>HB',4*len(colors),255)+int(stream,2).to_bytes(len(stream)//8,'big')+bytes(2)

def replace(path, pattern, value):
    raw=path.read_bytes()
    new,n=re.subn(pattern.encode('ascii'),lambda m:value.encode('ascii'),raw,flags=re.M)
    check(n==1,'Expected one integration point in '+path.name+', got '+str(n))
    path.write_bytes(new)

def stage(work,mask):
    for p in ROOT.iterdir():
        if p.is_file() and (p.suffix.lower() in ('.asm','.lib') or p.name in ('build.lua','verify_restoration.py')):
            shutil.copyfile(p,work/p.name)
    for name in SOURCES:
        shutil.copytree(ROOT/name,work/name)
    shutil.copyfile(HERE/'ENEMY.ASM',work/'ENEMY.ASM')
    (work/'EnemyX.nem').write_bytes(nemesis(mask))
    # Keep the original isolated test, including its fixed dispatch and layout.
    replace(work/'sonic.asm',r'^Pass3 = 1&CodeBook','Pass3 = 0&CodeBook')
    # Only the private copy receives hooks. The normal build stays independent.
    for slot,target in [(2,'enemy00'),(3,'enemy01')]:
        replace(work/'ACTION.ASM',rf'^ptr_Obj0{slot}:\s+dc\.l\s+speedset\b',
                f'ptr_Obj0{slot}:\t\tdc.l {target}')
    replace(work/'HEGBNK.ASM',r'^EndOfRom:', '\tinclude "ENEMY.ASM"\nEndOfRom:')
    replace(work/'DEVTBL.ASM',r'^PLC_GHZ2end:', '\t\tplcm EnemyXcg,$3E8\nPLC_GHZ2end:')
    entries=['\t\tdbug enemypat,act01_act,0,0,$03E8']
    entries.extend(f'\t\tdbug enemypat2,act02_act,{i},{i},$23E8' for i in range(3))
    replace(work/'EDIT.ASM',r'^\.GHZend:', '\n'.join(entries)+'\n.GHZend:')
    records=sorted(ADD+[(0x1b0,0x398,0x19,0)])
    lua=', '.join('{'+','.join(hex(n) for n in obj)+'}' for obj in records)
    replace(work/'build_tools/lua/codebook.lua',r'overlay\("ghz1", \{\{0x01B0, 0x0398, 0x19, 0\}\}\)',
            'overlay("ghz1", {'+lua+'})')

def validate(work,mask):
    verify=runpy.run_path(str(work/'verify_restoration.py'))
    s=verify['symbols']()
    rom=(work/'s1built.bin').read_bytes()
    check(s['Revision']==1 and s['CodeBook']==1 and s['CB_ProtoSpawns'] and s['CB_RollingBall'],
          'Requires the REV01 restoration with its GHZ1 boulder.')
    check(len(rom)==s['EndOfRom'] and rom[0x100:0x104]==b'SEGA','ROM size or header')
    check(unpack_from('>II',rom,0x1a0)==(0,len(rom)-1),'end address')
    chk=sum(v for v, in struct.iter_unpack('>H',rom[512:]))&65535
    check(unpack_from('>H',rom,0x18e)[0]==chk,'ROM checksum')
    verify['check_names'](s)
    verify['check_prototype'](s,rom)
    for i,target in [(2,'enemy00'),(3,'enemy01')]:
        check(unpack_from('>I',rom,s['Obj_Index']+(i-1)*4)[0]==s[target],target+' dispatch')
    # The four new records must be additional to the complete existing restoration.
    a,b=s['ObjPos_GHZ1'],s['ObjPos_GHZ2']
    rec=[rom[i:i+6] for i in range(a,b,6)]
    for row in ADD:
        entry=pack('>HHBB',*row)
        check(rec.count(entry)==1,'Missing or duplicate '+entry.hex())
        idx=rec.index(entry)
        check((idx==0 or rec[idx-1][:2]<=entry[:2]) and entry[:2]<=rec[idx+1][:2],'order')
        rec.remove(entry)
    original=bytearray(rom)
    original[a:a+len(rec)*6]=b''.join(rec)
    verify['check_layouts'](s,bytes(original))
    for key,address in s.items():
        if key.startswith('ObjPos_') and 'pf' not in key and key!='ObjPos_Null':
            while rom[address:address+2]!=b'\xff\xff':
                if rom[address+4]&0x7f in (2,3):
                    check(key=='ObjPos_GHZ1' and unpack_from('>HHBB',rom,address) in ADD,'shared object slot')
                address+=6
    check(rom[s['EnemyXcg']:s['EnemyXcg']+len(nemesis(mask))]==nemesis(mask),'placeholder stream')
    seen=0
    for seq in ('Main','Main2','GHZ','GHZ2','GameOver','Boss','Signpost','Explode','GHZAnimals','Warp','TitleCard'):
        addr=s['PLC_'+seq]
        for j in range(unpack_from('>H',rom,addr)[0]+1):
            pic,offset=unpack_from('>IH',rom,addr+2+j*6)
            start=offset//32
            count=unpack_from('>H',rom,pic)[0]&0x7fff
            if pic==s['EnemyXcg']:
                check(seq=='GHZ2' and start==0x3e8 and count==24,'PLC')
                seen+=1
            else:
                check(start>=0x400 or start+count<=0x3e8,'overlap in '+seq)
    check(seen==1,'missing GHZ load')
    for name,sizes in [('enemypat',[(40,40)]*5),('enemypat2',[(48,48),(48,32),(8,8)])]:
        a=s[name]
        for i,(width,height) in enumerate(sizes):
            f=a+unpack_from('>h',rom,a+2*i)[0]
            points=set()
            for j in range(rom[f]):
                y,shape,tile,x=unpack_from('>bBHb',rom,f+1+j*5)
                w,h=(shape>>2)+1,(shape&3)+1
                base=4*i if name=='enemypat' else 20
                check(tile==base and tile+w*h<=base+4,'tile range')
                for u in range(w):
                    for v in range(h):
                        pt=x+8*u,y+8*v
                        check(pt not in points,'overlap')
                        points.add(pt)
            top=-26 if name=='enemypat' else -height//2
            check(points=={(x,y) for x in range(-width//2,width//2,8) for y in range(top,top+height,8)},'frame bounds')
    a=s['enemychg']
    for i,script in enumerate(([7,0,1,1,0,2,2,255],[7,3,255],[7,4,255])):
        pos=a+unpack_from('>h',rom,a+i*2)[0]
        check(rom[pos:pos+len(script)]==bytes(script),'animation '+str(i))
    print('Both dispatch slots, 4 extra records, 8 placeholder frames, 3 scripts and GHZ VRAM verified.')
    print(f'{len(rom)} bytes, checksum {chk:04X}, SHA256 {hashlib.sha256(rom).hexdigest()}')
    return rom,s

def main():
    mask=tile_mask()
    work=Path(tempfile.mkdtemp(prefix='stage-',dir=HERE)).resolve()
    check(work.parent==HERE and work.name.startswith('stage-'),'unsafe staging directory')
    try:
        stage(work,mask)
        result=subprocess.run([str(work/'build_tools/Lua/lua.exe'),'build.lua'],cwd=work,
                              stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=90)
        if result.returncode or not (work/'s1built.bin').is_file():
            print(result.stdout.decode('utf-8',errors='replace')[-2500:])
            for log in work.glob('*.log'):
                print(log.read_text(errors='replace')[:2200])
            raise SystemExit('Isolated build failed')
        rom,s=validate(work,mask)
        names=('enemy00','emy00_0','emy00_1','emy00_2','emy00_3','enemy01','enemy_dirchk',
               'enemy_patchg','enemy_levermove','enemychg','enemypat','enemypat2','EnemyXcg','EnemyXend',
               'frameout','frameoutchk','speedset','fcol','scdchk','Sonic_Angle','sinset','dirstk',
               'playerwk','scralim_down','ObjPos_GHZ1','ObjPos_GHZ2','Pal_Sonic','Pal_GHZ')
        labels={k:s[k] for k in names}
        (HERE/'s1enemy.bin').write_bytes(rom)
        (HERE/'symbols.json').write_text(json.dumps(labels,indent=2)+'\n',encoding='ascii')
    finally:
        if work.parent==HERE and work.name.startswith('stage-') and work.resolve()==work:
            shutil.rmtree(work)

if __name__=='__main__':
    main()
