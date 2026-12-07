"""Topic vocabulary for the speaking paths, Japanese and Mandarin.

A unit is (id, title, intro paragraphs, words); a word is (native text, reading, meaning, hint).
Japanese is written in kana (katakana for loanwords), Mandarin in hanzi with pinyin. One source for
the flashcard decks and the lessons. Meanings must be unique within a language.
"""

JA = [
 ("numbers_1_5", "Numbers 1 to 5", [
   "Numbers come first. Learn them as sounds before worrying about how they are written.",
   "Japanese keeps two sets of numbers. These are the everyday ones, used for counting and for prices.",
  ], [
   ("いち", "ichi", "one", "Say 'ee-chee', short and even."),
   ("に", "ni", "two", "Sounds like 'knee'."),
   ("さん", "san", "three", "Sounds like 'sahn', with a light n at the end."),
   ("よん", "yon", "four", "Also said し (shi), but よん is the usual word because し can sound like 'death'."),
   ("ご", "go", "five", "Sounds like the English 'go'."),
  ]),
 ("numbers_6_10", "Numbers 6 to 10", [
   "Five more and you can count to ten.",
   "Seven and nine each have two readings. なな and きゅう are the safe, usual choices.",
  ], [
   ("ろく", "roku", "six", "The r is a quick tap of the tongue."),
   ("なな", "nana", "seven", "Also said しち (shichi). なな is clearer on the phone."),
   ("はち", "hachi", "eight", "Sounds like 'hah-chee'."),
   ("きゅう", "kyuu", "nine", "Also said く (ku). きゅう is a long 'kyoo'."),
   ("じゅう", "juu", "ten", "A long 'joo'."),
  ]),
 ("numbers_higher", "Counting higher", [
   "Bigger numbers are built from pieces: じゅういち is ten-one, which is eleven, and にじゅう is two-ten, which is twenty.",
   "Then the round numbers: 100 and 1000 are single words, and 10,000 is its own unit, まん.",
  ], [
   ("じゅういち", "juuichi", "eleven", "Ten plus one: じゅう + いち."),
   ("にじゅう", "nijuu", "twenty", "Two tens: に + じゅう."),
   ("ごじゅう", "gojuu", "fifty", "Five tens."),
   ("ひゃく", "hyaku", "one hundred", "Starts with a quick 'hyah'."),
   ("せん", "sen", "one thousand", "Sounds like 'sen' in 'sentence'."),
   ("いちまん", "ichiman", "ten thousand", "Japanese counts in 10,000s: one man, not ten thousand."),
  ]),
 ("days_1", "Days of the week 1", [
   "Every day name ends in ようび (youbi), which means day of the week. Only the first part changes.",
   "The first part comes from the sun, the moon, fire and water, so the days of the week are named after them.",
  ], [
   ("にちようび", "nichiyoubi", "Sunday", "Sun day. ようび is 'yoh-bee'."),
   ("げつようび", "getsuyoubi", "Monday", "Moon day. The つ is the 'ts' sound."),
   ("かようび", "kayoubi", "Tuesday", "Fire day."),
   ("すいようび", "suiyoubi", "Wednesday", "Water day."),
  ]),
 ("days_2", "Days of the week 2", [
   "Three more days, and the question word you need to ask which day it is.",
  ], [
   ("もくようび", "mokuyoubi", "Thursday", "Wood day."),
   ("きんようび", "kinyoubi", "Friday", "Gold or money day."),
   ("どようび", "doyoubi", "Saturday", "Earth day."),
   ("なんようび", "nanyoubi", "what day of the week?", "なん is what. Ask: きょうはなんようびですか."),
  ]),
 ("today_tomorrow", "Today and tomorrow", [
   "Time words you will use every day.",
   "Many of these are used alone: あした on its own can already answer a question.",
  ], [
   ("きょう", "kyou", "today", "A long 'kyoh'."),
   ("あした", "ashita", "tomorrow", "Even beats: a-shi-ta."),
   ("きのう", "kinou", "yesterday", "'kee-noh', with a long o."),
   ("まいにち", "mainichi", "every day", "まい means every."),
   ("いま", "ima", "now", "Two short beats: i-ma."),
  ]),
 ("months_1_4", "Months 1 to 4", [
   "Months are simple: the number, then がつ (gatsu), which means month. いちがつ is one-month, January.",
   "The only trap is April. It is しがつ, using し for four, not よん.",
  ], [
   ("いちがつ", "ichigatsu", "January", "One + month."),
   ("にがつ", "nigatsu", "February", "Two + month."),
   ("さんがつ", "sangatsu", "March", "Three + month."),
   ("しがつ", "shigatsu", "April", "Four is し here, never よん."),
  ]),
 ("months_5_8", "Months 5 to 8", [
   "Four more months. July uses しち for seven, not なな.",
  ], [
   ("ごがつ", "gogatsu", "May", "Five + month."),
   ("ろくがつ", "rokugatsu", "June", "Six + month."),
   ("しちがつ", "shichigatsu", "July", "Seven is しち here, not なな."),
   ("はちがつ", "hachigatsu", "August", "Eight + month."),
  ]),
 ("months_9_12", "Months 9 to 12", [
   "The last four months. September uses く for nine, not きゅう.",
  ], [
   ("くがつ", "kugatsu", "September", "Nine is く here, not きゅう."),
   ("じゅうがつ", "juugatsu", "October", "Ten + month."),
   ("じゅういちがつ", "juuichigatsu", "November", "Eleven + month."),
   ("じゅうにがつ", "juunigatsu", "December", "Twelve + month."),
  ]),
 ("colours", "Colours", [
   "Colour words are short and useful. Most can also be nouns, like あか (the colour red).",
  ], [
   ("あか", "aka", "red", "Two short beats."),
   ("あお", "ao", "blue", "Also covers green things like traffic lights."),
   ("きいろ", "kiiro", "yellow", "The ii is held for two beats."),
   ("みどり", "midori", "green", "mi-do-ri."),
   ("しろ", "shiro", "white", "Sounds like 'shee-roh'."),
   ("くろ", "kuro", "black", "Sounds like 'koo-roh'."),
  ]),
 ("food", "Food", [
   "Everyday food words. ごはん means cooked rice and also a meal, so it can mean both 'rice' and 'dinner'.",
   "パン is bread, borrowed from Portuguese, which is why it is written in katakana.",
  ], [
   ("ごはん", "gohan", "cooked rice", "Also means a meal in general."),
   ("パン", "pan", "bread", "A borrowed word, like the English 'pan' but short."),
   ("たまご", "tamago", "egg", "ta-ma-go."),
   ("さかな", "sakana", "fish", "sa-ka-na."),
   ("にく", "niku", "meat", "ni-ku, the u is almost silent."),
   ("やさい", "yasai", "vegetables", "ya-sa-i."),
  ]),
 ("drinks", "Drinks and fruit", [
   "Drinks you can order anywhere, and one fruit.",
   "コーヒー and ビール are borrowed words, so they are in katakana and have long vowels.",
  ], [
   ("みず", "mizu", "water", "mi-zu. You will ask for it in every restaurant."),
   ("おちゃ", "ocha", "tea", "The お in front is polite."),
   ("コーヒー", "koohii", "coffee", "Both long vowels last two beats."),
   ("ぎゅうにゅう", "gyuunyuu", "milk", "Cow milk: 'gyoo-nyoo'."),
   ("ビール", "biiru", "beer", "One long ii."),
   ("りんご", "ringo", "apple", "rin-go."),
  ]),
 ("family", "Family", [
   "When you talk about someone else's family, add お and さん: おかあさん is your mother or someone else's.",
   "For your own family, Japanese uses plain words like はは. We learn the polite set first, because you will use it most.",
  ], [
   ("おかあさん", "okaasan", "mother", "o-kaa-san, long aa."),
   ("おとうさん", "otousan", "father", "o-tou-san, long ou."),
   ("おにいさん", "oniisan", "older brother", "o-nii-san, long ii."),
   ("おねえさん", "oneesan", "older sister", "o-nee-san, long ee."),
   ("おとうと", "otouto", "younger brother", "o-tou-to."),
   ("いもうと", "imouto", "younger sister", "i-mou-to."),
  ]),
 ("places_1", "Places", [
   "Places you will look for early on.",
   "ホテル and トイレ are borrowed words, so they are written in katakana.",
  ], [
   ("えき", "eki", "station", "The most useful place word in Japan."),
   ("がっこう", "gakkou", "school", "The small っ is a held beat: gak-kou."),
   ("びょういん", "byouin", "hospital", "A long 'byoh' then in."),
   ("ぎんこう", "ginkou", "bank", "gin-kou."),
   ("ホテル", "hoteru", "hotel", "ho-te-ru."),
   ("トイレ", "toire", "toilet", "to-i-re."),
  ]),
 ("places_2", "Shops and travel", [
   "More places for getting around a town.",
  ], [
   ("みせ", "mise", "shop", "mi-se."),
   ("レストラン", "resutoran", "restaurant", "re-su-to-ran."),
   ("くうこう", "kuukou", "airport", "kuu-kou, two long vowels."),
   ("バスてい", "basutei", "bus stop", "Bus plus stop: バス + てい."),
   ("こうえん", "kouen", "park", "kou-en."),
   ("ゆうびんきょく", "yuubinkyoku", "post office", "yuu-bin-kyo-ku."),
  ]),
 ("transport", "Getting around", [
   "Ways to travel.",
   "Add に のります (ni norimasu) to ride one: でんしゃにのります, I ride the train.",
  ], [
   ("でんしゃ", "densha", "train", "den-sha."),
   ("バス", "basu", "bus", "ba-su."),
   ("タクシー", "takushii", "taxi", "ta-ku-shii, long ii."),
   ("ひこうき", "hikouki", "airplane", "hi-kou-ki."),
   ("じてんしゃ", "jitensha", "bicycle", "ji-ten-sha."),
   ("くるま", "kuruma", "car", "ku-ru-ma."),
  ]),
 ("shopping", "Shopping", [
   "Words for buying things.",
   "The price word えん (en) comes after the number: ひゃくえん is 100 yen.",
  ], [
   ("おかね", "okane", "money", "o-ka-ne."),
   ("えん", "en", "yen", "The Japanese currency, said 'en'."),
   ("いくつ", "ikutsu", "how many?", "Ask it when you point at things to count."),
   ("たかい", "takai", "expensive", "ta-ka-i. Also means tall or high."),
   ("やすい", "yasui", "cheap", "ya-su-i."),
   ("ください", "kudasai", "please give me", "Put it after what you want: これをください."),
  ]),
 ("weather", "Weather", [
   "Talk about the weather with these. い-adjectives like あつい (hot) and さむい (cold) go before です.",
  ], [
   ("はれ", "hare", "sunny", "ha-re."),
   ("あめ", "ame", "rain", "a-me. あめ also means candy: only the pitch differs."),
   ("ゆき", "yuki", "snow", "yu-ki."),
   ("くもり", "kumori", "cloudy", "ku-mo-ri."),
   ("あつい", "atsui", "hot", "a-tsu-i."),
   ("さむい", "samui", "cold", "sa-mu-i."),
  ]),
]

