"""First kanji for the Japanese reading path, appended as its own course (ja_kanji_course).

A unit is (id, title, intro, kanji, words). A kanji is (kanji, romaji, kana, meaning, hint): romaji is
the reading quizzed, kana says how a voice should read it (clips use it, since a lone kanji is
ambiguous). A word is (text, romaji, meaning, kana). Words may use only kanji taught so far plus kana.
"""

UNITS = [
 ("k_numbers_1", "Numbers 1 to 5", [
   "Kanji are characters that came from China. Each stands for an idea, and most have more than one reading.",
   "Two kinds of reading matter: the Chinese-style one (on) used in compounds, and the Japanese one (kun) used alone. Here we learn the reading you meet first, and mention the others.",
   "The first five are simple lines you can count, just like in Mandarin.",
  ], [
   ("一", "ichi", "いち", "one", "One line. Also read hito(tsu) when counting things."),
   ("二", "ni", "に", "two", "Two lines. Also futa(tsu)."),
   ("三", "san", "さん", "three", "Three lines. Also mit(tsu)."),
   ("四", "yon", "よん", "four", "A box with legs. Read yon, or shi as in 四月 (April)."),
   ("五", "go", "ご", "five", "A shape between two bars. Also itsu(tsu)."),
  ], []),
 ("k_numbers_2", "Numbers 6 to 10", [
   "Five more. Bigger numbers are built from pieces, so 十一 is ten-one, eleven.",
  ], [
   ("六", "roku", "ろく", "six", "Like a hat over two legs. Also mut(tsu)."),
   ("七", "nana", "なな", "seven", "A line crossed by a hooked stroke. Also read shichi."),
   ("八", "hachi", "はち", "eight", "Two strokes spreading apart, like a hill. Also yat(tsu)."),
   ("九", "kyuu", "きゅう", "nine", "Like a bent arm. Also read ku."),
   ("十", "juu", "じゅう", "ten", "A plain cross. Also too."),
  ], [
   ("十一", "juuichi", "eleven", "じゅういち"), ("十二", "juuni", "twelve", "じゅうに"),
   ("二十", "nijuu", "twenty", "にじゅう"), ("三十", "sanjuu", "thirty", "さんじゅう"),
   ("五十", "gojuu", "fifty", "ごじゅう"), ("九十", "kyuujuu", "ninety", "きゅうじゅう"),
  ]),
 ("k_numbers_3", "Hundreds, thousands, yen", [
   "Larger numbers, and the yen. Some hundreds change their sound: 300 is さんびゃく and 600 is ろっぴゃく.",
   "Counting jumps at 10,000: 一万 (ichiman) is one ten-thousand, and 十万 is a hundred thousand.",
  ], [
   ("百", "hyaku", "ひゃく", "hundred", "A one over 白 (white). 300 is sanbyaku, 600 roppyaku, 800 happyaku."),
   ("千", "sen", "せん", "thousand", "Like a person with a hat. 千円 is 1,000 yen."),
   ("万", "man", "まん", "ten thousand", "Counting in Japanese jumps at 10,000: 一万 is ichiman."),
   ("円", "en", "えん", "yen, circle", "The yen. It also means a circle."),
   ("年", "nen", "ねん", "year", "A long stroke down the middle. Also read toshi."),
  ], [
   ("三百", "sanbyaku", "three hundred", "さんびゃく"), ("六百", "roppyaku", "six hundred", "ろっぴゃく"),
   ("八百", "happyaku", "eight hundred", "はっぴゃく"), ("千円", "sen'en", "one thousand yen", "せんえん"),
   ("五万", "goman", "fifty thousand", "ごまん"), ("一万円", "ichimanen", "ten thousand yen", "いちまんえん"),
  ]),
 ("k_days_1", "Sun, moon, fire, water, tree", [
   "The days of the week are named after these five and two more. 日曜日 is sun day: Sunday.",
   "Here we learn the Chinese-style readings used in the day names: nichi, getsu, ka, sui, moku. Their Japanese readings (hi, tsuki, hi, mizu, ki) are in the hints.",
  ], [
   ("日", "nichi", "にち", "sun, day", "A box with a line across: the sun. Also hi, and ka in dates like 二日."),
   ("月", "getsu", "げつ", "moon, month", "A crescent moon with two lines inside. Also tsuki."),
   ("火", "ka", "か", "fire", "Flames flicker up from a fire. Also hi."),
   ("水", "sui", "すい", "water", "A stream with drops splashing off both sides. Also mizu."),
   ("木", "moku", "もく", "tree, wood", "A tree: trunk, branches and roots. Also ki."),
  ], [
   ("一月", "ichigatsu", "January", "いちがつ"), ("二月", "nigatsu", "February", "にがつ"),
   ("十二月", "juunigatsu", "December", "じゅうにがつ"), ("一日", "tsuitachi", "the first of the month", "ついたち"),
   ("五日", "itsuka", "the fifth of the month", "いつか"), ("十日", "tooka", "the tenth of the month", "とおか"),
  ]),
 ("k_days_2", "Days of the week", [
   "Add 金, 土 and 曜, and you can write every day of the week: 月曜日 is moon-weekday-day, Monday.",
   "今 means now or this, and 毎 means every: 今日 is today, 毎日 is every day.",
  ], [
   ("金", "kin", "きん", "gold, money", "A roof over nuggets in the ground. Also kane."),
   ("土", "do", "ど", "earth, soil", "A plant growing up out of the ground. Also tsuchi."),
   ("曜", "you", "よう", "day of the week", "Only used in the day names. Sun 日 on the left."),
   ("今", "kon", "こん", "now, this", "A roof over a short stroke. Also ima."),
   ("毎", "mai", "まい", "every", "Seen in 毎日 (every day) and 毎月 (every month)."),
  ], [
   ("日曜日", "nichiyoubi", "Sunday", "にちようび"), ("月曜日", "getsuyoubi", "Monday", "げつようび"),
   ("火曜日", "kayoubi", "Tuesday", "かようび"), ("水曜日", "suiyoubi", "Wednesday", "すいようび"),
   ("木曜日", "mokuyoubi", "Thursday", "もくようび"), ("金曜日", "kinyoubi", "Friday", "きんようび"),
   ("土曜日", "doyoubi", "Saturday", "どようび"), ("今日", "kyou", "today", "きょう"),
   ("毎日", "mainichi", "every day", "まいにち"), ("今年", "kotoshi", "this year", "ことし"),
   ("今月", "kongetsu", "this month", "こんげつ"),
  ]),
 ("k_nature", "Mountain, river, field", [
   "Many early kanji started as pictures. These five still look a little like what they mean.",
  ], [
   ("山", "yama", "やま", "mountain", "Three peaks. Also san, as in 富士山."),
   ("川", "kawa", "かわ", "river", "Three flowing lines. Sometimes read gawa in names."),
   ("田", "ta", "た", "rice field", "A field divided into four plots. Also den."),
   ("花", "hana", "はな", "flower", "A plant on top and a changing shape below. Also ka."),
   ("雨", "ame", "あめ", "rain", "Drops falling from under a cloud. Also u."),
  ], [
   ("火山", "kazan", "volcano", "かざん"), ("花火", "hanabi", "fireworks", "はなび"),
   ("山川", "yamakawa", "mountains and rivers", "やまかわ"), ("水田", "suiden", "rice paddy", "すいでん"),
  ]),
 ("k_body", "Person, mouth, eye, hand, ear", [
   "Parts of the body keep their picture shape. 人 is a person walking, 口 is an open mouth.",
   "Counting people uses 人: 一人 (hitori) is one person and 二人 (futari) is two. Those two are special. From three on it is 人 read nin: 三人 (sannin).",
  ], [
   ("人", "hito", "ひと", "person", "A person walking. Also jin and nin, as in 日本人."),
   ("口", "kuchi", "くち", "mouth", "An open mouth. Also kou."),
   ("目", "me", "め", "eye", "An eye turned on its side. Also moku."),
   ("手", "te", "て", "hand", "A hand with fingers. Also shu."),
   ("耳", "mimi", "みみ", "ear", "An ear. Also ji."),
  ], [
   ("一人", "hitori", "one person", "ひとり"), ("二人", "futari", "two people", "ふたり"),
   ("三人", "sannin", "three people", "さんにん"), ("五人", "gonin", "five people", "ごにん"),
   ("人口", "jinkou", "population", "じんこう"),
  ]),
 ("k_people", "Woman, man, child, mother, father", [
   "Family and people. 女 and 男 give 男女 (danjo), men and women. And 子 with 女 or 男 gives a girl or a boy.",
   "Once you know these you can read many names and words about people.",
  ], [
   ("女", "onna", "おんな", "woman", "A woman kneeling. Also jo."),
   ("男", "otoko", "おとこ", "man", "A field 田 and strength: a man working the field. Also dan."),
   ("子", "ko", "こ", "child", "A child with arms out. Also shi."),
   ("母", "haha", "はは", "mother (my own)", "Like 女 with extra strokes. Also bo."),
   ("父", "chichi", "ちち", "father (my own)", "Two strokes crossing. Also fu."),
  ], [
   ("男女", "danjo", "men and women", "だんじょ"), ("女子", "joshi", "girl, woman", "じょし"),
   ("男子", "danshi", "boy, man", "だんし"), ("父母", "fubo", "parents", "ふぼ"),
   ("女の子", "onnanoko", "girl", "おんなのこ"), ("男の子", "otokonoko", "boy", "おとこのこ"),
  ]),
 ("k_size", "Big, small, middle, up, down", [
   "Size and position. 大 and 小 are opposites, as are 上 and 下.",
   "Add 雨 for 大雨 (heavy rain) and 小雨 (light rain), or 人 for 大人 (adult).",
  ], [
   ("大", "dai", "だい", "big", "A person with arms stretched wide. Also oo(kii)."),
   ("小", "shou", "しょう", "small", "A centre stroke with two small strokes. Also chii(sai), ko."),
   ("中", "naka", "なか", "middle, inside", "A line through the middle of a box. Also chuu."),
   ("上", "ue", "うえ", "up, above", "A short line above a long one. Also jou."),
   ("下", "shita", "した", "down, below", "A short line below a long one. Also ka."),
  ], [
   ("大小", "daishou", "large and small", "だいしょう"), ("大人", "otona", "adult", "おとな"),
   ("大雨", "ooame", "heavy rain", "おおあめ"), ("小雨", "kosame", "light rain", "こさめ"),
   ("上下", "jouge", "up and down", "じょうげ"), ("山の上", "yama no ue", "the top of the mountain", "やまのうえ"),
  ]),
 ("k_school", "Book, study, school, life, before", [
   "Words for school. 日本 is 'sun origin': Japan. And 先生 is 'born before': a teacher.",
   "学 (study) appears in many words: 学校 (school), 学生 (student), 大学 (university).",
  ], [
   ("本", "hon", "ほん", "book, origin", "A tree 木 with a mark at the root: the origin. Also a book."),
   ("学", "gaku", "がく", "study", "A child 子 under a roof: studying. Also mana(bu)."),
   ("校", "kou", "こう", "school", "木 (wood) on the left. Seen in 学校."),
   ("生", "sei", "せい", "life, to be born", "A sprout from the ground. Many readings: sei, nama, i(kiru)."),
   ("先", "saki", "さき", "ahead, before", "Ahead or before. Also sen, in 先生."),
  ], [
   ("日本", "nihon", "Japan", "にほん"), ("学校", "gakkou", "school", "がっこう"),
   ("学生", "gakusei", "student", "がくせい"), ("先生", "sensei", "teacher", "せんせい"),
   ("大学", "daigaku", "university", "だいがく"), ("小学生", "shougakusei", "elementary school student", "しょうがくせい"),
   ("一年生", "ichinensei", "first-year student", "いちねんせい"), ("先月", "sengetsu", "last month", "せんげつ"),
  ]),
 ("k_verbs", "Go, come, see, eat, drink", [
   "Five verbs. In real writing the kanji is followed by a little kana, called okurigana: 行く, 来る, 見る, 食べる, 飲む. Only the kanji is taught here.",
   "The kana part is where the verb changes its form. The kanji never changes.",
  ], [
   ("行", "iku", "いく", "to go", "A crossroads. Written 行く."),
   ("来", "kuru", "くる", "to come", "A plant with seeds, coming to you. Written 来る."),
   ("見", "miru", "みる", "to see", "An eye 目 on legs. Written 見る."),
   ("食", "taberu", "たべる", "to eat", "A roof over a dish. Written 食べる."),
   ("飲", "nomu", "のむ", "to drink", "食 on the left: eating's cousin, drinking. Written 飲む."),
  ], [
   ("行く", "iku", "to go", "いく"), ("来る", "kuru", "to come", "くる"),
   ("見る", "miru", "to see", "みる"), ("食べる", "taberu", "to eat", "たべる"),
   ("飲む", "nomu", "to drink", "のむ"), ("食べもの", "tabemono", "food", "たべもの"),
   ("飲みもの", "nomimono", "drink", "のみもの"),
  ]),
 ("k_places", "Country, outside, car, electric, station", [
   "Last unit: kanji for travel. 電車 is electric car: a train. 電 is rain 雨 over a lightning bolt.",
   "外国 is outside country: a foreign country. 中国 is middle country: China.",
  ], [
   ("国", "kuni", "くに", "country", "A border around a jewel. Also koku."),
   ("外", "soto", "そと", "outside", "Outside. Also gai, as in 外国."),
   ("車", "kuruma", "くるま", "car, vehicle", "A cart seen from above. Also sha, as in 電車."),
   ("電", "den", "でん", "electricity", "Rain 雨 over a lightning bolt."),
   ("駅", "eki", "えき", "station", "A horse on the left. The most useful place word in Japan."),
  ], [
   ("外国", "gaikoku", "foreign country", "がいこく"), ("外国人", "gaikokujin", "foreigner", "がいこくじん"),
   ("電車", "densha", "train", "でんしゃ"), ("中国", "chuugoku", "China", "ちゅうごく"),
   ("中国人", "chuugokujin", "Chinese person", "ちゅうごくじん"), ("日本人", "nihonjin", "Japanese person", "にほんじん"),
  ]),
]

FIRST_ID = 1

def flat():
    """(card id, kanji, romaji, kana, meaning, hint, unit id) in order."""
    out, n = [], FIRST_ID - 1
    for uid, title, intro, kanji, words in UNITS:
        for k, romaji, kana, meaning, hint in kanji:
            n += 1
            out.append((str(n), k, romaji, kana, meaning, hint, uid))
    return out
