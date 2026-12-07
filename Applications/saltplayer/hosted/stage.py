"""Create a deployment archive containing only the hosted player and emitted CJR.
No local music, credentials, native SDK, tests or unrelated projects are copied.
"""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT.parents[1]/'.lake/saltplayer'
STAGE = OUT/'railway-deploy'

def stage():
    STAGE.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ROOT/'Dockerfile', STAGE/'Dockerfile')
    shutil.copy2(OUT/'player.cj', STAGE/'player.cj')
    (STAGE/'railway.json').unlink(missing_ok=True)
    (STAGE/'.railway').mkdir(exist_ok=True)
    shutil.copy2(ROOT/'hosted/railway.ts', STAGE/'.railway/railway.ts')
    shutil.copy2(ROOT/'hosted/package.json', STAGE/'package.json')
    (STAGE/'hosted').mkdir(exist_ok=True)
    names = ('app.py','CloudHost.cj','build_controller.py','requirements.txt','start.sh','hosted.js','login.html','login.js')
    for name in names: shutil.copy2(ROOT/'hosted'/name, STAGE/'hosted'/name)
    shutil.copytree(ROOT/'ui',STAGE/'ui',dirs_exist_ok=True)
    (STAGE/'.railwayignore').write_text('.git/\nnode_modules/\n**/__pycache__/\n*.pyc\n')
    print(STAGE)

if __name__=='__main__': stage()
