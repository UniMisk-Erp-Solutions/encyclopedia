# Gujarati translations of the bird sheet, used by gen.py. Every English text
# in the sheet has a Gujarati version here, so the app shows Gujarati for
# everything when the language is switched. Scientific names stay in Latin.
#
# These are first translations: please have them read by a Gujarati speaker
# (bird names especially) before the kiosk goes live.

import re

NAMES = {
    1: 'મોટી કલગીવાળી ડૂબકી',
    2: 'મોટો સફેદ પેલિકન',
    3: 'ડાલ્મેશિયન પેલિકન',
    4: 'સફેદ ઢોંક',
    5: 'મોટો સુરખાબ',
    6: 'નાનો સુરખાબ',
    7: 'ગ્રેલેગ હંસ',
    8: 'ચકવો',
    9: 'નોર્ધર્ન પિનટેલ બતક',
    10: 'યુરેશિયન ટીલ બતક',
    11: 'ચમચાચાંચ બતક',
    12: 'ગાર્ગની બતક',
    13: 'યુરેશિયન વિજન બતક',
    14: 'ગેડવાલ બતક',
    15: 'સામાન્ય પોચાર્ડ બતક',
    16: 'કલગીવાળી બતક',
    17: 'કાટરંગી બતક',
    18: 'લાલ કલગીવાળી પોચાર્ડ બતક',
    19: 'મલાર્ડ બતક',
    20: 'સામાન્ય કુંજ',
    21: 'કરકરા કુંજ',
    22: 'યુરેશિયન જળમુરઘી',
    23: 'બેલોનની જળકૂકડી',
    24: 'સફેદ પૂંછડીવાળી ટીટોડી',
    25: 'સામાન્ય રિંગ્ડ પ્લોવર',
    26: 'પેસિફિક સોનેરી પ્લોવર',
    27: 'પાઇડ એવોસેટ',
    28: 'સામાન્ય સ્નાઇપ',
    29: 'સામાન્ય સેન્ડપાઇપર',
    30: 'કર્લ્યુ સેન્ડપાઇપર',
    31: 'વુડ સેન્ડપાઇપર',
    32: 'માર્શ સેન્ડપાઇપર',
    33: 'નાનો સ્ટિન્ટ',
    34: 'ટેમિન્કનો સ્ટિન્ટ',
    35: 'ડનલિન',
    36: 'રફ',
    37: 'ટપકાંવાળો રેડશેંક',
    38: 'સામાન્ય ગ્રીનશેંક',
    39: 'સામાન્ય રેડશેંક',
    40: 'કાળી પૂંછડીવાળો ગોડવિટ',
    41: 'યુરેશિયન કર્લ્યુ',
    42: 'રડી ટર્નસ્ટોન',
    43: 'કાળા માથાવાળો ગલ',
    44: 'ભૂરા માથાવાળો ગલ',
    45: 'નાનો કાળી પીઠવાળો ગલ',
    46: 'સફેદ પાંખવાળી ટર્ન',
    47: 'ગલ-ચાંચવાળી ટર્ન',
    48: 'કેસ્પિયન ટર્ન',
    49: 'સફેદ ખંજન',
    50: 'રાખોડી ખંજન',
    51: 'સિટ્રિન ખંજન',
    52: 'પશ્ચિમી પીળું ખંજન',
    53: 'પશ્ચિમી માર્શ હેરિયર',
    54: 'ગુલાબી મેના',
    55: 'મૂછાળી ટર્ન',
    56: 'બાર્ન અબાબીલ',
    57: 'મોટું ટપકાંવાળું ગરુડ',
    58: 'લીલો સેન્ડપાઇપર',
    59: 'પટ્ટીદાર હંસ',
    60: 'મોન્ટેગુનો હેરિયર',
}

MONTHS = {
    'January': 'જાન્યુઆરી',
    'February': 'ફેબ્રુઆરી',
    'March': 'માર્ચ',
    'April': 'એપ્રિલ',
    'May': 'મે',
    'June': 'જૂન',
    'July': 'જુલાઈ',
    'August': 'ઑગસ્ટ',
    'September': 'સપ્ટેમ્બર',
    'October': 'ઑક્ટોબર',
    'November': 'નવેમ્બર',
    'December': 'ડિસેમ્બર',
}

ARRIVES = dict(MONTHS)
ARRIVES['Present all year'] = 'આખું વર્ષ હાજર'
ARRIVES['No clear winter arrival'] = 'શિયાળામાં આગમન સ્પષ્ટ નથી'

STATUS = {
    'Common resident': 'સામાન્ય સ્થાનિક પક્ષી',
    'Common to uncommon winter visitor': 'શિયાળુ મહેમાન',
    'Common winter migrant': 'સામાન્ય શિયાળુ સ્થળાંતરી',
    'Common winter visitor': 'સામાન્ય શિયાળુ મહેમાન',
    'Rare to uncommon winter visitor': 'દુર્લભથી ઓછું જોવા મળતું શિયાળુ મહેમાન',
    'Uncommon / rare winter visitor': 'ઓછું જોવા મળતું / દુર્લભ શિયાળુ મહેમાન',
    'Uncommon passage migrant / winter visitor': 'ઓછું જોવા મળતું માર્ગી સ્થળાંતરી / શિયાળુ મહેમાન',
    'Uncommon to common resident and local migrant': 'સ્થાનિક પક્ષી, જે આસપાસ પણ ફરે',
    'Uncommon to rare winter visitor': 'ઓછું જોવા મળતું થી દુર્લભ શિયાળુ મહેમાન',
    'Uncommon winter visitor': 'ઓછું જોવા મળતું શિયાળુ મહેમાન',
    'Very common winter visitor': 'ખૂબ સામાન્ય શિયાળુ મહેમાન',
}

