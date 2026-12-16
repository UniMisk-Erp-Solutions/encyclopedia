import json,re,sys,zipfile
sys.path.insert(0,'C:/Users/Salomi/encyclopedia/tool')
import gujarati as G
from xml.sax.saxutils import escape
sys.stdout.reconfigure(encoding='utf-8')
D="C:/Users/Salomi/Downloads/Final Nal Sarovar/Final Nal Sarovar/"
# SRC is the workbook made by tool/merge_details.py (English sheet with the new columns).
SRC=sys.argv[1]; OUT=D+"Nal_Sarovar_60_FINAL_v6.xlsx"
DET={d['sr']:d for d in json.load(open('C:/Users/Salomi/encyclopedia/tool/details.json',encoding='utf-8'))}
R=[{int(k):v for k,v in d.items()} for d in json.load(open('rows.json',encoding='utf-8'))]
SEAS={'Late Summer':'ઉનાળાનો અંત','Autumn':'પાનખર','Summer':'ઉનાળો','Nomadic':'ભટકતું'}
ASEAS={'Monsoon':'ચોમાસું','Post-monsoon':'ચોમાસા પછી','Early Winter':'શિયાળાની શરૂઆત','All seasons (see monthly counts)':'બધી ઋતુઓ (માસિક સંખ્યા જુઓ)','Late Monsoon':'ચોમાસાનો અંત','Winter':'શિયાળો','Records peak outside winter':'નોંધો શિયાળાની બહાર ટોચ પર'}
FIRST=dict(G.MONTHS); FIRST['All year']='આખું વર્ષ'
def clean(s): return re.sub(r'\s*\(rough\)','',s or '').strip()
head=['ક્રમ','સામાન્ય નામ','વૈજ્ઞાનિક નામ','સ્થળાંતર શરૂ (મહિનો)','સ્થળાંતર શરૂ (ઋતુ)','નળ સરોવરમાં આગમન (મહિનો)','નળ સરોવરમાં આગમન (ઋતુ)','સ્થળાંતર શરૂ થવાનું સ્થળ','નળ સરોવરથી અંતર','સરળ શબ્દોમાં','પહેલી વાર જોવા મળ્યું','ખોરાકની ટેવ (આહાર)','લુપ્ત થવાનું જોખમ (IUCN રેડ લિસ્ટ)','વસ્તીનું વલણ','વર્તમાન વૈશ્વિક વસ્તી (અંદાજિત)','ઊંચાઈ / કદ','વજન','પ્રજનન ઋતુ','સમાગમ ઋતુ','પસંદગીનું રહેઠાણ','English name (સામાન્ય નામ, અંગ્રેજી)']
rows=[]
miss=[]
def get(d,k,m,label):
    v=(d.get(k) or '').strip()
    if v in m: return m[v]
    miss.append((d[0],label,v)); return v
for d in R:
    n=int(d[0]); loc=d.get(7,'').strip(); name=G.NAMES[n]
    rows.append([str(n),name,d[2].strip(),G.START_MONTH[clean(d[3])],get(d,4,SEAS,'sseason'),G.ARRIVES[d.get(5,'').strip()],get(d,6,ASEAS,'aseason'),G.LOCATIONS[loc],G.distance(clean(d.get(8,''))),G.about(d[9].strip(),name,G.LOCATIONS[loc]),get(d,10,FIRST,'first'),G.DIET[n],G.CONSERVATION[d[12].strip()],G.TREND[d[13].strip()],G.pop_gu(d[14].strip()),DET[n]['height_gu'],DET[n]['weight_gu'],DET[n]['breeding_gu'],DET[n]['mating_gu'],DET[n]['habitat_gu'],d[1].strip()])
print("untranslated:",miss)
def col(i):
    s='';i+=1
    while i: i,r=divmod(i-1,26); s=chr(65+r)+s
    return s
def cell(r,c,t,s): return f'<c r="{col(c)}{r}" s="{s}" t="inlineStr"><is><t>{escape(t)}</t></is></c>' if t!='' else ''
body=['<row r="1" ht="34" customHeight="1">'+''.join(cell(1,i,h,1) for i,h in enumerate(head))+'</row>']
for ri,row in enumerate(rows,2):
    body.append(f'<row r="{ri}">'+''.join(cell(ri,i,t,2) for i,t in enumerate(row))+'</row>')
widths=[7,28,26,22,16,18,20,34,26,60,16,60,40,24,34,34,28,46,46,46,26]
cols=''.join(f'<col width="{w}" customWidth="1" min="{i+1}" max="{i+1}"/>' for i,w in enumerate(widths))
sheet=f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><dimension ref="A1:{col(len(head)-1)}61"/><sheetViews><sheetView workbookViewId="0"><pane xSplit="2" ySplit="1" topLeftCell="C2" activePane="bottomRight" state="frozen"/></sheetView></sheetViews><sheetFormatPr defaultRowHeight="15"/><cols>{cols}</cols><sheetData>{"".join(body)}</sheetData><autoFilter ref="A1:{col(len(head)-1)}61"/><pageMargins left="0.75" right="0.75" top="1" bottom="1" header="0.5" footer="0.5"/></worksheet>'
z=zipfile.ZipFile(SRC)
wb=z.read('xl/workbook.xml').decode(); rel=z.read('xl/_rels/workbook.xml.rels').decode(); ct=z.read('[Content_Types].xml').decode()
print(re.findall(r'<sheet [^>]*>',wb)[:2]); print(re.findall(r'<Relationship [^>]*>',rel)[:2])
ids=[int(x) for x in re.findall(r'sheetId="(\d+)"',wb)]; sid=max(ids)+1
rids=[int(x) for x in re.findall(r'Id="rId(\d+)"',rel)]; rid=max(rids)+1
rattr=re.search(r'<sheet [^>]*?(\w+:id)=',wb).group(1)
newname=f'sheet{len(ids)+1}.xml'
wb=wb.replace('</sheets>',f'<sheet xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" name="ગુજરાતી" sheetId="{sid}" {rattr}="rId{rid}"/></sheets>')
rel=rel.replace('</Relationships>',f'<Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="/xl/worksheets/{newname}" Id="rId{rid}"/></Relationships>')
ct=ct.replace('</Types>',f'<Override PartName="/xl/worksheets/{newname}" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>')
with zipfile.ZipFile(OUT,'w',zipfile.ZIP_DEFLATED) as zo:
    for it in z.infolist():
        data={'xl/workbook.xml':wb.encode(),'xl/_rels/workbook.xml.rels':rel.encode(),'[Content_Types].xml':ct.encode()}.get(it.filename,z.read(it.filename))
        zo.writestr(it.filename,data)
    zo.writestr(f'xl/worksheets/{newname}',sheet)
print("written",OUT)
