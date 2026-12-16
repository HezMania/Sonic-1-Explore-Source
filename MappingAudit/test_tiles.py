"""Generate a self-contained Test Stage VRAM inspector from the built ROM."""
from pathlib import Path
import hashlib, json, struct, sys
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
sys.path.insert(0,str(ROOT))
from verify_restoration import symbols
from pass5_probe import FiveLab, pieces

def snapshot():
    s=symbols()
    if not all(s.get('CB_'+name) for name in ('TestTerrain','LogArt','GatePieces','HolePieces','Goggles','FlashButtons')):
        raise SystemExit('Open the default Pass 5 build to refresh the tile viewer.')
    rom=(ROOT/'s1built.bin').read_bytes()
    assert len(rom)==s['EndOfRom']
    p=FiveLab(rom,s)
    p.write('cbTestZoneMode',1)
    p.execute('CBLoadPass5Art')
    first,last=0x24b,0x33e
    used={j for start,n in p.runs for j in range(start,start+n//32) if first<=j<last}
    n=(s['CBTerrainEnd']-s['CBTerrain'])//32
    assert used==set(range(first,0x2b3+n))
    def color(i):
        k=(s['Pal_Sonic'] if i<16 else s['Pal_GHZ']-32)+i*2
        c=struct.unpack_from('>H',rom,k)[0]
        return '#'+''.join('%02x'%round((c>>j&14)*255/14) for j in (0,4,8))
    bank={i:p.vram[i*32:(i+1)*32].hex() for a,size in p.runs for i in range(a,a+size//32)}
    groups=[[first,0x26e,'Goggles',0],[0x26f,0x27a,'Switch',0],
            [0x27b,0x289,'Edge door',0],[0x28a,0x2b2,'FHOLE',2],
            [0x2b3,0x2b3+n-1,'Terrain',2]]
    if n<139:groups.append([0x2b3+n,last-1,'Free',2])
    return dict(groups=groups,tiles=bank,colors=[color(i) for i in range(64)],
                frames={k:[pieces(rom,s,k,i) for i in range(count)]
                        for k,count in [('CBGateMap',2),('CBHoleMap',2),('thashipat',8),('switch2pat',4)]},
                checksum=rom[398:400].hex().upper(),sha=hashlib.sha256(rom).hexdigest())
if __name__=='__main__':
    data=snapshot()
    template=(HERE/'test_tiles.in').read_text(encoding='utf8')
    assert template.count('@@DATA@@')==1
    (HERE/'TestStageTiles.html').write_bytes(template.replace('@@DATA@@',json.dumps(data,separators=(',',':'))).encode())
    print('TestStageTiles.html   '+data['sha'])