LOCATIONS = {
    'Colder parts of its Eurasian breeding range': 'તેના યુરેશિયન પ્રજનન વિસ્તારના ઠંડા ભાગો',
    'Asian breeding colonies (north)': 'એશિયાની પ્રજનન વસાહતો (ઉત્તર)',
    'Southern Russia': 'દક્ષિણ રશિયા',
    'Turkestan (Central Asia)': 'તુર્કસ્તાન (મધ્ય એશિયા)',
    'Great Rann of Kutch (Gujarat, India); also Central Asia (Kazakhstan)': 'કચ્છનું મોટું રણ (ગુજરાત, ભારત); સાથે મધ્ય એશિયા (કઝાખસ્તાન)',
    'Rann of Kutch region salt pans (Gujarat, India)': 'કચ્છના રણ વિસ્તારના મીઠાના અગરો (ગુજરાત, ભારત)',
    'Northern part of its Asian range': 'તેના એશિયાઈ વિસ્તારનો ઉત્તર ભાગ',
    'Central Asia and SE Europe': 'મધ્ય એશિયા અને દક્ષિણ-પૂર્વ યુરોપ',
    'Northern Europe and Palearctic Asia': 'ઉત્તર યુરોપ અને પેલેઆર્કટિક એશિયા',
    'Siberia / northern Palearctic': 'સાઇબિરીયા / ઉત્તર પેલેઆર્કટિક',
    'Europe and Palearctic Asia': 'યુરોપ અને પેલેઆર્કટિક એશિયા',
    'Far north of Europe and Palearctic Asia': 'યુરોપ અને પેલેઆર્કટિક એશિયાનો દૂર ઉત્તર',
    'Steppes of Siberia and Scandinavia': 'સાઇબિરીયા અને સ્કેન્ડિનેવિયાના ઘાસના મેદાનો',
    'Temperate and northern Eurasia': 'સમશીતોષ્ણ અને ઉત્તર યુરેશિયા',
    'Eastern (Asian) part of its range': 'તેના વિસ્તારનો પૂર્વ (એશિયાઈ) ભાગ',
    'Black Sea to Central Asia and Mongolia': 'કાળા સમુદ્રથી મધ્ય એશિયા અને મંગોલિયા સુધી',
    'Northern parts of Eurasia': 'યુરેશિયાના ઉત્તરીય ભાગો',
    'South-western Siberia (55-58 N)': 'દક્ષિણ-પશ્ચિમ સાઇબિરીયા (55–58 ઉત્તર)',
    'Kazakhstan (GPS-tagged birds flew to India)': 'કઝાખસ્તાન (GPS ટેગવાળાં પક્ષીઓ ભારત સુધી ઊડ્યાં)',
    'Colder parts of Asia': 'એશિયાના ઠંડા ભાગો',
    'Eastern Europe across Asia': 'પૂર્વ યુરોપથી આખા એશિયામાં',
    'Russia': 'રશિયા',
    'Northern Eurasia': 'ઉત્તર યુરેશિયા',
    'Siberia (and Alaska)': 'સાઇબિરીયા (અને અલાસ્કા)',
    'Central Asia': 'મધ્ય એશિયા',
    'Northern Asia': 'ઉત્તર એશિયા',
    'Temperate Europe and Asia': 'સમશીતોષ્ણ યુરોપ અને એશિયા',
    'Siberian Arctic': 'સાઇબિરીયાનો આર્કટિક પ્રદેશ',
    'Subarctic Eurasia': 'ઉપ-આર્કટિક યુરેશિયા',
    'Palearctic (Europe to Asia)': 'પેલેઆર્કટિક (યુરોપથી એશિયા)',
    'Arctic Europe and Asia': 'આર્કટિક યુરોપ અને એશિયા',
    'Arctic northern Europe and Asia': 'આર્કટિક ઉત્તર યુરોપ અને એશિયા',
    'Far northern Europe and Asia': 'દૂર ઉત્તરનું યુરોપ અને એશિયા',
    'Colder northern Eurasia': 'ઉત્તર યુરેશિયાના ઠંડા ભાગો',
    'Arctic Palearctic (Lapland to Chukotka)': 'આર્કટિક પેલેઆર્કટિક (લેપલેન્ડથી ચુકોટકા સુધી)',
    'Subarctic Europe and Asia': 'ઉપ-આર્કટિક યુરોપ અને એશિયા',
    'Qinghai-Tibet Plateau (tracked birds)': 'કિંઘાઈ-તિબેટ ઉચ્ચપ્રદેશ (ટ્રેક કરાયેલાં પક્ષીઓ)',
    'South-western Siberia (one tagged bird)': 'દક્ષિણ-પશ્ચિમ સાઇબિરીયા (એક ટેગવાળું પક્ષી)',
    'West and central Siberia, Kazakhstan': 'પશ્ચિમ અને મધ્ય સાઇબિરીયા, કઝાખસ્તાન',
    'Northern Eurasia (to NE Siberia)': 'ઉત્તર યુરેશિયા (ઈશાન સાઇબિરીયા સુધી)',
    'Europe and Asia (Palearctic)': 'યુરોપ અને એશિયા (પેલેઆર્કટિક)',
    'Tibetan Plateau (tagged birds)': 'તિબેટનો ઉચ્ચપ્રદેશ (ટેગવાળાં પક્ષીઓ)',
    'Northern Russia tundra': 'ઉત્તર રશિયાનું ટુન્ડ્રા',
    'SE Europe to Central Asia': 'દક્ષિણ-પૂર્વ યુરોપથી મધ્ય એશિયા',
    'Southern Europe and temperate Asia': 'દક્ષિણ યુરોપ અને સમશીતોષ્ણ એશિયા',
    'Europe and Asia (large lakes, coasts)': 'યુરોપ અને એશિયા (મોટાં સરોવરો, દરિયાકિનારા)',
    'Northern and central Asia': 'ઉત્તર અને મધ્ય એશિયા',
    'Urals, Tien Shan and Himalaya': 'યુરલ, તિયેન શાન અને હિમાલય',
    'Central Palearctic': 'મધ્ય પેલેઆર્કટિક',
    'Europe to Central Asia': 'યુરોપથી મધ્ય એશિયા',
    'Steppes of Central Asia and South-east Europe': 'મધ્ય એશિયા અને દક્ષિણ-પૂર્વ યુરોપના ઘાસના મેદાનો',
    'Europe and Asia': 'યુરોપ અને એશિયા',
    'Eastern Europe, Russia and Central Asia': 'પૂર્વ યુરોપ, રશિયા અને મધ્ય એશિયા',
    'Central Asia (high mountain lakes)': 'મધ્ય એશિયા (ઊંચા પર્વતીય સરોવરો)',
    'Eastern part of its Eurasian range': 'તેના યુરેશિયન વિસ્તારનો પૂર્વ ભાગ',
}

