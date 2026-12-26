"""Run the direct controls suite in Luau. No VISE menu module required."""
import sys
import subprocess
import tempfile
from pathlib import Path
if len(sys.argv)<2:
    raise SystemExit(__doc__)
root=Path(__file__).resolve().parents[1]
def literal(s):
    n=0
    while "]"+"="*n+"]" in s:
        n+=1
    return "["+"="*n+"["+s+"]"+"="*n+"]"

source=(root/"scripts/leonida_campfire.luau").read_text(encoding="utf-8")
tests=(root/"tests/test_mock.lua").read_text(encoding="utf-8")
prefix=f'''
local modSource={literal(source)}.."\\nreturn page"
local extended=true
local arg={{}}
local function loadfile(_,_,env)
    local f=assert(loadstring(modSource,"campfire"))
    setfenv(f,env)
    return f
end
'''
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)/"test.luau"
    path.write_text(prefix+tests,encoding="utf-8")
    subprocess.run([str(Path(sys.argv[1]).resolve()),str(path)],check=True)
