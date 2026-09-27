"""Compile and run integration checks on the installed LTS 2026 Windows VM.
Usage: python tools/verify_windows.py
No third-party dependencies. Logs and compiled output go into build/.
"""
from pathlib import Path
import argparse, os, subprocess, sys
ROOT=Path(__file__).resolve().parents[1]
runtime=Path(os.environ['PROGRAMDATA'])/'GameMakerStudio2-LTS2026/Cache/runtimes/runtime-2026.0.0.23'
parser=argparse.ArgumentParser()
parser.add_argument('--user',type=Path,help='GameMaker user profile directory if more than one is configured')
options=parser.parse_args()
users=[options.user/'local_settings.json'] if options.user else [p for p in (Path(os.environ['APPDATA'])/'GameMakerStudio2-LTS2026').glob('*/local_settings.json') if not p.parent.name.startswith('unknownUser_')]
if len(users)!=1 or not users[0].is_file(): raise SystemExit('Pass --user with the GameMaker profile directory containing local_settings.json.')
build=ROOT/'build'; build.mkdir(exist_ok=True)
subprocess.run([sys.executable,str(ROOT/'tools/validate_project.py')],cwd=ROOT,check=True)
def run(args,log,timeout):
    result=subprocess.run([str(a) for a in args],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=timeout)
    text=result.stdout.decode('utf-8',errors='replace');(build/log).write_text(text,encoding='utf-8')
    if result.returncode: raise SystemExit(f'Command failed ({result.returncode}): see build/{log}')
    return text
output=build/'The Ones We Reach.win'
text=run([runtime/'bin/igor/windows/x64/Igor.exe',f'--project={ROOT / "The Ones We Reach.yyp"}',
          f'--user={users[0].parent}','--runtime=VM',f'--runtimePath={runtime}',f'--cache={build / "ui-cache"}',
          f'--temp={build / "ui-temp"}',f'--of={output}',f'--tf={output}','-j=8','windows','Compile'],
         'character-compile.log',120)
if 'SUCCESSFUL LOAD AND LINK' not in text or 'Igor complete.' not in text: raise SystemExit('Compile completion was not confirmed; inspect build/character-compile.log')
text=run([runtime/'windows/x64/Runner.exe','-game',output,'--self-test'],'character-selftest.log',30)
if 'SELF_TEST_PASS' not in text or 'SELF_TEST_FAIL' in text: raise SystemExit('Integration checks failed; inspect build/character-selftest.log')
print(f'PASS: Windows VM compiled and {text.count("SELF_TEST_OK:")} integration assertions passed. Logs: build/character-*.log')