# Keys are the sheet text without "(rough)".
START_MONTH = {
    'from August': 'ઑગસ્ટથી',
    'September-November': 'સપ્ટેમ્બર–નવેમ્બર',
    'mid-October-November': 'મધ્ય ઑક્ટોબરથી નવેમ્બર',
    'September-October': 'સપ્ટેમ્બર–ઑક્ટોબર',
    'Nomadic - no fixed month': 'ભટકતું – કોઈ નક્કી મહિનો નથી',
    'September': 'સપ્ટેમ્બર',
    'end August-September (peak October)': 'ઑગસ્ટના અંતથી સપ્ટેમ્બર (ટોચ ઑક્ટોબરમાં)',
    'end August (peak late Sep-early Oct)': 'ઑગસ્ટના અંતમાં (ટોચ સપ્ટેમ્બરના અંતથી ઑક્ટોબરની શરૂઆત)',
    'mid-September-October': 'મધ્ય સપ્ટેમ્બરથી ઑક્ટોબર',
    'mid-August-September': 'મધ્ય ઑગસ્ટથી સપ્ટેમ્બર',
    'mid-August (peak Sep-early Oct)': 'મધ્ય ઑગસ્ટ (ટોચ સપ્ટેમ્બરથી ઑક્ટોબરની શરૂઆત)',
    'September-October (south from mid-August)': 'સપ્ટેમ્બર–ઑક્ટોબર (મધ્ય ઑગસ્ટથી દક્ષિણ તરફ)',
    'September (peak end Sep-October)': 'સપ્ટેમ્બર (ટોચ સપ્ટેમ્બરના અંતથી ઑક્ટોબર)',
    'mid/end September-November': 'મધ્ય/અંત સપ્ટેમ્બરથી નવેમ્બર',
    'late September (to mid-November)': 'સપ્ટેમ્બરના અંતમાં (મધ્ય નવેમ્બર સુધી)',
    'late August-November': 'ઑગસ્ટના અંતથી નવેમ્બર',
    'Late Sept - mid Oct': 'સપ્ટેમ્બરના અંતથી મધ્ય ઑક્ટોબર',
    'August': 'ઑગસ્ટ',
    'late July-August': 'જુલાઈના અંતથી ઑગસ્ટ',
    'mid-August-mid-September': 'મધ્ય ઑગસ્ટથી મધ્ય સપ્ટેમ્બર',
    'August-September': 'ઑગસ્ટ–સપ્ટેમ્બર',
    'August-October': 'ઑગસ્ટ–ઑક્ટોબર',
    'July-September': 'જુલાઈ–સપ્ટેમ્બર',
    'mid-July (most August-September)': 'મધ્ય જુલાઈ (મોટા ભાગનાં ઑગસ્ટ–સપ્ટેમ્બર)',
    'July': 'જુલાઈ',
    'mid-July (young first half August)': 'મધ્ય જુલાઈ (બચ્ચાં ઑગસ્ટના પહેલા અર્ધમાં)',
    'early-mid July (passage late July-August)': 'જુલાઈની શરૂઆતથી મધ્ય (માર્ગી પસાર થવું જુલાઈના અંતથી ઑગસ્ટ)',
    'mid-July-August': 'મધ્ય જુલાઈથી ઑગસ્ટ',
    'August-September (adults from July)': 'ઑગસ્ટ–સપ્ટેમ્બર (પુખ્ત પક્ષીઓ જુલાઈથી)',
    'June-July': 'જૂન–જુલાઈ',
    'late June-July': 'જૂનના અંતથી જુલાઈ',
    'August (range July - early September)': 'ઑગસ્ટ (જુલાઈથી સપ્ટેમ્બરની શરૂઆત સુધી)',
    'July-August': 'જુલાઈ–ઑગસ્ટ',
    'late July-September': 'જુલાઈના અંતથી સપ્ટેમ્બર',
    'August (northern birds Sep-Oct)': 'ઑગસ્ટ (ઉત્તરનાં પક્ષીઓ સપ્ટેમ્બર–ઑક્ટોબર)',
    'October': 'ઑક્ટોબર',
    'September, peak October': 'સપ્ટેમ્બર, ટોચ ઑક્ટોબરમાં',
    'late August-September': 'ઑગસ્ટના અંતથી સપ્ટેમ્બર',
    'late August-October': 'ઑગસ્ટના અંતથી ઑક્ટોબર',
    'mid August-September': 'મધ્ય ઑગસ્ટથી સપ્ટેમ્બર',
    'Late Aug - October': 'ઑગસ્ટના અંતથી ઑક્ટોબર',
    'late August-early September': 'ઑગસ્ટના અંતથી સપ્ટેમ્બરની શરૂઆત',
    'August - mid Oct': 'ઑગસ્ટથી મધ્ય ઑક્ટોબર',
}

