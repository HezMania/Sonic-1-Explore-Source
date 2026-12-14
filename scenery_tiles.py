"""Pack the supplied KUMO1 and IWA sprites for the Genesis, without resampling.
Run with python -B scenery_tiles.py. Use --write to refresh the test bank.
The Windows bitmap reader is read-only. Color lookup and tile order are exact.
"""
import hashlib, itertools, struct, subprocess, sys
from pathlib import Path

ROOT=Path(__file__).resolve().parent
DEST=ROOT/'artnem'/'ACT Scenery.nem'
# X, Y, width, height in 8x8 cells. Empty border cells do not need VRAM.
CLOUD=((0,1,4,3),(4,0,4,4),(8,1,2,3),(1,4,3,1),(4,4,4,2),(8,5,1,1))
ROCK=tuple((x,y,min(4,10-x),4) for y in (0,4) for x in (0,4,8))
INPUTS={'KUMO1':(88,48,3),'IWA':(80,64,2),'YASHI':(80,80,2)}

def originals(rom,s):
    """Read each attachment at native resolution and convert its palette indices."""
    script=r'''
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
foreach ($n in 'KUMO1','IWA','YASHI') {
    $png=[Drawing.Bitmap]::new((Resolve-Path -LiteralPath ($n+'.png')).Path)
    try {
        $hex=[Text.StringBuilder]::new()
        for ($y=0;$y -lt $png.Height;$y++) {
            for ($x=0;$x -lt $png.Width;$x++) {
                [void]$hex.Append($png.GetPixel($x,$y).ToArgb().ToString('X8'))
            }
        }
        "$n $($png.Width) $($png.Height) $hex"
    } finally { $png.Dispose() }
}
'''
    lines=subprocess.check_output(['powershell.exe','-NoProfile','-NonInteractive','-Command',script],
                                  cwd=ROOT,text=True).splitlines()
    out={}
    for line in lines:
        name,w,h,pixels=line.split()
        width,height,bank=INPUTS[name]
        assert (int(w),int(h))==(width,height) and len(pixels)==8*width*height,name
        colors={}
        for i in range(1,16):
            v=struct.unpack_from('>H',rom,s['Pal_GHZ']+32*(bank-1)+2*i)[0]
            colors[bytes(round(((v>>k)&14)*255/14) for k in (0,4,8))]=i
        def index(argb):
            if argb[0]==0:return 0
            if argb[0]!=255 or argb[1:] not in colors:
                raise ValueError(f'{name}: {argb.hex()} not in palette {bank}')
            return colors[argb[1:]]
        out[name]=bytes(index(argb) for argb, in struct.iter_unpack('4s',bytes.fromhex(pixels)))
    assert set(out)==set(INPUTS)
    return out

def encode(pixels,name,rects):
    width,height,_=INPUTS[name]
    seen=set()
    result=bytearray()
    for x,y,w,h in rects:
        for u in range(x,x+w):
            for v in range(y,y+h):
                assert (u,v) not in seen and 0<=u<width//8 and 0<=v<height//8
                seen.add((u,v))
                for row in range(8):
                    pos=(v*8+row)*width+u*8
                    result.extend((pixels[i]<<4)|pixels[i+1] for i in range(pos,pos+8,2))
    assert all(not c or ((i%width)//8,i//width//8) in seen for i,c in enumerate(pixels)),name+' cropped'
    return bytes(result)

def nemesis(data):
    # Nemesis inline runs use a six-bit escape, a three-bit count and a nibble.
    assert len(data)%32==0
    packets=[]
    for nibble,group in itertools.groupby(data.hex()):
        count=sum(1 for _ in group)
        while count:
            n=min(count,8)
            packets.append(f'111111{n-1:03b}{int(nibble,16):04b}')
            count-=n
    bits=''.join(packets)
    bits+='0'*(-len(bits)%8)
    return struct.pack('>HB',len(data)//32,255)+int(bits,2).to_bytes(len(bits)//8,'big')+bytes(2)

def bank(original):
    cloud=encode(original['KUMO1'],'KUMO1',CLOUD)
    rock=encode(original['IWA'],'IWA',ROCK)
    assert len(cloud)==46*32 and len(rock)==80*32
    return nemesis(cloud+rock)

if __name__=='__main__':
    from verify_restoration import symbols
    src=originals((ROOT/'s1built.bin').read_bytes(),symbols())
    data=bank(src)
    if sys.argv[1:]==['--write']:
        DEST.write_bytes(data)
    elif sys.argv[1:]:
        raise SystemExit('Expected no arguments or --write')
    assert data==DEST.read_bytes(),'Run scenery_tiles.py --write to rebuild the scenery bank'
    print('ACT scenery bank, 126 tiles, SHA-256',hashlib.sha256(data).hexdigest())
