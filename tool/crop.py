import os,re,subprocess
B="C:/Users/Salomi/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.2-full_build/bin/"
A="C:/Users/Salomi/encyclopedia/assets/birds/"
for n in range(1,61):
    f=f"{A}{n}.webp"
    wh=subprocess.run([B+"ffprobe","-v","error","-show_entries","stream=width,height","-of","csv=p=0",f],capture_output=True,text=True).stdout.strip().split(',')
    W,H=int(wh[0]),int(wh[1])
    raw=subprocess.run([B+"ffmpeg","-v","error","-i",f,"-vf","alphaextract,format=gray","-f","rawvideo","-"],capture_output=True).stdout
    if len(raw)!=W*H: print(n,"bad raw",len(raw),W,H); continue
    rows=[raw[i*W:(i+1)*W] for i in range(H)]
    ys=[i for i,r in enumerate(rows) if max(r)>16]
    if not ys: print(n,"empty"); continue
    cols=[any(1 for _ in ()) for _ in ()]
    xs_min=min(next(j for j,v in enumerate(rows[i]) if v>16) for i in ys)
    xs_max=max(W-1-next(j for j,v in enumerate(reversed(rows[i])) if v>16) for i in ys)
    x,y,w,h=xs_min,ys[0],xs_max-xs_min+1,ys[-1]-ys[0]+1
    pad=2; x=max(0,x-pad); y=max(0,y-pad); w=min(W-x,w+2*pad); h=min(H-y,h+2*pad)
    o=f"{A}{n}_c.webp"
    r2=subprocess.run([B+"ffmpeg","-y","-v","error","-i",f,"-vf",f"crop={w}:{h}:{x}:{y}","-c:v","libwebp","-q:v","85",o],capture_output=True,text=True)
    if r2.returncode==0: os.replace(o,f)
    print(n,f"{W}x{H}->{w}x{h}@{x},{y}",r2.returncode,flush=True)
print("DONE",flush=True)