CONSERVATION = {
    'Least Concern (LC) – very low extinction risk': 'ઓછી ચિંતા (LC) – લુપ્ત થવાનું જોખમ ખૂબ ઓછું',
    'Near Threatened (NT) – close to qualifying as threatened': 'જોખમની નજીક (NT) – જોખમગ્રસ્ત ગણાવાની નજીક',
    'Vulnerable (VU) – high risk of extinction in the wild': 'સંવેદનશીલ (VU) – જંગલમાં લુપ્ત થવાનું ઊંચું જોખમ',
}

# Trends as shown in English, where the sheet puts two opposing words together.
TREND_EN = {
    'Stable (declining in Europe)': 'Stable worldwide',
    'Stable to increasing': 'Stable',
    'Stable (uncertain)': 'Uncertain',
}

TREND = {
    'Stable': 'સ્થિર',
    'Increasing': 'વધતી',
    'Decreasing': 'ઘટતી',
    'Stable (declining in Europe)': 'વિશ્વભરમાં સ્થિર',
    'Stable to increasing': 'સ્થિર',
    'Decreasing (slowly)': 'ઘટતી (ધીમે ધીમે)',
    'Stable (uncertain)': 'અનિશ્ચિત',
    'Decreasing (30–49% in 15 years)': 'ઘટતી (15 વર્ષમાં 30–49%)',
    'Decreasing (~25% in 3 generations)': 'ઘટતી (3 પેઢીમાં ~25%)',
    'Decreasing (rapid)': 'ઘટતી (ઝડપથી)',
    'Decreasing (locally)': 'ઘટતી (સ્થાનિક સ્તરે)',
}

# Large numbers are written in lakh (લાખ, 100,000) and crore (કરોડ, 10 million).
POPULATION = {
    '~1–2 million': '~10–20 લાખ',
    '~100,000–200,000': '~1–2 લાખ',
    '10,000–20,000 individuals (~3,000–5,000 breeding pairs)': '10,000–20,000 પક્ષીઓ (~3,000–5,000 પ્રજનન જોડી)',
    '~700,000+': '~7 લાખથી વધુ',
    '~550,000–680,000': '~5.5–6.8 લાખ',
    '~2–3 million': '~20–30 લાખ',
    '~1.5 million+': '~15 લાખથી વધુ',
    '~4.8–4.9 million': '~48–49 લાખ',
    '~3–4 million': '~30–40 લાખ',
    '5 million+': '50 લાખથી વધુ',
    '~2 million': '~20 લાખ',
    '~3–5 million': '~30–50 લાખ',
    '~0.9–1.5 million': '~9–15 લાખ',
    '~100,000–250,000': '~1–2.5 લાખ',
    '~200,000–400,000': '~2–4 લાખ',
    '17 million+ mature individuals (2025)': '1.7 કરોડથી વધુ પુખ્ત પક્ષીઓ (2025)',
    '~500,000–700,000': '~5–7 લાખ',
    '~200,000–250,000': '~2–2.5 લાખ',
    'Several million (~3–6 million)': 'ઘણા લાખ (~30–60 લાખ)',
    'Not accurately counted; Europe alone 4,000–9,000 (2016)': 'ચોક્કસ ગણતરી નથી; એકલા યુરોપમાં 4,000–9,000 (2016)',
    'Not accurately counted (est. tens of thousands)': 'ચોક્કસ ગણતરી નથી (અંદાજે ઘણા દસ હજાર)',
    '~500,000–1 million': '~5–10 લાખ',
    'Not accurately counted (est. hundreds of thousands)': 'ચોક્કસ ગણતરી નથી (અંદાજે લાખો)',
    'Several million (2 million+)': 'ઘણા લાખ (20 લાખથી વધુ)',
    '~1–3 million': '~10–30 લાખ',
    '0.7–1.2 million (420,000–960,000 mature)': '7–12 લાખ (4.2–9.6 લાખ પુખ્ત)',
    'Large (est. several million)': 'મોટી સંખ્યા (અંદાજે ઘણા લાખ)',
    '~1 million+': '~10 લાખથી વધુ',
    '~2–4 million': '~20–40 લાખ',
    '~100,000–500,000': '~1–5 લાખ',
    '~200,000–500,000': '~2–5 લાખ',
    '~0.5–1.5 million': '~5–15 લાખ',
    '450,000–585,000 mature (2025); ~634,000–805,000 total': '4.5–5.85 લાખ પુખ્ત (2025); કુલ ~6.34–8.05 લાખ',
    '~450,000': '~4.5 લાખ',
    '2–3 million breeding pairs': '20–30 લાખ પ્રજનન જોડી',
    'Not accurately counted (est. 100,000+)': 'ચોક્કસ ગણતરી નથી (અંદાજે 1 લાખથી વધુ)',
    '~1 million': '~10 લાખ',
    'Large; not accurately counted': 'મોટી સંખ્યા; ચોક્કસ ગણતરી નથી',
    '~50,000 breeding pairs': '~50,000 પ્રજનન જોડી',
    '130–230 million': '13–23 કરોડ',
    'Large (millions); not precisely counted': 'મોટી સંખ્યા (લાખો); ચોક્કસ ગણતરી નથી',
    'Large; not precisely counted': 'મોટી સંખ્યા; ચોક્કસ ગણતરી નથી',
    'Large (est. tens of millions)': 'મોટી સંખ્યા (અંદાજે કરોડો)',
    'Large; exact global count not available': 'મોટી સંખ્યા; વૈશ્વિક ચોક્કસ ગણતરી ઉપલબ્ધ નથી',
    'Large; exact count not available': 'મોટી સંખ્યા; ચોક્કસ ગણતરી ઉપલબ્ધ નથી',
    '~190 million': '~19 કરોડ',
    'Rare – only a few thousand mature individuals': 'દુર્લભ – માત્ર થોડા હજાર પુખ્ત પક્ષીઓ',
    'Large (est. several hundred thousand to ~1 million)': 'મોટી સંખ્યા (અંદાજે કેટલાક લાખથી ~10 લાખ)',
    '~50,000–60,000': '~50,000–60,000',
    '~150,000–200,000 individuals': '~1.5–2 લાખ પક્ષીઓ',
}

