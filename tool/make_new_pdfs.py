"""Makes the 60 bird PDFs in the website's design, the same files as the
website's "Download PDF" button, named like the old PDFs on Google Drive.

  flutter build web --release
  python tool/make_new_pdfs.py "<output folder>"

Needs Google Chrome. Everything runs on this computer (127.0.0.1 only).
"""
import functools, http.server, json, os, re, shutil, subprocess, sys, tempfile, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.abspath(sys.argv[1])
CHROME = r'C:\Program Files\Google\Chrome\Application\chrome.exe'
DATA = json.load(open(os.path.join(ROOT, 'tool', 'pdf_data.json'), encoding='utf-8'))

def pdf_name(d):
    name = re.sub(r"[^A-Za-z0-9]+", ' ', d['fields']['name'][0].replace("'", '')).strip().replace(' ', '_')
    return f"{d['n']}_{name}.pdf"

NAMES = {int(d['n']): (pdf_name(d), d['fields']['name'][0]) for d in DATA}
tmp = tempfile.mkdtemp(prefix='birdcards')
cards = os.path.join(tmp, 'cards')
done, errors, finished = {}, [], threading.Event()

DRIVER = """<!DOCTYPE html><meta charset=utf-8><script>
const todo=Array.from({length:60},(_,i)=>i+1);
const hook='<script>window.__dl=null;HTMLAnchorElement.prototype.click=function(){window.__dl=[document.title,this.href];};<\\/script>';
async function one(n){
  const f=document.createElement('iframe');
  f.style.cssText='width:900px;height:1400px;border:0;position:absolute;left:0;top:0';
  const h=await (await fetch('/cards/'+n+'.html')).text();
  f.srcdoc=h.replace(/<head[^>]*>/i,m=>m+hook);
  document.body.appendChild(f);
  const t=Date.now();
  while(!f.contentWindow.__dl){
    if(Date.now()-t>90000)throw new Error('timeout');
    await new Promise(r=>setTimeout(r,100));
  }
  const [title,url]=f.contentWindow.__dl;
  const b=await (await f.contentWindow.fetch(url)).blob();
  await fetch('/save?n='+n+'&title='+encodeURIComponent(title),{method:'POST',body:b});
  f.remove();
}
async function worker(){while(todo.length){const n=todo.shift();
  try{await one(n);}catch(e){await fetch('/fail?n='+n,{method:'POST',body:String(e)});}}}
onload=async()=>{await Promise.all([1,2,3].map(worker));await fetch('/end',{method:'POST',body:''});};
</script><body>"""

class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def translate_path(self, path):
        if path.startswith('/cards/'):
            return os.path.join(cards, os.path.basename(path.split('?')[0]))
        return super().translate_path(path)
    def do_GET(self):
        if self.path == '/driver':
            b = DRIVER.encode()
            self.send_response(200); self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
        else:
            super().do_GET()
    def do_POST(self):
        from urllib.parse import urlparse, parse_qs
        u = urlparse(self.path); q = parse_qs(u.query)
        body = self.rfile.read(int(self.headers.get('Content-Length', 0)))
        if u.path == '/save':
            n = int(q['n'][0]); name, bird = NAMES[n]
            title = q['title'][0]
            if not title.startswith(bird):
                errors.append(f'{n}: card is "{title}" but the old file is "{bird}"')
            open(os.path.join(OUT, name), 'wb').write(body); done[n] = len(body)
        elif u.path == '/fail':
            errors.append(f"{q['n'][0]}: {body.decode()}")
        elif u.path == '/end':
            finished.set()
        self.send_response(204); self.end_headers()

srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(H, directory=os.path.join(ROOT, 'build', 'web')))
port = srv.server_address[1]
threading.Thread(target=srv.serve_forever, daemon=True).start()
env = dict(os.environ, CARDS_OUT=cards, CARDS_ASSETS=f'http://127.0.0.1:{port}/assets/')
subprocess.run(['flutter', 'test', 'tool/export_cards_test.dart'], cwd=ROOT, env=env, shell=True, check=True, stdout=subprocess.DEVNULL)
os.makedirs(OUT, exist_ok=True)
t = time.time()
chrome = subprocess.Popen([CHROME, '--headless=new', '--no-first-run', '--window-size=1000,1500',
    f'--user-data-dir={os.path.join(tmp, "profile")}', f'http://127.0.0.1:{port}/driver'],
    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
finished.wait(400)
chrome.terminate(); chrome.wait(20); srv.shutdown()
shutil.rmtree(tmp, ignore_errors=True)
print(f'{len(done)} PDFs in {time.time()-t:.0f}s, {sum(done.values())/1e6:.0f} MB -> {OUT}')
print('Problems:', errors or 'none')
sys.exit(bool(errors) or len(done) != 60)
