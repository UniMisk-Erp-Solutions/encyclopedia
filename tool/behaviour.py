# Behaviour details for the 60 birds (activity pattern, foraging technique,
# social behavior, nest and eggs, ecological role, best time to spot), in English
# and Gujarati. The text comes from the project Excel (Nal_Sarovar_60_Updated_
# Behaviour_Details_v3.xlsx, columns AB to AM) and is kept in behaviour.json.
# Written from general knowledge, not checked against a source.
import json, os

_DATA = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'behaviour.json'), encoding='utf-8'))
for _n in range(1, 61):
    for _k in ('activity', 'foraging', 'social', 'nest', 'role', 'best'):
        _en, _gu = _DATA[str(_n)][_k]
        assert _en and _gu, (_n, _k)


def get(n):
    """The six fields for bird n as (english, gujarati) pairs."""
    return {k: tuple(v) for k, v in _DATA[str(n)].items()}