DIET = {
    1: 'માંસાહારી (મત્સ્યાહારી) – મુખ્યત્વે ડૂબકી મારીને પકડેલી માછલી; સાથે જળચર જીવજંતુ, કવચધારી જીવો, મૃદુકાય જીવો અને દેડકાંનાં બચ્ચાં.',
    2: 'મત્સ્યાહારી – માછલી (રોજની લગભગ 1 કિલો), છીછરા પાણીમાં સમૂહમાં માછલી પકડીને.',
    3: 'મત્સ્યાહારી – માછલી (કાર્પ, મલેટ વગેરે); ક્યારેક કવચધારી જીવો અને નાનાં જળપક્ષીઓ.',
    4: 'સર્વભક્ષી/બધું ખાનાર – જીવજંતુ (તીડ, ભૃંગ), અળસિયાં, દેડકા, સરીસૃપ, નાનાં સસ્તન પ્રાણીઓ, માછલી.',
    5: 'ગાળીને ખાનાર – બ્રાઇન શ્રિમ્પ, નાના કવચધારી જીવો, મૃદુકાય જીવો, જીવજંતુની ઇયળો, શેવાળ, બીજ.',
    6: 'ગાળીને ખાનાર – મુખ્યત્વે નીલ-હરિત શેવાળ (સ્પિરુલિના) અને ડાયટમ.',
    7: 'શાકાહારી – ઘાસ, સેજ, મૂળ, અનાજ, જળચર વનસ્પતિ; ખેતરોના પાકમાં ચરે છે.',
    8: 'સર્વભક્ષી – ઘાસ, બીજ, અનાજ, જળચર વનસ્પતિ ઉપરાંત જીવજંતુ, મૃદુકાય જીવો, કવચધારી જીવો, નાની માછલી.',
    9: 'સર્વભક્ષી – બીજ, અનાજ, જળચર વનસ્પતિ, જળચર જીવજંતુ, કવચધારી જીવો, મૃદુકાય જીવો; પાણીમાં ઊંધા થઈને ખોરાક શોધે છે.',
    10: 'સર્વભક્ષી – બીજ અને જળચર વનસ્પતિ; પ્રજનન ઋતુમાં જીવજંતુ, મૃદુકાય અને કવચધારી જીવો.',
    11: 'સર્વભક્ષી/ગાળીને ખાનાર – પ્લાન્કટન, નાના કવચધારી જીવો, મૃદુકાય જીવો, બીજ (ચમચા જેવી ચાંચ).',
    12: 'સર્વભક્ષી – જળચર જીવજંતુ, મૃદુકાય જીવો, કવચધારી જીવો, દેડકાંનાં બચ્ચાં, બીજ અને વનસ્પતિ.',
    13: 'શાકાહારી – ઘાસ અને ઈલગ્રાસ ચરે છે, જળચર વનસ્પતિ, શેવાળ; થોડાં બીજ.',
    14: 'મુખ્યત્વે શાકાહારી – પાણીમાં ડૂબેલી જળચર વનસ્પતિ અને શેવાળ; થોડાં બીજ અને જીવજંતુ.',
    15: 'સર્વભક્ષી – જળચર વનસ્પતિ, મૂળ, બીજ માટે ડૂબકી મારે છે; સાથે મૃદુકાય, કવચધારી જીવો, જીવજંતુ, નાની માછલી.',
    16: 'સર્વભક્ષી – મૃદુકાય જીવો, કવચધારી જીવો, જીવજંતુ, વનસ્પતિ અને બીજ માટે ડૂબકી મારે છે.',
    17: 'સર્વભક્ષી – જળચર વનસ્પતિ અને બીજ, જીવજંતુ, મૃદુકાય જીવો, કવચધારી જીવો, નાની માછલી.',
    18: 'મુખ્યત્વે શાકાહારી – જળચર વનસ્પતિ (જેમ કે સ્ટોનવોર્ટ), મૂળ, બીજ; થોડાં જીવજંતુ.',
    19: 'સર્વભક્ષી – બીજ, અનાજ, જળચર વનસ્પતિ, જીવજંતુ, કૃમિ, ગોકળગાય, કવચધારી જીવો.',
    20: 'સર્વભક્ષી – અનાજ (મકાઈ, ઘઉં), કંદ, બીજ, બેરી, જીવજંતુ, કૃમિ, નાનાં પૃષ્ઠવંશી પ્રાણીઓ.',
    21: 'સર્વભક્ષી – બીજ, અનાજ, કૂંપળો, જીવજંતુ, નાનાં સરીસૃપ અને ઉભયજીવી પ્રાણીઓ.',
    22: 'સર્વભક્ષી – મુખ્યત્વે જળચર વનસ્પતિ અને શેવાળ; સાથે અપૃષ્ઠવંશી જીવો, નાની માછલી, ઈંડાં.',
    23: 'સર્વભક્ષી – જળચર જીવજંતુ અને તેની ઇયળો, ગોકળગાય, નાના કવચધારી જીવો, બીજ, વનસ્પતિની કૂંપળો.',
    24: 'કીટભક્ષી – છીછરા ભીના કાદવમાં ભૃંગ, માખીઓ, અન્ય કીટકો અને અપૃષ્ઠવંશી જીવો.',
    25: 'કીટભક્ષી/અપૃષ્ઠવંશી જીવો ખાનાર – કિનારે દરિયાઈ કૃમિ, જીવજંતુ, કવચધારી જીવો, મૃદુકાય જીવો.',
    26: 'સર્વભક્ષી – જીવજંતુ, કૃમિ, કવચધારી જીવો, મૃદુકાય જીવો, નાનાં બેરી અને બીજ.',
    27: 'માંસાહારી – ઉપર વળેલી ચાંચ ફેરવીને પકડેલા જળચર અપૃષ્ઠવંશી જીવો (કવચધારી, જીવજંતુ, કૃમિ).',
    28: 'કીટભક્ષી – અળસિયાં, જીવજંતુની ઇયળો, કવચધારી જીવો, થોડાં બીજ; નરમ કાદવમાં ચાંચ ઉતારીને શોધે છે.',
    29: 'કીટભક્ષી – પાણીના કિનારે જીવજંતુ, નાના કવચધારી જીવો, મૃદુકાય જીવો, કૃમિ.',
    30: 'અપૃષ્ઠવંશી જીવો ખાનાર – કૃમિ, મૃદુકાય જીવો, કવચધારી જીવો, જીવજંતુની ઇયળો; કાદવિયા મેદાનમાં ચાંચ ઉતારીને શોધે છે.',
    31: 'કીટભક્ષી – જળચર જીવજંતુ અને ઇયળો, કૃમિ, નાના કવચધારી જીવો, ગોકળગાય.',
    32: 'માંસાહારી – જળચર જીવજંતુ, કવચધારી જીવો, કૃમિ, નાના મૃદુકાય જીવો, દેડકાંનાં બચ્ચાં, નાની માછલી.',
    33: 'કીટભક્ષી – કાદવમાંથી વીણેલા નાના અપૃષ્ઠવંશી જીવો (માખીઓ, ભૃંગ, કવચધારી જીવો, કૃમિ).',
    34: 'કીટભક્ષી – માખીઓ, ભૃંગ, મચ્છર જેવા કીટકોની ઇયળો, અન્ય નાના જળચર અપૃષ્ઠવંશી જીવો; થોડાં બીજ.',
    35: 'અપૃષ્ઠવંશી જીવો ખાનાર – કાદવિયા મેદાનમાંથી કૃમિ, મૃદુકાય જીવો, કવચધારી જીવો, જીવજંતુની ઇયળો.',
    36: 'સર્વભક્ષી – જીવજંતુ, ઇયળો, કૃમિ, કવચધારી જીવો, મૃદુકાય જીવો; શિયાળામાં બીજ અને ડાંગરના દાણા.',
    37: 'માંસાહારી – જળચર જીવજંતુ, કવચધારી જીવો, નાની માછલી અને દેડકાંનાં બચ્ચાં; પાણીમાં ચાલે અને તરે છે.',
    38: 'માંસાહારી – નાની માછલી, કવચધારી જીવો, જીવજંતુ, કૃમિ, મૃદુકાય જીવો, દેડકાંનાં બચ્ચાં.',
    39: 'અપૃષ્ઠવંશી જીવો ખાનાર – કૃમિ, કવચધારી જીવો, મૃદુકાય જીવો, જીવજંતુ; કાદવમાં ચાંચ ઉતારીને શોધે છે.',
    40: 'કીટભક્ષી/અપૃષ્ઠવંશી જીવો ખાનાર – જીવજંતુની ઇયળો, કૃમિ, મૃદુકાય જીવો; શિયાળામાં બીજ અને ડાંગરના દાણા.',
    41: 'માંસાહારી – કૃમિ, કરચલા, ઝીંગા, મૃદુકાય જીવો, જીવજંતુ; ક્યારેક બેરી.',
    42: 'સર્વભક્ષી – કવચધારી જીવો, મૃદુકાય જીવો, જીવજંતુ માટે પથ્થર/દરિયાઈ શેવાળ ઉથલાવે છે; ઈંડાં, મરેલા પ્રાણીઓનું માંસ.',
    43: 'સર્વભક્ષી/મડદાખોર – જીવજંતુ, અળસિયાં, નાની માછલી, કવચધારી જીવો; વધેલું ખાવાનું અને અનાજ.',
    44: 'સર્વભક્ષી – માછલી, જીવજંતુ, કવચધારી જીવો, મૃદુકાય જીવો; વધેલું ખાવાનું અને મરેલા પ્રાણીઓનું માંસ.',
    45: 'સર્વભક્ષી/મડદાખોર – માછલી, કવચધારી જીવો, મૃદુકાય જીવો, જીવજંતુ, ઈંડાં, બચ્ચાં, કચરો.',
    46: 'કીટભક્ષી – પાણી ઉપર ઊડતા જીવજંતુ; સાથે દેડકાંનાં બચ્ચાં અને નાની માછલી.',
    47: 'માંસાહારી – જીવજંતુ (હવામાં પકડેલાં), ગરોળી, દેડકા, કરચલા, નાની માછલી, ઉંદર; ભાગ્યે જ ડૂબકી મારે છે.',
    48: 'મત્સ્યાહારી – ઊંચેથી ઝંપલાવીને પકડેલી માછલી.',
    49: 'કીટભક્ષી – જમીન પર પકડેલાં જીવજંતુ અને કરોળિયા; થોડાં બીજ.',
    50: 'કીટભક્ષી – નદીકિનારાના/જળચર જીવજંતુ, ઇયળો, નાના મૃદુકાય જીવો.',
    51: 'કીટભક્ષી – માખીઓ, ભૃંગ, અન્ય જીવજંતુ, કરોળિયા; થોડાં બીજ.',
    52: 'કીટભક્ષી – માખીઓ, ભૃંગ અને અન્ય જીવજંતુ (ઘણી વાર ઢોરથી ઉડાડાયેલા), કરોળિયા.',
    53: 'માંસાહારી – નાનાં સસ્તન પ્રાણીઓ, જળપક્ષીઓ અને તેમનાં બચ્ચાં, ઈંડાં, દેડકા, જીવજંતુ, મરેલા પ્રાણીઓનું માંસ.',
    54: 'સર્વભક્ષી – તીડ, ખડમાકડી અને અન્ય જીવજંતુ; ફળ (શેતૂર), બીજ, ફૂલનો રસ.',
    55: 'કીટભક્ષી/માંસાહારી – સપાટી પરથી ઉપાડેલાં જીવજંતુ, દેડકાંનાં બચ્ચાં, દેડકા, નાની માછલી.',
    56: 'કીટભક્ષી – ઊડતાં ઊડતાં પકડેલા જીવજંતુ.',
    57: 'માંસાહારી – નાનાં સસ્તન પ્રાણીઓ, જળપક્ષીઓ અને અન્ય પક્ષીઓ, દેડકા, સરીસૃપ, મરેલા પ્રાણીઓનું માંસ.',
    58: 'કીટભક્ષી – જળચર જીવજંતુ અને ઇયળો, કૃમિ, નાના કવચધારી જીવો, ગોકળગાય.',
    59: 'શાકાહારી – ઘાસ, સેજ, જવ, ઘઉં, ડાંગર અને અન્ય પાક; થોડા અપૃષ્ઠવંશી જીવો.',
    60: 'માંસાહારી – નાનાં સસ્તન પ્રાણીઓ (ઉંદર જેવા), નાનાં પક્ષીઓ, ગરોળી, મોટા જીવજંતુ.',
}


