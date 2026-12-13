"""Read-only checks for the bundled REV01 restoration or a stock build.

Run with Python 3.9+ after build.bat. No packages, assembler or emulator needed.
"""
from collections import Counter
from hashlib import md5, sha256
from pathlib import Path
import re
from struct import iter_unpack, unpack_from


ROOT = Path(__file__).resolve().parent
RETAIL = (
    '1bc674be034e43c96b86487ac69d9293',
    '09dadb5071eb35050067a32462e39c5f',
    'c6c15aea60bda10ae11c6bc375296153',
)


def check(ok, message):
    if not ok:
        raise SystemExit('FAILED - ' + message)


def symbols():
    listing = (ROOT / 'sonic.lst').read_text(encoding='utf-8', errors='replace')
    table = listing.rsplit('Symbol Table', 1)[-1]
    fields = re.findall(r'(?m)(?:^|\|) *\*?([\w.]+) :\s*([0-9A-Fa-f]+) [C-]\s*(?=\||$)', table)
    return {name: int(value, 16) & 0xFFFFFFFF for name, value in fields}


def notes(chapter, columns):
    file = next((ROOT / 'CodeBook notes').glob(f'{chapter}_*.wiki'))
    data = file.read_text(encoding='utf-8-sig')
    for row in re.split(r'(?m)^\|-[^\n]*\n', data)[1:]:
        row = re.sub(r'<sup>.+?</sup>|<[^>\n]+>', '', row.split('|}')[0])
        row = re.sub(r'\[\[[^\[|]+\|([^\]]*)\]\]', r'\1', row).replace("''", "")
        cells = [field.strip() for field in re.findall(r'(?m)^\|(?: |$)(.*)', row)]
        if len(cells) == columns:
            yield cells


def check_names(s):
    objects = list(notes(25, 6))
    ram = [r for r in notes(24, 8) if not r[1].startswith('*')]
    check(len(objects) == 140 and len(ram) == 376, 'Appendix table sizes changed')
    for _, value, name, *_ in objects:
        check(s[name.split()[0]] == int(value[1:], 16), name)
    if s['Revision'] == 0:
        ram = [row for row in ram if row[1] != 'extrascore']
    for _, name, _, value, *_ in ram:
        check((s[name.split()[0]] & 0xFFFFFF) == int(value[1:], 16), name)
    print(f'140 object IDs and {len(ram)} active RAM entries verified')
    if s['CodeBook'] or s['Revision'] != 1:
        return
    labels, constants = list(notes(22, 5)), list(notes(22, 3))
    check((len(labels), len(constants)) == (820, 20), 'Appendix B row count')
    for value, label, *_ in labels + constants:
        name = label.split()[0]
        addr = int(value.replace('$', ''), 16) & 0xFFFFFFFF
        check(s.get(name) == addr or any(key.endswith('.' + name) and v == addr
                                       for key, v in s.items()), label)
    print('820 REV01 addresses and 20 constants verified')


def check_layouts(s, rom):
    # This pass compares the *assembled* lists directly to the unmodified
    # SonLVL inputs. It does not trust generated CB_ files as references.
    expected = {}
    if s['CB_ProtoSpawns']:
        if s['CB_RollingBall']:
            expected['GHZ1'] = '01b003981900'
        for flag, entries in (
            ('SwitchDoor', '00c003c01d00 012803b00500'),
            ('EnemyTest', '00f003780200 019c03700300 01d403700301 01fc03700302'),
            ('Diagonal', '02600310180d 032002d0180e'),
            ('FHole', '03a002800401'), ('SpikeBridge', '041002b01708')):
            if s.get('CB_' + flag):
                expected['GHZ1'] = (expected.get('GHZ1', '') + ' ' + entries).strip()
        if s['CB_Splats']:
            expected['MZ1'] = '01c00250cf00'
    if s['CB_CutPlacements']:
        expected.update(GHZ2='1a4002181801 1b3001e81803', LZ1='109882103640',
                        SBZ1='22b802e04b00')
        if s['Revision']:
            expected['LZ3'] = '132004105726 152004e0e000'
        if s['CB_ProtoRingWarp']:
            expected['SBZ2'] = ('1ec00578fd03 1ed80558fd03 1ef00540fd01 '
                                '1f080558fd03 1f200578fd02 1f4005504b00')
    original = added = lists = paths = 0
    for key, addr in s.items():
        if not key.startswith('ObjPos_') or key == 'ObjPos_Null':
            continue
        stage = key[7:]
        name = 'ending' if stage == 'End' else stage.lower()
        path = ROOT / 'objpos' / (name + '.bin')
        jp1 = path.with_name(name + ' (JP1).bin')
        data = (jp1 if s['Revision'] and jp1.exists() else path).read_bytes()
        if 'pf' in name:
            check(rom[addr:addr+len(data)] == data, name + ' path data')
            paths += 1
            continue
        base = [data[i:i+6] for i in range(0, len(data), 6)]
        extra = [bytes.fromhex(x) for x in expected.get(stage, '').split()]
        extra = [x for x in extra if x not in base]
        actual = [rom[addr+6*i:addr+6*i+6] for i in range(len(base)+len(extra))]
        check(actual[-1][:2] == b'\xff\xff', stage + ' terminator')
        check(Counter(actual) == Counter(base + extra), stage + ' record contents')
        check([x for x in actual if x not in extra] == base, stage + ' retail order')
        for item in extra:
            i = actual.index(item)
            check((i == 0 or actual[i-1][:2] <= item[:2]) and item[:2] <= actual[i+1][:2],
                  stage + ' insertion order')
        original += len(base)-1
        added += len(extra)
        lists += 1
    check((lists, paths) == (20, 12), 'missing layouts or paths')
    print(f'{lists} layouts and {paths} paths verified, {original} original + {added} added objects')


