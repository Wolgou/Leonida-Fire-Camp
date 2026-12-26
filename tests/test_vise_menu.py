"""Run simulated tests with genuine VISE menu_bridge.luau from an installed VISE or source checkout.
Usage: python tests/test_vise_menu.py /path/to/luau /path/to/scripts/lib/menu_bridge.luau
"""
import sys
import subprocess
import tempfile
from pathlib import Path
if len(sys.argv)!=3:
    raise SystemExit(__doc__)
root=Path(__file__).resolve().parents[1]
def literal(s):
    n=0
    while "]"+"="*n+"]" in s:
        n+=1
    return "["+"="*n+"["+s+"]"+"="*n+"]"
bridge=Path(sys.argv[2]).read_text(encoding="utf-8")
source=(root/"scripts/leonida_campfire.luau").read_text(encoding="utf-8")
tests=(root/"tests/test_mock.lua").read_text(encoding="utf-8")
prefix=f'''
local bridgeSource={literal(bridge)}
local modSource={literal(source)}
local function realMenuBridge(env)
    local f=assert(loadstring(bridgeSource, "official_menu_bridge"))
    setfenv(f,env)
    return f()
end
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