def distance(en):
    """'about 3,400 km (rough, straight line)' -> Gujarati."""
    m = re.match(r'^(about |~)?([\d,]+) km \((.*)\)$', en.strip())
    if not m:
        raise KeyError(en)
    pre = 'લગભગ ' if m.group(1) == 'about ' else ('~' if m.group(1) else '')
    note = {
        'rough, straight line': 'અંદાજિત, સીધી રેખામાં',
        'measured': 'માપેલું',
        'within Gujarat': 'ગુજરાતની અંદર',
    }[m.group(3)]
    return f'{pre}{m.group(2)} કિમી ({note})'


def about(en, name_gu, loc_gu):
    """Translates the 'In simple words' text, which follows three patterns."""
    status = STATUS[re.search(r'calls it: (.*)\.$', en).group(1)]
    # No source notes (eBird counts, bird-list wording): only facts about the bird.
    tail = f' તે અહીં આવે છે: {loc_gu}. તે {status} છે.'
    if 'in all months' in en:
        return f'{name_gu} નળ સરોવરમાં બધા મહિનાઓમાં જોવા મળે છે.' + tail
    if 'has no clear winter arrival' in en:
        return f'{name_gu} માટે નળ સરોવરમાં શિયાળાનું સ્પષ્ટ આગમન નથી.' + tail
    m = re.search(r'first seen at Nal Sarovar in (\w+) and is regular from (\w+)', en)
    return (
        f'{name_gu} નળ સરોવરમાં સૌપ્રથમ {MONTHS[m.group(1)]}માં જોવા મળે છે અને '
        f'{MONTHS[m.group(2)]}થી નિયમિત જોવા મળે છે.' + tail
    )


