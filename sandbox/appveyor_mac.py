"""Sandbox only. Runs the macOS part of .appveyor.yml line by line in one bash
session and stops at the first line with a non-zero exit code, as AppVeyor does."""
import shlex, subprocess, sys, tempfile, yaml

conf = yaml.safe_load(open('.appveyor.yml'))
mac = [e for e in conf['for'] if any(o.get('image', '').lower() == 'macos' for o in e['matrix']['only'])]
assert len(mac) == 1, mac
out = ['exec 2>&1']
for phase in ('install', 'before_build', 'build_script', 'after_build'):
    out.append(f'echo "Running {phase} scripts"')
    for line in mac[0].get(phase) or []:
        out.append(f'echo {shlex.quote("+ " + line)}')
        out.append(line)
        out.append('rc=$?; if [ $rc -ne 0 ]; then echo "Command exited with code $rc"; echo "BUILD FAILED"; exit $rc; fi')
out.append('echo "BUILD SUCCESS"')
with tempfile.NamedTemporaryFile('w', suffix='.sh', delete=False) as f:
    f.write('\n'.join(out) + '\n')
if '--print' in sys.argv:
    print('\n'.join(out)); sys.exit()
sys.stdout.flush()
sys.exit(subprocess.run(['bash', f.name]).returncode)