def check_prototype(s, rom):
    if not s['CodeBook']:
        return
    flags = [name for name in s if name.startswith('CB_')]
    print(f'{sum(bool(s[k]) for k in flags)}/{len(flags)} restoration switches active')
    for name in ('play02', 'yoganc', 'bakuha', 'play01'):
        offset = s['Obj_Index'] + (s[name + '_act'] - 1) * 4
        check(unpack_from('>I', rom, offset)[0] == s[name], name + ' dispatch')
    if s['CB_TestStages']:
        chapter = next((ROOT / 'CodeBook notes').glob('26_*.wiki')).read_text(encoding='utf-8-sig')
        grids = [g.splitlines() for g in re.findall(r'<pre>([.0-9A-M#\n\r]+)</pre>', chapter)]
        for size, label in ((36, 'CBSS_Early'), (64, 'CBSS_Field')):
            matches = [g for g in grids if len(g) == size and all(len(row) == size for row in g)]
            check(len(matches) == 1, f'Appendix F {size}x{size} source')
            cells = bytes(0 if v == '.' else 1 if v == '#' else int(v, 36)
                          for row in matches[0] for v in row)
            start, end = s[label], s[label + 'End']
            check(start % 2 == 0 and end <= len(rom) and rom[start:end] == cells,
                  f'{size}x{size} stage data')
            check(max(cells) <= 36, 'test stage must contain only walls and air')
        pointers = unpack_from('>6I', rom, s['SS_LayoutIndex'])
        check(pointers == tuple(s[f'rotmaptbl{i}'] for i in range(6)), 'standard SS pointers')
        print('Both prototype layouts match all 5,392 source cells. Six original pointers verified.')
    if s['CB_SlideSpeeds']:
        off = s['mizuflagtbl']
        check(unpack_from('>7b', rom, off) == (6, -7, 6, -6, -7, -8, 7), 'slide speeds')

    def pieces(mapping, index):
        addr = s[mapping]
        frame = addr + unpack_from('>H', rom, addr + index * 2)[0]
        return [unpack_from('>bBHb', rom, frame + 1 + i*5) for i in range(rom[frame])]

    if s['CB_LavaMarkers']:
        for i, radius in enumerate((32, 64, 128)):
            check(pieces('yogancpat', i) == [(y, 5, 24, x) for y in (-32, 16)
                                            for x in (-radius, radius-16)], 'lava tag corners')
    if s['CB_HogBurst']:
        def size(addr):
            return unpack_from('>H', rom, addr)[0] & 0x7FFF
        check(size(s['bakuhacg']) == 36, 'burst art tile count')
        tiles = []
        for i in range(4):
            frame = pieces('Map_MisDissolve', i)
            x = -12
            for y, shape, tile, left in frame:
                width, height = (shape >> 2) + 1, (shape & 3) + 1
                check(y == -12 and left == x and height == 3, 'burst piece')
                x += width * 8
                tiles.extend(range(tile, tile + width * height))
            check(x == 12, 'burst frame width')
        ranges = [('AB', 18), ('C', 9), ('DL', 6), ('DR', 3)]
        expected = []
        for ident, count in ranges:
            start = s['ArtTile_Burst' + ident]
            expected.extend(range(start, start + count))
        check(tiles == expected and len(set(tiles)) == 36, 'burst VRAM mapping')
        used = set(range(0x448, 0x460))  # animated smoke
        used.update(range(0x6CA, 0x700))  # HUD, including live counters
        for cue in ('Main', 'Main2', 'SBZ', 'SBZ2', 'TitleCard', 'SBZAnimals',
                    'Explode', 'Signpost', 'EggmanSBZ2', 'GameOver'):
            base = s['PLC_' + cue]
            count = unpack_from('>H', rom, base)[0] + 1
            for i in range(count):
                pic, dest = unpack_from('>IH', rom, base+2+i*6)
                used.update(range(dest // 32, dest // 32 + size(pic)))
        check(used.isdisjoint(tiles), 'burst overlaps Scrap Brain graphics')
        print('All four burst frames and 36 tile destinations verified.')


def main():
    rom = (ROOT / 's1built.bin').read_bytes()
    s = symbols()
    check(len(rom) == s['EndOfRom'] and rom[0x100:0x104] == b'SEGA', 'ROM or listing')
    check(unpack_from('>II', rom, 0x1A0) == (0, len(rom)-1), 'ROM bounds')
    checksum = sum(x for x, in iter_unpack('>H', rom[512:])) & 0xFFFF
    check(checksum == unpack_from('>H', rom, 0x18E)[0], 'checksum')
    print(f'{len(rom)} bytes, checksum {checksum:04X}, SHA-256 {sha256(rom).hexdigest()}')
    if not s['CodeBook']:
        check(md5(rom).hexdigest() == RETAIL[s['Revision']], 'retail hash (use stock options)')
    for name in ('play00', 'ball', 'usa', 'flyring', 'masin', 'backto', 'bigring', 'yarare2'):
        index = s[name + '_act'] - 1
        check(unpack_from('>I', rom, s['Obj_Index']+4*index)[0] == s[name], name + ' dispatch')
    check_names(s)
    check_layouts(s, rom)
    check_prototype(s, rom)
    print('Passed. These are static checks. Playtesting is separate.')


if __name__ == '__main__':
    main()