def fun_fact(resident, dist_gu_short, start_gu):
    if resident:
        return 'તે આખું વર્ષ નળ સરોવરમાં રહે છે.'
    return (
        f'તે નળ સરોવર પહોંચવા {dist_gu_short} અંતર કાપે છે. '
        f'વતનથી નીકળવાનો સમય: {start_gu}.'
    )


# ---------------------------------------------------------------------------
# "In simple words" without source notes, and the size/weight texts
# ---------------------------------------------------------------------------

def clean_about(en):
    """English description with no eBird counts and no 'bird list' source."""
    s = re.sub(r'\s*\((?:\d[\d,]*) eBird records?(?:;[^)]*)?\)', '', en)
    s = s.replace('It comes from: Colder', 'It comes from colder')
    s = s.replace('It comes from: ', 'It comes from ')
    m = re.search(r'Gujarat bird list calls it: (.*?)\.\s*$', s)
    if m:
        st = m.group(1)
        art = 'an' if st[0].upper() in 'AEIOU' else 'a'
        s = s[:m.start()] + f'It is {art} {st[0].lower() + st[1:]}.'
    # No opposing words side by side ("common to uncommon").
    s = s.replace('It is a common to uncommon winter visitor.', 'It is a winter visitor.')
    s = s.replace('It is an uncommon to common resident and local migrant.',
                  'It is a resident that also moves around nearby areas.')
    return s.strip()


