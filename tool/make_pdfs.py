# Builds one PDF per bird (English page, then Gujarati page) from the card
# pictures made by tool/render_cards.ps1. Plain PDF with the page pictures
# embedded as JPEG, so it opens on any phone. Usage:
#   make_pdfs.py <folder with N_en.jpg / N_gu.jpg> <output folder>
import json, os, struct, sys

IMG, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
DATA = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pdf_data.json'), encoding='utf-8'))
SCALE = 72 / 150.0  # the pictures are 1240 px wide: about A4 width


def jpeg_size(b):
    i = 2
    while i < len(b):
        if b[i] != 0xFF:
            i += 1
            continue
        m = b[i + 1]
        if m in (0xC0, 0xC1, 0xC2):
            h, w = struct.unpack('>HH', b[i + 5:i + 9])
            return w, h
        i += 2 + struct.unpack('>H', b[i + 2:i + 4])[0]
    raise ValueError('no size')


def build(pages, title):
    objs = []  # bytes of each object body

    def add(b):
        objs.append(b)
        return len(objs)

    cat = add(b'')   # 1 catalog (filled later)
    pgs = add(b'')   # 2 page tree
    kids = []
    for jpg in pages:
        w, h = jpeg_size(jpg)
        img = add(b'<< /Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB '
                  b'/BitsPerComponent 8 /Filter /DCTDecode /Length %d >>\nstream\n' % (w, h, len(jpg)) + jpg + b'\nendstream')
        pw, ph = round(w * SCALE, 2), round(h * SCALE, 2)
        content = b'q %.2f 0 0 %.2f 0 0 cm /Im0 Do Q' % (pw, ph)
        cont = add(b'<< /Length %d >>\nstream\n' % len(content) + content + b'\nendstream')
        page = add(b'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %.2f %.2f] /Contents %d 0 R '
                   b'/Resources << /XObject << /Im0 %d 0 R >> >> >>' % (pw, ph, cont, img))
        kids.append(page)
    objs[pgs - 1] = b'<< /Type /Pages /Kids [%s] /Count %d >>' % (b' '.join(b'%d 0 R' % k for k in kids), len(kids))
    objs[cat - 1] = b'<< /Type /Catalog /Pages 2 0 R >>'
    info = add(b'<< /Title (%s) /Producer (Nal Sarovar kiosk) >>' % title.encode('latin-1', 'replace'))
    out = bytearray(b'%PDF-1.4\n%\xe2\xe3\xcf\xd3\n')
    offs = []
    for i, b in enumerate(objs, 1):
        offs.append(len(out))
        out += b'%d 0 obj\n' % i + b + b'\nendobj\n'
    xref = len(out)
    out += b'xref\n0 %d\n0000000000 65535 f \n' % (len(objs) + 1)
    for o in offs:
        out += b'%010d 00000 n \n' % o
    out += b'trailer\n<< /Size %d /Root 1 0 R /Info %d 0 R >>\nstartxref\n%d\n%%%%EOF\n' % (len(objs) + 1, info, xref)
    return bytes(out)


import re


def pdf_name(d):
    """'12_Great_Crested_Grebe.pdf': the number, then the bird's name."""
    name = re.sub(r"[^A-Za-z0-9]+", ' ', d['fields']['name'][0].replace("'", '')).strip().replace(' ', '_')
    return f"{d['n']}_{name}.pdf"



for d in DATA:
    n = d['n']
    pages = [open(os.path.join(IMG, f'{n}_{l}.jpg'), 'rb').read() for l in ('en', 'gu')]
    open(os.path.join(OUT, pdf_name(d)), 'wb').write(build(pages, d['fields']['name'][0]))
print('pdfs:', len(DATA))
