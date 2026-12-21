import json,re,sys,os
sys.path.insert(0,'C:/Users/Salomi/encyclopedia/tool')
import gujarati as G
import reasons_gu as RG
import behaviour as BH
sys.stdout.reconfigure(encoding='utf-8')
R=[{int(k):v for k,v in d.items()} for d in json.load(open('rows.json',encoding='utf-8'))]
# The sheet rows say "(Gujarat)"; birds 5 and 6 are shown as "(Gujarat, India)".
for _d in R:
    if int(_d[0]) in (5,6):
        for _k in (7,9): _d[_k]=_d[_k].replace('(Gujarat)','(Gujarat, India)')
# Leave out the notes about tagged birds (Demoiselle Crane, Black-tailed
# Godwit, Brown-headed Gull).
TAG_NOTES={21:' (GPS-tagged birds flew to India)',40:' (one tagged bird)',44:' (tagged birds)'}
for _d in R:
    if int(_d[0]) in TAG_NOTES:
        for _k in (7,9): _d[_k]=_d[_k].replace(TAG_NOTES[int(_d[0])],'')
DET={d['sr']:d for d in json.load(open('C:/Users/Salomi/encyclopedia/tool/details.json',encoding='utf-8'))}
EXTRA={int(k):v for k,v in json.load(open('C:/Users/Salomi/encyclopedia/tool/sheet_extra.json',encoding='utf-8')).items()}
def q(s): return "'"+s.replace('\\','\\\\').replace("'","\\'").replace('$','\\$').replace('\n',' ')+"'"
def _q2(s): return q(s.replace('\n','\x00')).replace('\x00','\\n')
def lab(s): return f"Label.same({q(s)})"
def lab2(en,gu): return f"Label({q(en)}, {q(gu)})"
# Where in India a bird comes from, shown in Comes From as "<place>, India".
INDIA_PLACE={5:('Great Rann of Kutch','કચ્છનું મોટું રણ'),6:('Rann of Kutch','કચ્છનું રણ')}
def clean(s): return re.sub(r'\s*\(rough\)','',s or '').strip()
def origins(loc):
    o=[]
    l=loc
    if re.search('Gujarat|Rann',l): o.append('india')
    if re.search('Siberia|Russia',l): o.append('siberia')
    if re.search('Central Asia|central Asia|Urals|Tien Shan|Himalaya|Central Palearctic|Kazakhstan|Turkestan|Qinghai|Tibet|Mongolia|Black Sea',l): o.append('centralAsia')
    if re.search('Europe|Scandinavia|Lapland',l): o.append('europe')
    return o or ['northernEurasia']
def season(m):
    m=m or ''
    if m in('July','August','September'): return 'monsoon'
    if m=='October': return 'postMonsoon'
    if m in('November','December'): return 'winter'
    return 'allYear'
def diet(t):
    h=t.split('–')[0].lower()
    if 'mainly herbivore' in h or h.startswith('herbivore'): return 'herbivore'
    if h.startswith('omnivore'): return 'omnivore'
    if h.startswith(('carnivore','piscivore')): return 'carnivore'
    return 'insectivore'
def cons(t):
    return {'LC':'leastConcern','NT':'nearThreatened','VU':'vulnerable'}[re.search(r'\((LC|NT|VU)\)',t).group(1)]
