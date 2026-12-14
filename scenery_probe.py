"""Check the live scenery loader, debug cursor, sprite list and PNG pixels."""
from pathlib import Path
import struct
from MappingAudit.romgfx import unpack_nem
from scenery_tiles import INPUTS, originals, bank
from pass3_probe import Lab, check

def test_scenery(rom,s):
    def word(at):
        return struct.unpack_from('>H',rom,at)[0]
    def cues(label):
        a=s['PLC_'+label]
        return [struct.unpack_from('>IH',rom,a+2+i*6) for i in range(1+word(a))]
    ref=originals(rom,s)
    ghz=cues('GHZ')
    tiles=unpack_nem(rom,s['enkeicg'])
    check(ghz[:2]==[(s['enkeicg'],0),(s['zone1cg'],0x1cd*32)],'GHZ banks')
    check(len(tiles)==0x1cd*64,'GHZ pattern boundary')
    test=s['CB_TestZone']
    if test:
        cues_test=cues('TestScenery')
        check(cues_test==ghz[:1]+[(s['CBSceneryCG'],len(tiles)//2)]+ghz[2:],'test bank substitution')
        check(len(cues_test)+len(cues('Main2'))<16,'initial cue queue')
        data=bank(ref)
        a=s['CBSceneryCG']
        check(rom[a:a+len(data)]==data,'scenery stream vs references')
        extra=unpack_nem(rom,a)
        check(len(extra)==126*64,'scenery bank count')
        tiles+=extra
        for mode in (0,1,2):
            p=Lab(rom,s)
            p.write('cbTestZoneMode',mode)
            p.r[0]=s['plcid_GHZ']
            p.execute('CBChooseScenery',('divdevset',),('loc_37FC',))
            check(p.r[0]==s['plcid_TestScenery' if mode else 'plcid_GHZ'],'load selection')
        rows=list(struct.iter_unpack('>HHBB',rom[s['CBZoneObjects']:s['CBZoneObjectsEnd']]))
        placements={sub:(x,y) for x,y,obj,sub in rows if obj==6 and sub>=128}
        check(set(placements)=={128,131,132},'east start scenery')
    else:
        placements={131:(0xe98,0x158)}
    # Reconstruct visible indexed pixels from the compiled SAT. VDP coordinates
    # include a 128-pixel bias. Use the actual whole-pixel position after motion.
    def verify_sprite(p,obj,name):
        w,h,line=INPUTS[name]
        x=p.get(obj+s['xposi'],2)-p.read('scra_h_posit',2)
        y=p.get(obj+s['yposi'],2)-p.read('scra_v_posit',2)
        if name=='KUMO1':
            x=p.get(obj+s['xposi'],2)-p.read('scrz_h_posit',2)
            y=p.get(obj+s['yposi'],2)-p.read('scrz_v_posit',2)
        check(w//2<=x<=320-w//2 and h//2<=y<=224-h//2,name+' viewport')
        p.execute('patset')
        n=p.read('linkdata')
        check(n==(8 if name=='YASHI' else 6),name+' SAT count')
        canvas=bytearray(w*h)
        for i in range(n):
            a=(s['sprbuf']&65535)+8*i
            sy,d,link,attr,sx=struct.unpack_from('>HBBHH',p.ram,a)
            check(attr>>11==line*4 and link==i+1,name+' palette, flips or link')
            left=sx-128-x+w//2
            top=sy-128-y+h//2
            cols,rows=1+(d>>2),1+(d&3)
            check(0<=left<=w-cols*8 and 0<=top<=h-rows*8,name+' bounds')
            tile=attr&2047
            for col in range(cols):
                for row in range(rows):
                    for dy in range(8):
                        j=64*tile+8*dy
                        out=(top+row*8+dy)*w+left+col*8
                        canvas[out:out+8]=tiles[j:j+8]
                    tile+=1
        check(canvas==ref[name],name+' ROM pixels')
    for mode in ([0,1,2] if test else [0]):
        for sub,name in [(128,'KUMO1'),(131,'YASHI'),(132,'IWA')]:
            p=Lab(rom,s)
            obj=p.r[8]
            if test:p.write('cbTestZoneMode',mode)
            p.write('scra_h_posit',0xe40,2)
            p.write('scra_v_posit',0x10c,2)
            p.write('scrz_h_posit',0x240,2)
            p.write('scrz_v_posit',0x60,2)
            p.spawn(*placements.get(sub,(0xee0,0x140)),6,sub)
            p.execute('CBTestSprite')
            base=p.get(obj+s['sproffset'],2)
            addr=p.get(obj+s['patbase'],4)
            check(p.get(obj+s['patno'],1)==sub-128 and not p.get(obj+s['colino'],1),'scenery frame')
            if mode or sub==131:
                verify_sprite(p,obj,name)
            else:
                check(base==0x23e8 and addr==s['CBSceneryMap'],'normal GHZ fallback')
            # Debug item addresses carry the placed object ID in their high byte.
            p.r[8]=s['v_player']
            p.r[10]=s['DebugList.GHZ']+2
            idx=next(i for i in range(p.read('DebugList.GHZ',2))
                     if rom[p.r[10]+8*i]==6 and rom[p.r[10]+8*i+4]==sub)
            p.write('editno',idx)
            p.execute('Debug_ShowItem')
            check(p.get(p.r[8]+s['patbase'],4)==0x06000000+addr and
                  p.get(p.r[8]+s['sproffset'],2)==base and
                  p.get(p.r[8]+s['patno'],1)==sub-128,'debug preview '+name)
    print('Scenery verified against source pixels, object dispatch and debug previews',
          '(15,744 pixels)' if test else '(palm only)')
