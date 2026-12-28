"""Run the shipped menu library's font list and the shipped player lists: joining players must not freeze the game."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
parser.add_argument("--main",default=str(ROOT/"main.lua"))
args=parser.parse_args()
source=Path(args.main).read_text(encoding="utf-8")
test=(ROOT/"tests"/"menu_lists.luau").read_text(encoding="utf-8")

def cut(first,last,after=0):
    start=source.index(first,after)
    return source[start:source.index(last,start)]

players=source.index("local selectedId, labelToId, picker, flingPicker")
refresh=cut("function as.Refresh(au,av)","ap.Tabs={}")
parts={
    "FONTS":cut("function r.AddFontObject(u)","function r.GetThemeProperty(u,v)"),
    "CLEAR":refresh[refresh.index("for aw,ax in next,ap.UIElements"):],
    "FILL":cut("    -- Player lists are only built","    if State.FlingPlayer then"),
    "ROSTER":cut("local selectedId, labelToId, picker, flingPicker","        if State.PlayerActions then",players),
    "ROSTER_CHANGED":cut("local function refreshRoster()","    end\n    if exclusionsTab then",players),
    "EXCLUSIONS":cut("    if exclusionsTab then","    home:Select()",players),
}
for name,code in parts.items():
    assert test.count("-- INSERT_"+name+"\n")==1,name
    test=test.replace("-- INSERT_"+name+"\n",code+"\n")
opened=cut("window:OnOpen(function()","window:OnClose(")
assert "mobile.FillLists()" in opened,"opening the menu must fill old lists"
with tempfile.TemporaryDirectory(prefix="mm2-menu-lists-") as folder:
    path=Path(folder)/"menu_lists.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