UNIT_WORDS = [
    ('standing height', 'ઊભી ઊંચાઈ'), ('before migration', 'સ્થળાંતર પહેલાં'),
    ('nominate race', 'મુખ્ય ઉપજાતિ'), ('incl. tail', 'પૂંછડી સહિત'),
    ('wingspan', 'પાંખોનો ફેલાવો'), ('Length', 'લંબાઈ'), ('length', 'લંબાઈ'),
    ('Height', 'ઊંચાઈ'), ('height', 'ઊંચાઈ'), ('Male', 'નર'), ('male', 'નર'),
    ('female', 'માદા'), ('About', 'આશરે'), ('average', 'સરેરાશ'),
    ('Average', 'સરેરાશ'), ('avg', 'સરેરાશ'), ('lean', 'દુબળું'),
]


def measure(en):
    """Translates the Height/Size and Weight texts (numbers stay as they are)."""
    s = en
    s = re.sub(r'\(up to ([^)]*)\)', r'(\1 સુધી)', s)
    for a, b in UNIT_WORDS:
        s = re.sub(r'(?<![A-Za-z])' + re.escape(a) + r'(?![A-Za-z])', b, s)
    s = re.sub(r'(?<=\d)\s*cm\b', ' સેમી', s)
    s = re.sub(r'(?<=\d)\s*kg\b', ' કિગ્રા', s)
    s = re.sub(r'(?<=\d)\s*g\b', ' ગ્રામ', s)
    s = re.sub(r'(?<=\d)\s*m\b', ' મી', s)
    s = re.sub(r'\)\s+to\s+', ') થી ', s)
    s = re.sub(r'\s+to\s+(?=[~\d])', ' થી ', s)
    return s


# ---------------------------------------------------------------------------
# World population: digits only ("approx." where it is an estimate)
# ---------------------------------------------------------------------------

# Texts with no usable figure in the sheet, written as digits. The first group
# turns the sheet's own words into numbers ("tens of thousands" = 10,000 to
# 90,000). The second group had no figure at all, so a cautious lower bound
# from general knowledge is used; please check these.
POP_FIXED = {
    'Several million (~3–6 million)': 'approx. 3,000,000–6,000,000',
    'Not accurately counted; Europe alone 4,000–9,000 (2016)': 'approx. 4,000–9,000 (Europe only, 2016)',
    'Not accurately counted (est. tens of thousands)': 'approx. 10,000–90,000',
    'Not accurately counted (est. hundreds of thousands)': 'approx. 100,000–900,000',
    'Several million (2 million+)': 'approx. 2,000,000+',
    'Large (est. several million)': 'approx. 3,000,000+',
    'Not accurately counted (est. 100,000+)': 'approx. 100,000+',
    'Large (est. tens of millions)': 'approx. 10,000,000–90,000,000',
    'Rare – only a few thousand mature individuals': 'approx. 2,000–5,000 mature individuals',
    'Large (est. several hundred thousand to ~1 million)': 'approx. 300,000–1,000,000',
    # no figure in the sheet: lower bounds
    'Large; not accurately counted': 'approx. 1,000,000+',
    'Large (millions); not precisely counted': 'approx. 1,000,000+',
    'Large; not precisely counted': 'approx. 1,000,000+',
    'Large; exact global count not available': 'approx. 100,000+',
    'Large; exact count not available': 'approx. 100,000+',
}


def _expand(m):
    def num(x):
        if ',' in x:  # already a full number, e.g. 500,000
            return x
        v = round(float(x) * 1_000_000)
        return f'{v:,}'
    a, b = m.group(1), m.group(2)
    return num(a) + ('–' + num(b) if b else '')


def pop_en(en):
    """World population as digits. Estimates (~) become 'approx.'."""
    en = en.strip()
    if en in POP_FIXED:
        return POP_FIXED[en]
    s = re.sub(r'(\d[\d.,]*)(?:–(\d[\d.,]*))?\s*million', _expand, en)
    s = s.replace('~', 'approx. ')
    return re.sub(r'\s+', ' ', s).strip()


def _indian(m):
    n = m.group(0).replace(',', '')
    if len(n) <= 3 or not n.isdigit() or (',' not in m.group(0) and len(n) == 4):
        return m.group(0)  # small numbers and years stay as they are
    head, tail = n[:-3], n[-3:]
    parts = []
    while len(head) > 2:
        parts.insert(0, head[-2:])
        head = head[:-2]
    if head:
        parts.insert(0, head)
    return ','.join(parts + [tail])


def pop_gu(en):
    """The same digits for Gujarati readers (lakh/crore comma grouping)."""
    s = pop_en(en)
    s = re.sub(r'\d[\d,]*', _indian, s)
    for a, b in [('approx.', 'આશરે'), ('individuals', 'પક્ષીઓ'),
                 ('breeding pairs', 'પ્રજનન જોડી'), ('mature', 'પુખ્ત'),
                 ('total', 'કુલ'), ('Europe only', 'ફક્ત યુરોપમાં')]:
        s = s.replace(a, b)
    return s
