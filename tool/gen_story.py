"""Regenerates assets/story/*.json. Content is hand-written (no third-party data).

A story is a trip told in chapters. Each chapter is a short scene in English and a
few spoken lines. The lines are looked up in the lesson courses by their reading
(Japanese) or text (Mandarin), so every line matches a lesson item and already has
a recorded clip. A chapter opens once enough lessons are finished in that language.
"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))
LESSONS = os.path.join(HERE, '..', 'assets', 'lessons')
OUT = os.path.join(HERE, '..', 'assets', 'story')


def lookup(lang):
    """Every lesson item of a language, by reading (ja) or by text (zh)."""
    found = {}
    for name in sorted(os.listdir(LESSONS)):
        with open(os.path.join(LESSONS, name), encoding='utf-8') as f:
            course = json.load(f)
        if course['lang'] != lang:
            continue
        for unit in course['units']:
            for item in unit['items']:
                found.setdefault(item['reading'] if lang == 'ja' else item['front'], item)
    return found


def build(lang, title, intro, chapters):
    items = lookup(lang)
    out = {"lang": lang, "title": title, "intro": intro, "chapters": []}
    for i, (unlock_at, ch_title, scene, lines) in enumerate(chapters, 1):
        built = []
        for who, key in lines:
            item = items[key]
            built.append({"who": who, "native": item["front"], "reading": item["reading"],
                          "meaning": item["meaning"]})
        out["chapters"].append({"id": f"{lang}{i}", "title": ch_title, "unlockAt": unlock_at,
                                "scene": scene, "lines": built})
    return out


JA = build('ja', 'A week in Tokyo',
    'Mike has just landed in Japan to stay with a friend, Aki. Each chapter opens as you finish more lessons, '
    'and uses sentences you meet in the Everyday sentences path.',
    [
        (3, 'Landing',
         'Mike lands at Haneda airport, tired and nervous. A woman holds a sign with his name. This is Aki, '
         'his friend\'s sister, and the first real Japanese conversation of the trip.',
         [('Aki', 'hajimemashite'), ('Mike', 'watashi wa maiku desu'), ('Aki', 'onamae wa nan desu ka'),
          ('Mike', 'amerika kara kimashita'), ('Mike', 'yoroshiku onegaishimasu')]),
        (8, 'What is this?',
         'At the airport shop Mike points at things he cannot name. Aki helps, and he finds the toilet at last.',
         [('Mike', 'kore wa nan desu ka'), ('Aki', 'sore wa hon desu'), ('Mike', 'kore wa ikura desu ka'),
          ('Mike', 'toire wa doko desu ka'), ('Aki', 'koko desu')]),
        (15, 'Which day is it?',
         'On the train Mike loses track of time. What day is it, and what time? Aki is patient.',
         [('Mike', 'ima nanji desu ka'), ('Mike', 'kyou wa nanyoubi desu ka'),
          ('Aki', 'ashita wa nichiyoubi desu'), ('Mike', 'hai, sou desu')]),
        (24, 'Hungry and thirsty',
         'After the long flight Mike is starving. He asks for what he needs, one small sentence at a time.',
         [('Mike', 'onaka ga sukimashita'), ('Mike', 'nodo ga kawakimashita'), ('Mike', 'mizu o kudasai'),
          ('Mike', 'koohii o onegaishimasu'), ('Mike', 'kore o kudasai')]),
        (34, 'Dinner out',
         'Aki takes Mike to a small restaurant near her flat. This is his first meal ordered in Japanese.',
         [('Mike', 'menyuu o kudasai'), ('Aki', 'itadakimasu'), ('Mike', 'oishikatta desu'),
          ('Mike', 'okaikei o onegaishimasu'), ('Aki', 'gochisousama deshita')]),
        (46, 'Lost',
         'Alone for the first time, Mike takes a wrong turn. No Aki, no map. He asks a stranger the way, then hails a taxi for the last stretch.',
         [('Mike', 'michi ni mayoimashita'), ('Mike', 'eki wa doko desu ka'),
          ('Stranger', 'massugu itte kudasai'), ('Stranger', 'hidari ni magatte kudasai'),
          ('Mike', 'koko de tomete kudasai')]),
        (60, 'Say it again, slowly',
         'At the station a clerk speaks fast. Mike takes a breath and asks for help the polite way.',
         [('Mike', 'mou ichido onegaishimasu'), ('Mike', 'yukkuri onegaishimasu'),
          ('Mike', 'eigo ga wakarimasu ka'), ('Mike', 'nihongo ga sukoshi hanasemasu'),
          ('Mike', 'tasukete kudasai'), ('Clerk', 'daijoubu desu')]),
        (76, 'Goodbye, Tokyo',
         'The week is over. Aki and Mike say goodbye at the airport, and Mike notices he did it all in Japanese.',
         [('Aki', 'ogenki desu ka'), ('Mike', 'genki desu, arigatou'), ('Mike', 'tanoshikatta desu'),
          ('Aki', 'oyasuminasai'), ('Aki', 'mata ashita'), ('Mike', 'sayounara')]),
    ])

ZH = build('zh', 'A week in Beijing',
    'Mark has just landed in China to stay with a friend, Lin. Each chapter opens as you finish more lessons, '
    'and uses sentences you meet in the Everyday sentences path.',
    [
        (3, 'Landing',
         'Mark lands in Beijing, tired and nervous. A woman holds a sign with his name. This is Lin, his friend\'s '
         'sister, and the first real Mandarin conversation of the trip.',
         [('Lin', '很高兴认识你'), ('Mark', '我叫马克'), ('Lin', '你叫什么名字'), ('Mark', '我是美国人'),
          ('Lin', '你是哪国人')]),
        (7, 'What is this?',
         'At the airport shop Mark points at things he cannot name. Lin helps, and he finds the toilet at last.',
         [('Mark', '这是什么'), ('Lin', '那是书'), ('Mark', '这个多少钱'), ('Mark', '厕所在哪里'),
          ('Lin', '对，是的')]),
        (12, 'Which day is it?',
         'In the taxi Mark loses track of time. What day is it, and what time? Lin is patient.',
         [('Mark', '现在几点'), ('Mark', '今天星期几'), ('Lin', '明天是星期日'), ('Lin', '我在这里'),
          ('Mark', '他是谁')]),
        (19, 'Hungry and thirsty',
         'After the long flight Mark is starving. He asks for what he needs, one small sentence at a time.',
         [('Mark', '我饿了'), ('Mark', '我渴了'), ('Mark', '我要水'), ('Mark', '请给我咖啡'),
          ('Mark', '我要这个')]),
        (27, 'Dinner out',
         'Lin takes Mark to a small restaurant near her flat. This is his first meal ordered in Mandarin.',
         [('Mark', '请给我菜单'), ('Mark', '我想吃面条'), ('Lin', '不要辣'), ('Mark', '很好吃'),
          ('Mark', '买单')]),
        (36, 'Lost',
         'Alone for the first time, Mark takes a wrong turn. No Lin, no map. He asks a stranger the way, then hails a taxi for the last stretch.',
         [('Mark', '我迷路了'), ('Mark', '地铁站在哪里'), ('Stranger', '一直走'), ('Stranger', '左转'),
          ('Mark', '请停在这里')]),
        (46, 'Say it again, slowly',
         'At the station a clerk speaks fast. Mark takes a breath and asks for help the polite way.',
         [('Mark', '请再说一遍'), ('Mark', '请说慢一点'), ('Mark', '你会说英语吗'),
          ('Mark', '我会说一点中文'), ('Mark', '请帮帮我'), ('Clerk', '没问题')]),
        (58, 'Goodbye, Beijing',
         'The week is over. Lin and Mark say goodbye at the airport, and Mark notices he did it all in Mandarin.',
         [('Lin', '你好吗'), ('Mark', '我很好，谢谢'), ('Mark', '玩得很开心'), ('Lin', '晚安'),
          ('Lin', '明天见'), ('Mark', '再见')]),
    ])

os.makedirs(OUT, exist_ok=True)
for story in (JA, ZH):
    with open(os.path.join(OUT, story['lang'] + '.json'), 'w', encoding='utf-8') as f:
        json.dump(story, f, ensure_ascii=False, indent=1)
        f.write('\n')
    n = sum(len(c['lines']) for c in story['chapters'])
    print(story['lang'], len(story['chapters']), 'chapters', n, 'lines')
