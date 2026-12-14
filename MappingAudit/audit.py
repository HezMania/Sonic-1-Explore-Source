"""Decode sprite tables in the Explore restoration. Run python -B MappingAudit/audit.py.
Reads the current build, the symbol listing, _maps and placeholderX.png. No ROM writes.
"""
from pathlib import Path
from collections import Counter
from struct import unpack_from
from hashlib import sha256
import base64, csv, json, re, runpy

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
rom = (ROOT / 's1built.bin').read_bytes()
s = runpy.run_path(str(ROOT / 'verify_restoration.py'))['symbols']()
assert s['Revision'] == 1 and s['CB_LavaMarkers'] and s['CB_HogBurst'], 'Build the restored REV01 target first.'

def word(a):
    return unpack_from('>H',rom,a)[0]

if __package__:
    from .romgfx import unpack_nem
else:
    from romgfx import unpack_nem

def nem_data(key):
    out=unpack_nem(rom,s[key])
    return [''.join(format(v,'x') for v in out[i:i+64]) for i in range(0,len(out),64)]

def read_frames(label,names,filename):
    start=s[label]
    frames = []
    for i,name in enumerate(names):
        addr = start + unpack_from('>h',rom,start+2*i)[0]
        assert 0 <= addr < len(rom)
        pieces = []
        for j in range(rom[addr]):
            y,shape,attr,x = unpack_from('>bBHb',rom,addr+1+j*5)
            assert shape < 16,(label,i,addr)
            pieces.append([x,y,1+(shape>>2),1+(shape&3),attr & 2047,attr>>11])
        frames.append(dict(name=name,addr=addr,p=pieces))
    return dict(file=filename,base=start,frames=frames)

def read_tables():
    tables = {}
    for p in sorted((ROOT/'_maps').glob('*.asm')):
        if p.stem in ('_MapMacros','Sonic - Dynamic Gfx Script','Rings'):
            continue  # macros, DPLC data, and the alternative REV00 include
        src = p.read_text(encoding='utf-8-sig',errors='replace')
        if p.stem == 'Rotating Junction' and not s.get('CB_JunctionCenter'):
            src = re.sub(r'(?ims)^\s*if\s+CB_JunctionCenter\b.*?^\s*endif\b','',src)
        if p.stem == 'Lava Tag':
            src = re.sub(r'(?ims)^\s*else\b.*?^\s*endif\b','',src)
        groups = re.split(r'(?m)^(\w+):\s*mappingsTable\b',src)
        assert len(groups)>1,p.name
        for label,body in zip(groups[1::2],groups[2::2]):
            names = re.findall(r'(?mi)^\s*mappingsTableEntry\.w\s+([^\s;]+)',body)
            assert names and label not in tables
            tables[label]=read_frames(label,names,p.stem)
    if s.get('CB_SceneryArt'):
        label='CBSceneryMap.test' if s['CB_TestZone'] else 'CBSceneryMap'
        tables[label]=read_frames(label,['KUMO1','TREE','BOO','YASHI','IWA'],'PASS3ACT')
    return tables

