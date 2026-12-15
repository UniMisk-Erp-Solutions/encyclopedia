import os,re,subprocess
B="C:/Users/Salomi/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.2-full_build/bin/"
D="C:/Users/Salomi/Downloads/Final Nal Sarovar/Final Nal Sarovar/Pictures/"; A="C:/Users/Salomi/encyclopedia/assets/birds/"
for f in sorted(os.listdir(D),key=lambda x:int(re.match(r'\d+',x).group())):
    n=int(re.match(r'\d+',f).group()); o=f"{A}{n}.webp"
    pf=subprocess.run([B+"ffprobe","-v","error","-show_entries","stream=pix_fmt","-of","csv=p=0",D+f],capture_output=True,text=True).stdout.strip()
    r=subprocess.run([B+"ffmpeg","-y","-v","error","-i",D+f,"-/filter_complex","fg.txt","-map","[out]","-c:v","libwebp","-q:v","80",o],capture_output=True,text=True)
    print(n,pf,r.returncode,r.stderr[:150],os.path.getsize(o) if os.path.exists(o) else None,flush=True)
print("DONE",flush=True)
