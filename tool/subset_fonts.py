"""Regenerate with Python and fonttools==4.61.1. Run from repository root."""
import base64
import hashlib
import io
import json
import textwrap
import urllib.request
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

SOURCES = {
    'JP': ('Japanese', '68a3fc98800b2a27b371f2fb79991daf3633bd89309d4ffaa6946fd587f375b5'),
    'SC': ('SimplifiedChinese', '2c76254f6fc379fddfce0a7e84fb5385bb135d3e399294f6eeb6680d0365b74b'),
}


def characters():
    chars = set()
    for path in Path('lib').rglob('*.dart'):
        chars.update(path.read_text(encoding='utf8'))
    for path in Path('assets').rglob('*.json'):
        chars.update(json.dumps(json.loads(path.read_text(encoding='utf8')), ensure_ascii=False))
    return {ord(c) for c in chars if ord(c) >= 32}


for region, (folder, digest) in SOURCES.items():
    url = f'https://raw.githubusercontent.com/notofonts/noto-cjk/Sans2.004/Sans/OTF/{folder}/NotoSansCJK{region.lower()}-Regular.otf'
    with urllib.request.urlopen(url, timeout=120) as response:
        data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(url)
    font = TTFont(io.BytesIO(data), recalcTimestamp=False)
    wanted = characters()
    # Include printable Latin, tone marks, kana and punctuation for typed searches.
    for low, high in [(32, 591), (768, 879), (8192, 8303), (12288, 12543)]:
        wanted.update(i for i in range(low, high + 1) if i in font.getBestCmap())
    options = subset.Options()
    options.layout_features = ['kern', 'mark', 'mkmk']
    options.name_IDs += [0, 13, 14]
    sub = subset.Subsetter(options)
    sub.populate(unicodes=wanted)
    sub.subset(font)
    out = io.BytesIO()
    font.save(out)
    cmap = TTFont(io.BytesIO(out.getvalue())).getBestCmap()
    missing = wanted.difference(cmap)
    if missing:
        raise ValueError(sorted(missing))
    payload = base64.b64encode(out.getvalue()).decode('ascii')
    Path(f'tool/fonts/{region}.b64').write_text(textwrap.fill(payload, 100) + '\n', encoding='ascii')
    print(region, len(cmap), len(out.getvalue()))