ZH = [
 ("numbers_1_5", "Numbers 1 to 5", [
   "Numbers come first. Say them out loud and listen for the tones.",
  ], [
   ("一", "yī", "one", "Say 'ee', high and flat."),
   ("二", "èr", "two", "Close to 'are', with a sharp fall."),
   ("三", "sān", "three", "Close to 'sahn', high and flat."),
   ("四", "sì", "four", "A buzzing 's' with a sharp fall."),
   ("五", "wǔ", "five", "Close to 'woo', dipping."),
  ]),
 ("numbers_6_10", "Numbers 6 to 10", [
   "Five more and you can count to ten.",
  ], [
   ("六", "liù", "six", "Close to 'lyoh', with a sharp fall."),
   ("七", "qī", "seven", "Close to 'chee', high and flat."),
   ("八", "bā", "eight", "Close to 'bah', high and flat."),
   ("九", "jiǔ", "nine", "Close to 'jyoh', dipping."),
   ("十", "shí", "ten", "Close to 'shr', rising."),
  ]),
 ("numbers_higher", "Counting higher", [
   "Bigger numbers are built from pieces: 十一 is ten-one, eleven, and 二十 is two-ten, twenty.",
   "For 100, 1,000 and 10,000, say one first: 一百, 一千, 一万. 一 changes its tone: before a falling tone it rises (yí), before the others it falls (yì).",
  ], [
   ("十一", "shíyī", "eleven", "Ten plus one."),
   ("二十", "èrshí", "twenty", "Two tens."),
   ("五十", "wǔshí", "fifty", "Five tens."),
   ("一百", "yìbǎi", "one hundred", "一 is said yì here."),
   ("一千", "yìqiān", "one thousand", "一 is said yì here."),
   ("一万", "yíwàn", "ten thousand", "一 is said yí before a falling tone. 万 is ten thousand."),
  ]),
 ("days_1", "Days of the week 1", [
   "Days of the week are 星期 (xīngqī, week) plus a number. Monday is week-one, 星期一.",
   "Only Sunday breaks the pattern: it is 星期日, or 星期天 in speech.",
  ], [
   ("星期一", "xīngqīyī", "Monday", "Week one."),
   ("星期二", "xīngqī'èr", "Tuesday", "Week two. The ' marks the break before èr."),
   ("星期三", "xīngqīsān", "Wednesday", "Week three."),
   ("星期四", "xīngqīsì", "Thursday", "Week four."),
  ]),
 ("days_2", "Days of the week 2", [
   "Two more weekdays, Sunday, and the question that asks which day it is.",
  ], [
   ("星期五", "xīngqīwǔ", "Friday", "Week five."),
   ("星期六", "xīngqīliù", "Saturday", "Week six."),
   ("星期日", "xīngqīrì", "Sunday", "日 is sun or day. In speech you hear 星期天 too."),
   ("星期几", "xīngqī jǐ", "what day of the week?", "几 asks 'which number'. Ask: 今天星期几?"),
  ]),
 ("today_tomorrow", "Today and tomorrow", [
   "Time words you will use every day. Say them first in a sentence: 今天我去学校.",
  ], [
   ("今天", "jīntiān", "today", "Both syllables are high and flat."),
   ("明天", "míngtiān", "tomorrow", "Rising, then high and flat."),
   ("昨天", "zuótiān", "yesterday", "Rising, then high and flat."),
   ("每天", "měitiān", "every day", "每 is every."),
   ("现在", "xiànzài", "now", "Two falling tones in a row."),
  ]),
 ("months_1_4", "Months 1 to 4", [
   "Months are the easiest of all: the number, then 月 (yuè), month. 一月 is month one, January.",
  ], [
   ("一月", "yīyuè", "January", "One + month."),
   ("二月", "èryuè", "February", "Two + month."),
   ("三月", "sānyuè", "March", "Three + month."),
   ("四月", "sìyuè", "April", "Four + month."),
  ]),
 ("months_5_8", "Months 5 to 8", [
   "Four more months, built the same way.",
  ], [
   ("五月", "wǔyuè", "May", "Five + month."),
   ("六月", "liùyuè", "June", "Six + month."),
   ("七月", "qīyuè", "July", "Seven + month."),
   ("八月", "bāyuè", "August", "Eight + month."),
  ]),
 ("months_9_12", "Months 9 to 12", [
   "The last four months. Ten, eleven and twelve are built from 十.",
  ], [
   ("九月", "jiǔyuè", "September", "Nine + month."),
   ("十月", "shíyuè", "October", "Ten + month."),
   ("十一月", "shíyīyuè", "November", "Eleven + month."),
   ("十二月", "shí'èryuè", "December", "Twelve + month. The ' marks the break before èr."),
  ]),
 ("colours", "Colours", [
   "Colour words usually end in 色 (sè), which means colour: 红色 is red-colour.",
  ], [
   ("红色", "hóngsè", "red", "A lucky colour in China."),
   ("蓝色", "lánsè", "blue", "蓝 is blue."),
   ("黄色", "huángsè", "yellow", "黄 is yellow."),
   ("绿色", "lǜsè", "green", "ü sounds like saying 'ee' with rounded lips."),
   ("白色", "báisè", "white", "白 is white, and 白天 is daytime."),
   ("黑色", "hēisè", "black", "黑 is black."),
  ]),
 ("food", "Food", [
   "Everyday food words. 米饭 is cooked rice, the heart of many meals.",
  ], [
   ("米饭", "mǐfàn", "cooked rice", "Rice grains plus meal."),
   ("面包", "miànbāo", "bread", "Wheat flour plus a wrapped parcel."),
   ("鸡蛋", "jīdàn", "egg", "Chicken egg."),
   ("鱼", "yú", "fish", "Rising tone."),
   ("肉", "ròu", "meat", "Starts with a buzzing r, falling."),
   ("蔬菜", "shūcài", "vegetables", "Greens you can eat."),
  ]),
 ("drinks", "Drinks and fruit", [
   "Drinks you can order anywhere, and one fruit.",
   "咖啡 (kāfēi) and 啤酒 (píjiǔ) are drinks the world shares: 咖啡 sounds like 'coffee'.",
  ], [
   ("水", "shuǐ", "water", "Close to 'shway', dipping."),
   ("茶", "chá", "tea", "Close to 'chah', rising. The English word 'cha' comes from it."),
   ("咖啡", "kāfēi", "coffee", "Both high and flat, like 'kah-fay'."),
   ("牛奶", "niúnǎi", "milk", "Cow milk."),
   ("啤酒", "píjiǔ", "beer", "Rising, then dipping."),
   ("苹果", "píngguǒ", "apple", "Rising, then dipping."),
  ]),
 ("family", "Family", [
   "Family words are doubled for close relatives: 妈妈, 爸爸, 哥哥. The second syllable is light and short.",
  ], [
   ("妈妈", "māma", "mother", "High and flat, then light."),
   ("爸爸", "bàba", "father", "Falling, then light."),
   ("哥哥", "gēge", "older brother", "High and flat, then light."),
   ("姐姐", "jiějie", "older sister", "Dipping, then light."),
   ("弟弟", "dìdi", "younger brother", "Falling, then light."),
   ("妹妹", "mèimei", "younger sister", "Falling, then light."),
  ]),
 ("places_1", "Places", [
   "Places you will look for early on.",
  ], [
   ("车站", "chēzhàn", "station", "Car plus stand: a place where vehicles stop."),
   ("学校", "xuéxiào", "school", "Study plus school."),
   ("医院", "yīyuàn", "hospital", "Doctor plus place."),
   ("银行", "yínháng", "bank", "Silver plus row: a bank."),
   ("酒店", "jiǔdiàn", "hotel", "Literally a liquor shop, but now the word for hotel."),
   ("厕所", "cèsuǒ", "toilet", "A useful word to know on day one."),
  ]),
 ("places_2", "Shops and travel", [
   "More places for getting around a town. 站 (zhàn) is a stop or station.",
  ], [
   ("商店", "shāngdiàn", "shop", "Trade plus shop."),
   ("餐厅", "cāntīng", "restaurant", "Meal plus hall."),
   ("机场", "jīchǎng", "airport", "Machine plus field."),
   ("公交站", "gōngjiāozhàn", "bus stop", "Public transport plus stop."),
   ("公园", "gōngyuán", "park", "Public plus garden."),
   ("邮局", "yóujú", "post office", "Post plus office."),
  ]),
 ("transport", "Getting around", [
   "Ways to travel. Many end in 车 (chē), which means vehicle.",
  ], [
   ("火车", "huǒchē", "train", "Fire vehicle: a steam train."),
   ("公交车", "gōngjiāochē", "bus", "Public transport vehicle."),
   ("出租车", "chūzūchē", "taxi", "Vehicle for rent."),
   ("飞机", "fēijī", "airplane", "Flying machine."),
   ("自行车", "zìxíngchē", "bicycle", "Self-moving vehicle."),
   ("汽车", "qìchē", "car", "Steam vehicle."),
  ]),
 ("shopping", "Shopping", [
   "Words for buying things. In speech, prices use 块 (kuài) for yuan: 十块 is ten yuan.",
  ], [
   ("钱", "qián", "money", "Rising tone."),
   ("块", "kuài", "yuan (spoken)", "The spoken word for the yuan, the Chinese currency."),
   ("多少", "duōshao", "how many?", "Ask it when you point at things to count."),
   ("贵", "guì", "expensive", "Close to 'gway', with a sharp fall."),
   ("便宜", "piányi", "cheap", "Rising, then light."),
   ("请给我", "qǐng gěi wǒ", "please give me", "Put it before what you want: 请给我水."),
  ]),
 ("weather", "Weather", [
   "Talk about the weather. 下 (xià) means to fall, so 下雨 is 'rain falls', and 下雪 is 'snow falls'.",
  ], [
   ("晴天", "qíngtiān", "sunny", "Clear sky."),
   ("下雨", "xiàyǔ", "to rain", "Rain falls."),
   ("下雪", "xiàxuě", "to snow", "Snow falls."),
   ("阴天", "yīntiān", "cloudy", "Overcast sky."),
   ("热", "rè", "hot", "A buzzing r, falling."),
   ("冷", "lěng", "cold", "Close to 'lung', dipping."),
  ]),
]

def flat(units):
    """(card id, text, reading, meaning, hint, unit id) in order."""
    out, n = [], 0
    for uid, title, intro, words in units:
        for text, reading, meaning, hint in words:
            n += 1
            out.append((str(n), text, reading, meaning, hint, uid))
    return out
