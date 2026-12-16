# Adds Height/Size, Weight, Breeding Season, Mating Season and Preferred
# Habitat (tool/details.json) to the final workbook as columns S to W, and
# rewrites the "In simple words" column without eBird counts or sources.
# Writes a temporary workbook; tool/xg.py then adds the Gujarati sheet and
# writes the finished Nal_Sarovar_60_FINAL_v2.xlsx.
import json, re, sys, zipfile
from xml.sax.saxutils import escape
sys.path.insert(0, 'C:/Users/Salomi/encyclopedia/tool')
import gujarati as G
sys.stdout.reconfigure(encoding='utf-8')
D = "C:/Users/Salomi/Downloads/Final Nal Sarovar/Final Nal Sarovar/"
SRC = D + "Nal_Sarovar_60_FINAL.xlsx"
OUT = sys.argv[1]
R = [{int(k): v for k, v in d.items()} for d in json.load(open('rows.json', encoding='utf-8'))]
DET = {d['sr']: d for d in json.load(open('C:/Users/Salomi/encyclopedia/tool/details.json', encoding='utf-8'))}
HEAD = ['Height / Size', 'Weight', 'Breeding Season', 'Mating Season', 'Preferred Habitat']
KEYS = ['height_en', 'weight_en', 'breeding_en', 'mating_en', 'habitat_en']
PD = {d['n']: d for d in json.load(open('C:/Users/Salomi/encyclopedia/tool/pdf_data.json', encoding='utf-8'))}


def pdf_name(d):  # same rule as tool/make_pdfs.py
    name = re.sub(r"[^A-Za-z0-9]+", ' ', d['fields']['name'][0].replace("'", '')).strip().replace(' ', '_')
    return f"{d['n']}_{name}.pdf"


COLS = ['S', 'T', 'U', 'V', 'W']
LINKS = json.load(open('C:/Users/Salomi/encyclopedia/tool/pdf_links.json'))  # Drive file ids, same as lib/pdf_link.dart


def cell(ref, s, t):
    return f'<c r="{ref}" s="{s}" t="inlineStr"><is><t>{escape(t)}</t></is></c>'


z = zipfile.ZipFile(SRC)
s = z.read('xl/worksheets/sheet1.xml').decode()


def fix(m):
    row = m.group(0)
    r = int(m.group(1))
    row = row.replace('spans="1:18"', 'spans="1:24"')
    if r == 1:
        add = ''.join(cell(f'{c}1', 1, h) for c, h in zip(COLS, HEAD)) + cell('X1', 1, 'Bird PDF')
    else:
        d = R[r - 2]
        n = int(d[0])
        row = re.sub(r'<c r="J%d" s="(\d+)" t="s"><v>\d+</v></c>' % r,
                     lambda m: cell(f'J{r}', m.group(1), G.clean_about(d[9].strip())), row, count=1)
        row = re.sub(r'<c r="O%d" s="(\d+)" t="s"><v>\d+</v></c>' % r,
                     lambda m: cell(f'O{r}', m.group(1), G.pop_en(d[14])), row, count=1)
        add = ''.join(cell(f'{c}{r}', 2, DET[n][k]) for c, k in zip(COLS, KEYS))
        pn = pdf_name(PD[n])
        link = f'https://drive.google.com/file/d/{LINKS[str(n)]}/view?usp=sharing'
        add += f'<c r="X{r}" s="5" t="str"><f>HYPERLINK("{link}","{pn}")</f><v>{pn}</v></c>'
    return row[:-6] + add + '</row>'


s = re.sub(r'<row r="(\d+)".*?</row>', fix, s, flags=re.S)
s = s.replace('<dimension ref="A1:R61"/>', '<dimension ref="A1:X61"/>')
s = re.sub(r'<autoFilter ref="A1:R61"', '<autoFilter ref="A1:X61"', s)
widths = [34, 28, 46, 46, 46, 16]
s = s.replace('</cols>', ''.join(f'<col min="{19 + i}" max="{19 + i}" width="{w}" customWidth="1"/>' for i, w in enumerate(widths)) + '</cols>')
with zipfile.ZipFile(OUT, 'w', zipfile.ZIP_DEFLATED) as zo:
    for it in z.infolist():
        data = s.encode() if it.filename == 'xl/worksheets/sheet1.xml' else z.read(it.filename)
        zo.writestr(it, data)
print('written', OUT)
