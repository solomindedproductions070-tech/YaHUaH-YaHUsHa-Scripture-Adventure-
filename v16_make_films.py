"""Create original narrated verse motion-graphics videos (not live-action or 3D films)."""
import json,pathlib,subprocess,tempfile,textwrap
root=pathlib.Path(__file__).resolve().parent
rows=json.loads((root/"v16_verses.json").read_text())
out=root/"v16_films";out.mkdir(exist_ok=True)
font="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
for row in rows:
    with tempfile.TemporaryDirectory() as d:
        p=pathlib.Path(d)
        (p/"heading").write_text(row["reference"]+" — "+row["topic"],encoding="utf-8")
        (p/"body").write_text("\n".join(textwrap.wrap(row["adapted"],52)),encoding="utf-8")
        # Sacred names are kept in subtitles; synthesize the spoken name phonetically.
        spoken=row["adapted"].replace("YaHUaH","Jahoeah")
        subprocess.run(["espeak-ng","-v","nl","-s","132","-w",str(p/"voice.wav"),spoken],check=True)
        dur=float(subprocess.check_output(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",str(p/"voice.wav")],text=True).strip())+2
        palette=["0x151d35","0x243b27","0x151b38","0x103645","0x443020","0x2d233a","0x453123","0x143d43","0x203b2c","0x3c3024"]
        color=palette[(row["chapter"]-1)*5+row["slot"]]
        vf="drawbox=x=20:y=20:w=920:h=500:color=0xc9a65a@0.8:t=2,drawbox=x=30:y=64:w=900:h=2:color=0xc9a65a:t=fill,drawtext=fontfile="+font+":textfile="+str(p/"heading")+":fontsize=27:fontcolor=0xffdda0:x=(w-tw)/2:y=35,drawtext=fontfile="+font+":textfile="+str(p/"body")+":fontsize=29:fontcolor=0xfff0d7:line_spacing=13:x=(w-tw)/2:y=(h-th)/2,drawbox=x=30:y=504:w='900*t/"+str(dur)+"':h=4:color=0xc9a65a:t=fill,fade=t=in:st=0:d=0.5"
        target=out/("c%d_%d.ogv"%(row["chapter"],row["slot"]))
        subprocess.run(["ffmpeg","-v","error","-y","-f","lavfi","-i",f"color=c={color}:s=960x540:r=24","-i",str(p/"voice.wav"),"-vf",vf,"-af","apad","-t",str(dur),"-c:v","libtheora","-q:v","5","-c:a","libvorbis","-q:a","4","-pix_fmt","yuv420p",str(target)],check=True)
        assert target.stat().st_size>10000
        print("V16_FILM_OK",row["reference"],flush=True)