PDFDATA=[]
out=["// GENERATED from Nal_Sarovar_60_FINAL.xlsx. Do not edit by hand: change the sheet","// and run the conversion again (see docs/bird-data-conversion.md).","","import 'birds.dart';","","const birds = <Bird>["]
for d in R:
    n=int(d[0]); arr=d.get(5,''); sea=season(arr)
    status='resident' if sea=='allYear' else 'migratory'
    dt=d[11].strip(); ct=d[12].strip(); trend=d[13].strip(); pop=d[14].strip()
    pic=f"assets/birds/{n}.webp"; aud=f"assets/audio/{n}.mp3" if os.path.exists(f"C:/Users/Salomi/encyclopedia/assets/audio/{n}.mp3") else None
    dist=re.sub(r"\s*\(.*","",clean(d.get(8,""))).strip()
    fun=(f"It travels {dist} to reach Nal Sarovar, leaving its home area around {clean(d[3]).replace('from ','')}." if status=="migratory" else "It stays at Nal Sarovar all year round.")
    out.append("  Bird(")
    name_gu=EXTRA[n]['name_gu']; loc=d.get(7,'').strip(); loc_gu=G.LOCATIONS[loc]
    sm=clean(d[3]); sm_gu=G.START_MONTH[sm]
    dist_gu=G.distance(clean(d.get(8,'')))
    dist_gu_short=re.sub(r"\s*\(.*","",dist_gu).strip()
    fun_gu=G.fun_fact(status=="resident",dist_gu_short,sm_gu)
    out.append(f"    name: {lab2(d[1].strip(),name_gu)},")
    out.append(f"    scientific: {q(d[2].strip())},")
    out.append(f"    scientificGu: {q(RG.SCI_GU[n])},")
    out.append(f"    status: Status.{status},")
    out.append(f"    origins: [{', '.join('Origin.'+x for x in origins(d.get(7,'')))}],")
    out.append(f"    seasons: [Season.{sea}],")
    out.append(f"    diet: Diet.{diet(dt)},")
    out.append(f"    conservation: Conservation.{cons(ct)},")
    out.append(f"    about: {lab2(G.clean_about(d[9].strip()),G.about(d[9].strip(),name_gu,loc_gu))},")
    out.append(f"    arrives: {lab2(arr.strip(),G.ARRIVES[arr.strip()])},")
    out.append(f"    funFact: {lab2(fun,fun_gu)},")
    out.append(f"    startMonth: {lab2(sm,sm_gu)},")
    out.append(f"    startLocation: {lab2(loc,loc_gu)},")
    out.append(f"    distance: {lab2(clean(d.get(8,'')),dist_gu)},")
    out.append(f"    dietText: {lab2(dt,G.DIET[n])},")
    out.append(f"    conservationText: {lab2(ct,G.CONSERVATION[ct])},")
    out.append(f"    trend: {lab2(G.TREND_EN.get(trend,trend),G.TREND[trend])},")
    out.append(f"    population: {lab2(G.pop_en(pop),G.pop_gu(pop))},")
    x=DET[n]
    ST={'resident':('Resident','સ્થાનિક'),'migratory':('Migratory','સ્થળાંતરી')}[status]
    PDFDATA.append({'n':n,'sci':d[2].strip(),'fields':{
      'name':(d[1].strip(),name_gu),'status':ST,'arrives':(arr.strip(),G.ARRIVES[arr.strip()]),
      'about':(G.clean_about(d[9].strip()),G.about(d[9].strip(),name_gu,loc_gu)),
      'fun':(fun,fun_gu),'start':(f"{sm} · {loc}",f"{sm_gu} · {loc_gu}"),'distance':(clean(d.get(8,'')),dist_gu),
      'diet':(dt,G.DIET[n]),'conservation':(ct,G.CONSERVATION[ct]),'trend':(G.TREND_EN.get(trend,trend),G.TREND[trend]),
      'population':(G.pop_en(pop),G.pop_gu(pop)),'size':(x['height_en'],x['height_gu']),'weight':(x['weight_en'],x['weight_gu']),
      'breeding':(x['breeding_en'],x['breeding_gu']),'mating':(x['mating_en'],x['mating_gu']),'habitat':(x['habitat_en'],x['habitat_gu'])}})
    out.append(f"    size: {lab2(x['height_en'],x['height_gu'])},")
    out.append(f"    weight: {lab2(x['weight_en'],x['weight_gu'])},")
    out.append(f"    breeding: {lab2(x['breeding_en'],x['breeding_gu'])},")
    out.append(f"    mating: {lab2(x['mating_en'],x['mating_gu'])},")
    out.append(f"    habitat: {lab2(x['habitat_en'],x['habitat_gu'])},")
    out.append(f"    reason: {lab2(EXTRA[n]['reason'],RG.REASON_GU[n])},")
    fr=EXTRA[n]['flying_range']
    out.append(f"    flyingRange: {lab2(f'approx. {fr} km/h',f'આશરે {fr} કિમી/કલાક')},")
    for _f,_k in (('activity','activity'),('foraging','foraging'),('social','social'),('nest','nest'),('role','role'),('bestTime','best')):
        _en,_gu=BH.get(n)[_k]
        # Behaviour text may have line breaks (the Ecological role lines).
        out.append(f"    {_f}: Label({_q2(_en)}, {_q2(_gu)}),")
    out.append(f"    photo: {q(pic)},")
    if aud: out.append(f"    audio: {q(aud)},")
    if n in INDIA_PLACE: out.append(f"    indiaPlace: {lab2(*INDIA_PLACE[n])},")
    out.append("  ),")
out.append("];")
open('C:/Users/Salomi/encyclopedia/lib/birds_data.dart','w',encoding='utf-8',newline='\n').write('\n'.join(out)+'\n')
json.dump(PDFDATA,open('C:/Users/Salomi/encyclopedia/tool/pdf_data.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
import collections
print(collections.Counter(origins(d.get(7,''))[0] for d in R), collections.Counter(season(d.get(5)) for d in R), collections.Counter(diet(d[11]) for d in R))
for d in R[:60]:
    if origins(d.get(7,''))==['northernEurasia']: print(d.get(7))
