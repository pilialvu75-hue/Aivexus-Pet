"""Resolve a one-time, monotonic release number from the exact push."""
import json, os, re, subprocess
from pathlib import Path

def git(*args):
    return subprocess.check_output(['git',*args],text=True).strip()

def plan(run_number, event, ref, sha, before, intent_path='pet/release_intent.json', cert=''):
    eligible=(event=='push' and ref=='refs/heads/main') or (event=='pull_request' and re.fullmatch(r'refs/pull/\d+/merge',ref))
    if not eligible or not Path(intent_path).is_file():
        return run_number,''
    if not re.fullmatch(r'[0-9a-f]{40}',before) or not re.fullmatch(r'[0-9a-f]{40}',sha):
        raise ValueError('Missing expected commit bounds')
    if sha!=git('rev-parse','HEAD') or before==sha:
        raise ValueError('Release plan is not bound to the exact push')
    if intent_path not in git('diff','--name-only',before,sha,'--',intent_path).splitlines():
        return run_number,''
    data=json.loads(Path(intent_path).read_text(encoding='utf-8'))
    number,prev,nonce=(data[k] for k in ('version_code','previous_code','nonce'))
    if type(number) is not int or type(prev) is not int or number!=prev+1 or number>=run_number:
        raise ValueError('Override must fill only the immediate unused release number')
    if not re.fullmatch(r'pet-[0-9]+-[a-z0-9-]{12,80}',nonce) or data.get('scope')!='ranma-akane-shampoo':
        raise ValueError('Invalid one-off release nonce or scope')
    tags=git('ls-remote','--tags','--refs','origin','refs/tags/v0.1.0-preview.*')
    existing=[int(m[1]) for m in re.finditer(r'refs/tags/v0\.1\.0-preview\.(\d+)$', tags, re.M)]
    if not existing or max(existing)!=prev:
        raise ValueError('Release tags do not match previous version; refusing override')
    git('fetch','--no-tags','origin','refs/heads/ota-feed:refs/remotes/origin/ota-feed')
    for file in ('android.json','version.json'):
        feed=json.loads(git('show',f'refs/remotes/origin/ota-feed:update/{file}'))
        if feed['versionCode']!=prev or feed['version']!=f'0.1.{prev}':
            raise ValueError(f'{file}: version is not exactly the previous release')
        if file=='android.json' and cert and feed.get('certificate_sha256')!=cert.replace(':','').strip().lower():
            raise ValueError('Override cannot rotate the established Android signer')
    return number,nonce

if __name__=='__main__':
    e=os.environ
    number,nonce=plan(int(e['RUN_NUMBER']),e['TRIGGER'],e['REF'],e['SHA'],e.get('BEFORE',''),cert=e.get('ANDROID_CERT_SHA256',''))
    with open(e['GITHUB_OUTPUT'],'a',encoding='utf-8') as f:
        print(f'number={number}',f'nonce={nonce}',sep='\n',file=f)
