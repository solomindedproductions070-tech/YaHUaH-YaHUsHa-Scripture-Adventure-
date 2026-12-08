"""Generate rigged human models during the Android build. No player network access."""
import pathlib, subprocess, tempfile, shutil, struct, json
ROOT=pathlib.Path(__file__).resolve().parent
VERSION="0.9.0"
def main():
    target=ROOT/"v15_characters"
    target.mkdir(exist_ok=True)
    for name in ("traveller","adamah"):
        with tempfile.TemporaryDirectory() as work:
            cmd=["npx","--yes","ara3d@"+VERSION,"export","--params",str(ROOT/("v15_"+name+".json")),"--detail","medium","--formats","glb","--animations","idle,walk,run,jump","--out",work]
            subprocess.run(cmd,check=True,timeout=420)
            files=list(pathlib.Path(work).rglob("*.glb"))
            if len(files)!=1: raise RuntimeError(f"{name}: expected exactly one GLB, found {files}")
            raw=files[0].read_bytes()
            if len(raw)<100000 or raw[:4]!=b"glTF": raise RuntimeError("Invalid GLB: "+name)
            size,kind=struct.unpack_from("<II",raw,12)
            if kind!=0x4e4f534a: raise RuntimeError("Invalid JSON chunk")
            doc=json.loads(raw[20:20+size])
            if not doc.get("skins") or len(doc.get("animations",[]))<4 or not doc.get("images"): raise RuntimeError("Missing rig, clips or textures: "+name)
            shutil.copyfile(files[0],target/(name+".glb"))
            print("V15_HUMAN_EXPORTED",name,len(raw),flush=True)
    (target/"CREDITS.txt").write_text("Human base meshes and skins: MakeHuman CC0 1.0; generated with Ara 3D Gen MIT, https://github.com/olatunde85/3d-gen ; motion data from mocap.cs.cmu.edu (NSF EIA-0196217), not distributed separately.\n",encoding="utf-8")
if __name__=="__main__": main()
