import os,re,subprocess,sys
FF="C:/Users/Salomi/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.2-full_build/bin/"
D="C:/Users/Salomi/Downloads/Final Nal Sarovar/Final Nal Sarovar/"; A="C:/Users/Salomi/encyclopedia/assets/"
for folder,out,ext,args in [("Pictures","birds","jpg",["-vf","scale=w=min(1400\\,iw):h=-2","-q:v","4"]),("Voice","audio","mp3",["-vn","-t","40","-ac","1","-ar","24000","-c:a","libmp3lame","-b:a","48k"])]:
    for f in sorted(os.listdir(D+folder)):
        m=re.match(r'(\d+)\.',f)
        if not m: continue
        o=f"{A}{out}/{int(m.group(1))}.{ext}"
        if os.path.exists(o): continue
        r=subprocess.run([FF+"ffmpeg","-y","-loglevel","error","-i",D+folder+"/"+f]+args+[o],capture_output=True,text=True)
        print(f,r.returncode,r.stderr[:200],flush=True)
print("DONE",flush=True)
