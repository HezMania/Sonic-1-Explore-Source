"""Rebuild in a private project subdirectory and publish only after checks."""
from pathlib import Path
import argparse, hashlib, os, re, runpy, shutil, subprocess, sys, tempfile

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / 'EnemyTest'))
import build_enemy as enemy

def build(options=(), publish=False, probe=True):
    with tempfile.TemporaryDirectory(prefix='stage-p3-', dir=ROOT) as temp:
        work = Path(temp).resolve()
        assert work.parent == ROOT and work.name.startswith('stage-p3-')
        for p in ROOT.iterdir():
            if p.is_file() and (p.suffix.lower() in ('.asm','.lib','.nem') or
                    p.name in ('build.lua','verify_restoration.py')):
                shutil.copyfile(p,work/p.name)
        for name in enemy.SOURCES:
            shutil.copytree(ROOT/name,work/name)
        (work/'EnemyTest').mkdir()
        shutil.copyfile(ROOT/'EnemyTest/ENEMY.ASM',work/'EnemyTest/ENEMY.ASM')
        for key in options:
            name, value = key.split('=')
            enemy.replace(work/'sonic.asm',r'^'+re.escape(name)+r' = [^\r\n]+',name+' = '+value)
        result = subprocess.run([str(work/'build_tools/Lua/lua.exe'),'build.lua'], cwd=work,
                    stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=90)
        if result.returncode or not (work/'s1built.bin').is_file():
            print(result.stdout.decode('utf-8',errors='replace')[-2800:])
            for log in work.glob('*.log'):
                print(log.read_text(errors='replace')[:2400])
            raise SystemExit('Assembly failed')
        v = runpy.run_path(str(work/'verify_restoration.py'))
        v['main']()
        s = v['symbols']()
        rom = (work/'s1built.bin').read_bytes()
        if options == ['Pass3=0'] and (ROOT/'s1built.restore50.bin').exists():
            assert rom == (ROOT/'s1built.restore50.bin').read_bytes(), 'Pass 2 regression'
        if options == ['Pass4=0'] and (ROOT/'s1built.restore65.bin').exists():
            assert rom == (ROOT/'s1built.restore65.bin').read_bytes(), 'Pass 3 regression'
        if options == ['Pass5=0'] and (ROOT/'s1built.restore81.bin').exists():
            assert rom == (ROOT/'s1built.restore81.bin').read_bytes(), 'Pass 4 regression'
        if probe and s.get('Pass3'):
            from pass3_probe import test
            test(rom,s)
            if s.get('Pass4'):
                from pass4_probe import test_pass4
                test_pass4(rom,s)
            if s.get('Pass5'):
                from pass5_probe import test_pass5
                test_pass5(rom,s)
        if publish:
            assert not options
            for row in (work/'objpos').glob('CB_*'):
                shutil.copyfile(row,ROOT/'objpos'/row.name)
            for name in ('sonic.lst','s1built.bin'):
                os.replace(work/name,ROOT/name)
            print('Published', ROOT/'s1built.bin')
        return hashlib.sha256(rom).hexdigest()

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--publish',action='store_true')
    parser.add_argument('--static',action='store_true',help='Skip instruction probes')
    parser.add_argument('overrides',nargs='*',metavar='OPTION=VALUE')
    args=parser.parse_args()
    if args.publish and (args.overrides or args.static):
        parser.error('Only a fully tested default build can be published')
    build(args.overrides, args.publish, not args.static)