def loads():
    rows = []
    for key,ptr in s.items():
        if not key.startswith('PLC_') or key.endswith('end') or key in ('PLC_Levels','PLC_Animals'):
            continue
        for j in range(word(ptr)+1):
            data,vram=unpack_from('>IH',rom,ptr+2+6*j)
            assert not (vram % 32)
            rows.append((key[4:],data,vram//32,word(data)&32767))
    return rows

tables = read_tables()
plcs = loads()
def frm(label,i):
    return tables[label]['frames'][i]

def expand(pieces):
    for j,(x,y,w,h,first,flags) in enumerate(pieces):
        for col in range(w):
            for row in range(h):
                dx = w-col-1 if flags&1 else col
                dy = h-row-1 if flags&2 else row
                yield (j,x+8*dx,y+8*dy,(first+col*h+row)&2047,flags)

def tally(pieces):
    return Counter(t for j,x,y,t,f in expand(pieces))

def mapped(name, idx, title, family, status, note, offset=0, art=None):
    frame = frm(name,idx)
    pieces = [[x,y,w,h,(t+offset)&2047,flags] for x,y,w,h,t,flags in frame['p']]
    return dict(title=title,family=family,status=status,note=note,table=name,index=idx,
                addr=frame['addr'],p=pieces,offset=offset,art=art)

fire = nem_data('firecg')
ghz = nem_data('enkeicg')
button = nem_data('switchcg')
spare = (ROOT/'artnem/Unused - Fireball.nem').read_bytes()
assert (len(fire),len(ghz),len(button),unpack_from('>H',spare)[0]&32767)==(44,461,12,3)
assert [ (z,v,n) for z,a,v,n in plcs if a==s['firecg'] ]==[('MZ',0x345,44),('SLZ',0x480,44)]
assert set().union(*(set(tally(f['p'])) for f in tables['Map_Fire_internal']['frames'])) == set(range(44))
assert len(tables['Map_Fire_internal']['frames'])==6
assert all(rom[s[key]:s[key]+p.stat().st_size] == p.read_bytes()
           for key,p in [('enkeicg',ROOT/'artnem/8x8 - GHZ1.nem'),('firecg',ROOT/'artnem/Fireballs.nem')])
assert all([(a,b,w,h,t-5,f) for a,b,w,h,t,f in frm('Map_Plat_Unused_internal',1)['p']][j] == tuple(pc)
           for j,pc in enumerate(frm('Map_Plat_GHZ_internal',1)['p']))
assert s['ArtTile_Button']==0x50f
def source_at(zone,tile):
    return [a for z,a,start,n in plcs if z in (zone,zone+'2') and start <= tile < start+n]
assert source_at('LZ',0x50f)==[s['switchcg'],s['ukuishicg']]
assert all(source_at(z,t)==[s['switchcg']] for z in ('SYZ','SBZ') for t in range(0x50f,0x513))
assert not any(source_at('MZ',t) for t in range(0x50f,0x513))
assert all(source_at('LZ',t)==[s['switchcg']] for t in range(0x510,0x513))
assert len(tables['Map_LTag_internal']['frames'])==3
print(len(tables),'tables,',sum(len(tab['frames']) for tab in tables.values()),'frame entries,',len(plcs),'loads')

# Status and evidence are specific to this build and the locally supplied notes.
items = [
    mapped('Map_Plat_Unused_internal',1,'YUKA_A · Tall column','Early GHZ','ROM · unused',
           'The upper 16 IDs appear twice each. The shaft repeats four times per side and mirrors on the right. The first 16 pixels of shaft overlap the cap. Subtracting five from every ID reproduces the current platform exactly.',art='green'),
    mapped('Map_Plat_Unused_internal',0,'UKISHIMA · Small platform','Early GHZ','ROM · unused',
           'Two 3×4 pieces use $3C–$53 once each. The active 64 px version uses $3B–$4A with a repeated centre. A constant offset cannot restore the old layout.',art='green'),
    mapped('Map_Swi_internal',0,'SWICH · Object $1D','Early GHZ','ROM · unused',
           'Both sides use the same 12 tiles in the same orientation. The code selects level art. Test current art shows misaligned tiles. See the −9 hypothesis for a plausible fit in Green Hill.',art='green'),
]
for j in range(4):
    items.append(dict(title=f'F{j+1} · firesp{j+6}',family='Cut fire',status='Inferred · missing art',
        note='Chapter 30 gives four 16×32 frames and the overall range $2C–$4B. This preview assumes consecutive 2×4 pieces in frame order. Origins and flags are unknown. The six assembled frames end at $2B.',
        table=None,index=j+6,addr=None,offset=0,p=[[0,0,2,4,44+8*j,0]],art=None))
flash=mapped('Map_But_internal',2,'Flash · Button frame 2','Button VRAM','ROM · zone dependent',
    'SYZ and SBZ supply all four tiles. LZ overwrites $50F with the last cork tile. MZ starts at $513 and supplies none of the flash. This optional frame needs subtype bit 5. The normal button is unaffected.',art='button')
# The engine adds sproffset to the whole pattern word. Its carry changes flip bits.
for piece in flash['p']:
    val=((piece[5]<<11)+piece[4]+s['ArtTile_Button']+4)&65535
    piece[4:]=[val&2047,val>>11]
assert flash['p'][0][4:]==[0x50f,0] and flash['p'][1][4:]==[0x50f,1]
items.append(flash)
for i,title in enumerate(('Left','Right','Left fragments','Right fragments')):
    items.append(mapped('Map_Ledge_internal',i,'BREAKE · '+title,'Ledge estimate','Inferred · +9',
        'Chapter 30 describes a nine-tile shift. Applying +9 to this build gives $CA–$CD at the end of the right-facing versions, beyond the stated $C9. Those four IDs also occur in YUKA_A. This is a test of the shift, not a verified original table.',9,'green'))
for i,title in enumerate(('Small platform','Tall column')):
    items.append(mapped('Map_Plat_GHZ_internal',i,'GHZ · '+title,'Current GHZ','Reference',
        'The assembled platform in use. Compare the tile numbers and geometry with the unused version.',art='green'))
for i in range(6):
    items.append(mapped('Map_Fire_internal',i,'Fire · '+frm('Map_Fire_internal',i)['name'].strip('.'),'Fire art','Reference',
        'One of six surviving mappings. Together they account for all 44 tiles of firecg.',art='fire'))
for i in (0,1,2,3):
    items.append(mapped('Map_Ledge_internal',i,'Ledge · '+frm('Map_Ledge_internal',i)['name'].strip('.'),'Current GHZ','Reference',
        'Current ledge mapping. The left and right variants have different bottom and edge pieces.',art='green'))


# The 12 GHZ tiles between the active platform and ledge have the same
# displacement as the adjacent ledge. Check their reuse in the 16x16 blocks.
def ghz_blocks():
    # IO.ASM mapdevr. GHZ.eni encodes all five attribute flags inline.
    src=(ROOT/'map16/GHZ.eni').read_bytes()
    assert rom[s['zone1blk']:s['zone1blk']+len(src)]==src
    bits,flags,inc,literal=unpack_from('>BBHH',src)
    assert flags==31 and bits==10
    stream=''.join(f'{v:08b}' for v in src[6:])
    cursor=0
    def take(n):
        nonlocal cursor
        cursor+=n
        return int(stream[cursor-n:cursor],2)
    def inline():
        return take(5)<<11 | take(bits)
    values=[]
    while True:
        kind=(4+take(2)) if take(1) else take(1)
        count=1+take(4)
        if kind==7:
            if count==16: break
            values.extend(inline() for _ in range(count))
        elif kind==0:
            values.extend(range(inc,inc+count))
            inc+=count
        elif kind==1:
            values.extend([literal]*count)
        else:
            pos=inline()
            values.extend(pos+j*(0,1,-1)[kind-4] for j in range(count))
    assert len(values)%4==0 and len(stream)-cursor<16
    return values
blocks=ghz_blocks()
candidate=mapped('Map_Swi_internal',0,'SWICH · GHZ test −9','Switch hypothesis','Inferred · −9',
    'The old platform ends at $53, the switch uses $54–$5F, and the old ledge starts at $60. The active platform ends at $4A and the ledge starts at $57. Shifting the switch back nine tiles fills the intervening span and draws grass over checkerboard soil. GHZ terrain also uses 10 of its 12 tiles. This is a plausible fit, not proof of the original bank.',-9,'green')
items.append(candidate)
gap=set(tally(candidate['p']))
assert gap==set(range(0x4b,0x57))
assert gap - {v&2047 for v in blocks} == {0x52,0x56}
assert blocks[0x13*4:0x14*4]==[0x404c,0x4050,0x404d,0x4051]
assert max(tally(items[12]['p']))+1==min(gap) and min(tally(items[20]['p']))-1==max(gap)
print(len(blocks)//4,'Green Hill blocks checked, 10/12 switch candidate IDs present')

def bounds(pieces):
    if not pieces: return [0,0,0,0]
    xs,ys,xe,ye=zip(*((x,y,x+8*w,y+8*h) for x,y,w,h,_,_ in pieces))
    return [min(xs),min(ys),max(xe)-min(xs),max(ye)-min(ys)]

assert [len(tally(i['p'])) for i in items[:3]]==[32,24,12]
assert [sum(tally(i['p']).values()) for i in items[:3]]==[160,24,24]
assert [bounds(i['p'])[2:] for i in items[:3]]==[[64,144],[48,32],[32,48]]
assert set().union(*(set(tally(i['p'])) for i in items[3:7]))==set(range(44,76))
assert set().union(*(set(tally(i['p'])) for i in items[8:12])) & set(tally(items[0]['p'])) == set(range(0xca,0xce))

if s.get('CB_JunctionCenter'):
    center=mapped('Map_Jun_internal',17,'MAWARU / Junction center','Scrap Brain','Rebuilt / frame $11',
        'Four mirrored 3 by 3 quadrants use the same nine tiles as the moving opening. '
        'Select a tile to find all four copies. The Code Book gives the size and piece count. '
        'The offsets and flips follow the surviving rotation frames.',art='junction')
    assert bounds(center['p'])==[-24,-24,48,48] and tally(center['p'])==Counter({i:4 for i in range(9)})
    assert all(source_at('SBZ',s['ArtTile_SBZ_Junction']+i)==[s['mawaricg']] for i in range(9))
    items.append(center)

if s.get('CB_SceneryArt'):
    scene='CBSceneryMap.test' if s['CB_TestZone'] else 'CBSceneryMap'
    if s['CB_TestZone']:
        items.append(mapped(scene,0,'KUMO1 / Moving cloud','ACT scenery','Supplied PNG',
            'The Test Stage uses 46 tiles in six pieces. The outer transparent cells are omitted. '
            'The object moves left on scroll Z and wraps after 512 pixels.',art='cloud'))
        items.append(mapped(scene,4,'IWA / Rock','ACT scenery','Supplied PNG',
            'The test rock uses 80 tiles immediately after KUMO1. This is a stationary scenery object.',art='rock'))
    items.append(mapped(scene,3,'YASHI / Palm','ACT scenery','Resident Green Hill tiles',
        'Eight pieces in column order use the existing $00 through $3A patterns. '
        'The one-pixel offset matches YASHI.png. The two final tiles repeat the trunk.',art='green'))

def hx(v,d=2):
    return f'$' + format(v,'0'+str(d)+'X') if v is not None else ''

with (HERE/'placements.csv').open('w',encoding='utf-8-sig',newline='') as stream:
    w=csv.writer(stream)
    w.writerow(['Frame','Status','Table or reference','Reference frame address','Frame index','Piece (1-based)','X px','Y px','Tile','Uses in frame','H','V','Also placed here','ID basis'])
    for item in items:
        cells=list(expand(item['p']))
        reps=tally(item['p'])
        coords=Counter((x,y) for j,x,y,t,f in cells)
        for j,x,y,t,f in cells:
            w.writerow([item['title'],item['status'],item['table'],hx(item['addr'],6),item['index'],j+1,x,y,hx(t),reps[t],
                int(bool(f&1)) if item['table'] else '', int(bool(f&2)) if item['table'] else '',coords[x,y]-1,
                'effective VRAM (SYZ)' if item is flash else 'sequential model, local origin' if not item['table'] else 'reference {:+d}'.format(item['offset']) if item['offset'] else 'map'])
with (HERE/'inventory.csv').open('w',encoding='utf-8-sig',newline='') as stream:
    w=csv.writer(stream)
    w.writerow(['File','Table','Table address','Index','Entry','Frame address','Pieces','X','Y','W px','H px','Tile placements','Distinct relative IDs','IDs used twice or more'])
    for key,tab in tables.items():
        for n,f in enumerate(tab['frames']):
            count=tally(f['p'])
            w.writerow([tab['file']+'.asm',key,hx(tab['base'],6),n,f['name'],hx(f['addr'],6),len(f['p']),*bounds(f['p']),sum(count.values()),len(count),' '.join(hx(t) for t in sorted(count) if count[t]>1)])

def pal(at):
    return ['#'+''.join(f'{round(((word(at+2*i)>>shift)&14)*255/14):02x}' for shift in (0,4,8)) for i in range(16)]
art = { 'green': [0,ghz[:238],pal(s['Pal_GHZ']+32)], 'fire':[0,fire,pal(s['Pal_Sonic'])],
        'button':[0x50f,button,pal(s['Pal_Sonic'])] }
if s.get('CB_JunctionCenter'):
    art['junction']=[0,nem_data('mawaricg')[:9],pal(s['Pal_SBZ1']+32)]
if 'CBSceneryCG' in s:
    scene_tiles=nem_data('CBSceneryCG')
    assert len(scene_tiles)==126
    art['cloud']=[0,scene_tiles[:46],pal(s['Pal_GHZ']+64)]
    art['rock']=[0,scene_tiles[46:],pal(s['Pal_GHZ']+32)]
tile=(ROOT/'placeholderX.png').read_bytes()
assert tile[:8]==b'\x89PNG\r\n\x1a\n' and unpack_from('>II',tile,16)==(8,8)
data=dict(items=items,tables=tables,art=art,hash=sha256(rom).hexdigest(),
          tile=base64.b64encode(tile).decode(),loads=len(plcs))
template=(HERE/'viewer.in').read_text(encoding='utf-8')
assert template.count('@@DATA@@')==1
payload=json.dumps(data,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')
(HERE/'TileExplorer.html').write_text(template.replace('@@DATA@@',payload),encoding='utf-8')
print('ROM SHA-256',data['hash'])
