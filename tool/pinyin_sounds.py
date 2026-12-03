"""Pinyin sounds for the Mandarin reading path: syllables you hear and pick, grouped by what confuses people.

A unit is (id, title, intro, syllables). A syllable is (pinyin, approximate English sound, short tip, hint).
The approximate sound is also the quizzed reading, so it must be different for every syllable.
"""

UNITS = [
 ("py_bpmf", "b p m f", [
   "Pinyin spells Mandarin sounds with Latin letters, but some letters sound different from English.",
   "The biggest surprise is b and p. They are not 'b' and 'p' as in English. b is said with no puff of air, like the p in 'spin'. p is said with a strong puff, like the p in 'pie'.",
   "Hold your hand in front of your mouth: you should feel air for p, and almost none for b. m and f are the same as in English.",
  ], [
   ("bā", "bah (p as in spin)", "b: no puff of air", "Said like the p in 'spin', with no puff of air."),
   ("pā", "pah (p with a puff)", "p: a strong puff of air", "Said like the p in 'pie', with a clear puff of air."),
   ("mā", "mah", "m: as in English", "The same as English m."),
   ("fā", "fah", "f: as in English", "The same as English f."),
  ]),
 ("py_dtnl", "d t n l", [
   "The same puff rule applies to d and t. d is unpuffed, like the t in 'star'. t is puffed, like the t in 'tie'.",
   "n and l are the same as in English.",
  ], [
   ("dā", "dah (t as in star)", "d: no puff of air", "Said like the t in 'star', with no puff."),
   ("tā", "tah (t with a puff)", "t: a strong puff of air", "Said like the t in 'tie', with a puff."),
   ("nā", "nah", "n: as in English", "The same as English n."),
   ("lā", "lah", "l: as in English", "The same as English l."),
  ]),
 ("py_gkh", "g k h", [
   "g and k follow the same rule. g is unpuffed, like the k in 'sky'. k is puffed, like the k in 'kite'.",
   "h is rougher than the English h. Make it from the back of the throat, a little like the ch in Scottish 'loch'.",
  ], [
   ("gā", "gah (k as in sky)", "g: no puff of air", "Said like the k in 'sky', with no puff."),
   ("kā", "kah (k with a puff)", "k: a strong puff of air", "Said like the k in 'kite', with a puff."),
   ("hā", "hah (rough, from the throat)", "h: rougher than English", "Rough, from the back of the throat."),
  ]),
 ("py_jqx", "j q x", [
   "Three letters that always sit before an i or ü sound, with your lips spread and your tongue flat behind your lower teeth.",
   "j is like the 'j' in 'jeep', soft. q is like the 'ch' in 'cheese', with a puff of air. x is like a soft 'sh', like the 'sh' in 'she' with lips spread.",
   "The i after them sounds like 'ee'.",
  ], [
   ("jī", "jee (soft j)", "j: a soft, unpuffed 'j'", "Like the j in 'jeep', but soft, with your lips spread."),
   ("qī", "chee (soft ch)", "q: a soft 'ch' with a puff", "Like the ch in 'cheese', softer, with a puff of air."),
   ("xī", "shee (soft sh)", "x: a soft 'sh'", "Like the sh in 'she', softer, with your lips spread."),
  ]),
 ("py_zhchshr", "zh ch sh r", [
   "Curl the tip of your tongue back and up, towards the roof of your mouth. These four are called the curled sounds.",
   "zh is like the 'j' in 'jump' with a curled tongue. ch is like the 'ch' in 'church' with a curled tongue and a puff. sh is like 'sh' with a curled tongue.",
   "r is a buzzing sound, between the English r and the s in 'measure'. In zhi, chi, shi and ri the i is not 'ee': it is just a buzz, a bit like 'r'.",
  ], [
   ("zhī", "jr (curl the tongue back)", "zh: curled tongue, no puff", "A curled-tongue 'j', followed by a buzz. Not 'zee'."),
   ("chī", "chr (curled tongue, puff)", "ch: curled tongue, puff", "A curled-tongue 'ch' with a puff of air, followed by a buzz."),
   ("shī", "shr (curled tongue)", "sh: curled tongue", "A curled-tongue 'sh', followed by a buzz."),
   ("rì", "r (buzzing, curled tongue)", "r: a buzzing, curled-tongue sound", "A buzzing r with your tongue curled back."),
  ]),
 ("py_zcs", "z c s", [
   "The flat-tongue partners of zh, ch and sh. Keep the tip of your tongue flat behind your front teeth.",
   "z is like the 'ds' in 'kids', unpuffed. c is like the 'ts' in 'cats', with a puff of air. s is the same as the English s.",
   "Here too the i is just a buzz, not 'ee'.",
  ], [
   ("zī", "dz (ds in kids)", "z: unpuffed 'ds'", "Like the ds in 'kids', then a buzz."),
   ("cī", "ts (ts in cats)", "c: a puffed 'ts'", "Like the ts in 'cats', with a puff, then a buzz."),
   ("sī", "sz (buzzing s)", "s: an English s", "An s, then a buzz."),
  ]),
 ("py_vowels", "Single vowels", [
   "Six vowel sounds. When a syllable has no consonant in front, i, u and ü are spelled with y or w: yī, wū, yū.",
   "ü is the odd one. Say 'ee' and round your lips as if saying 'oo' without moving your tongue.",
  ], [
   ("ā", "ah", "a: 'ah'", "Open and low, like 'father'."),
   ("ō", "aw (round lips)", "o: 'aw', with rounded lips", "Like the 'aw' in 'paw', with rounded lips."),
   ("ē", "uh (from the throat)", "e: 'uh', from the throat", "Like the 'uh' in 'duh', but further back in the throat."),
   ("yī", "ee", "i: 'ee'", "Written yī when it starts a syllable. Said 'ee'."),
   ("wū", "oo", "u: 'oo'", "Written wū when it starts a syllable. Said 'oo'."),
   ("yū", "ü (ee with round lips)", "ü: 'ee' with round lips", "Written yū when it starts a syllable. Say 'ee' with rounded lips."),
  ]),
 ("py_compound", "ai ei ao ou", [
   "Two vowels glided together make one sound. Say them smoothly, without a break.",
   "ai is like 'eye', ei like 'ay' in 'day', ao like 'ow' in 'cow', and ou like 'oh' with a glide at the end.",
  ], [
   ("mǎi", "my (dipping)", "ai: like 'eye'", "ai as in 'eye'. mǎi means buy."),
   ("méi", "may (rising)", "ei: like 'ay' in 'day'", "ei as in 'day'. méi means not have."),
   ("máo", "mow (rising)", "ao: like 'ow' in 'cow'", "ao as in 'cow'. máo means hair or fur."),
   ("dōu", "doh-u (high and flat)", "ou: 'oh' with a glide", "ou like 'oh' ending in a soft 'u'. dōu means all."),
  ]),
 ("py_nasal", "an en ang eng", [
   "Four endings with n or ng. For an and en, finish with your tongue touching the ridge behind your top teeth. For ang and eng, keep your tongue low and let the sound end at the back of your throat, as in 'sing'.",
   "an is like 'ahn', en like 'un' in 'sun' with an n, ang like 'ahng', and eng like 'ung' with an ng.",
  ], [
   ("fàn", "fahn (falling)", "an: 'ahn'", "an like 'ahn'. fàn means cooked rice."),
   ("hěn", "hun (dipping)", "en: 'un'", "en like the 'un' in 'sun'. hěn means very."),
   ("cháng", "chahng (rising)", "ang: 'ahng'", "ang like 'ahng', ending like 'sing'. cháng means long."),
   ("péng", "pung (rising)", "eng: 'ung'", "eng like 'ung', ending like 'sing'. péng is in péngyou, friend."),
  ]),
 ("py_finals", "ian uan ing iu", [
   "Some finals are built by adding i or u in front: i + an becomes ian, u + an becomes uan.",
   "Watch the spelling: ian is said 'yen', not 'ee-an'. uan sounds like 'wahn'. After j, q, x and y, the u is really ü, so yuan is said with rounded lips.",
  ], [
   ("tiān", "tyen (high and flat)", "ian: 'yen'", "ian sounds like 'yen'. tiān means day or sky."),
   ("yuán", "ywen (rising)", "üan: 'ü' + 'en'", "A rounded-lip u, then 'en'. yuán means round or yuan."),
   ("xīng", "sheeng (high and flat)", "ing: 'eeng'", "ing like 'eeng'. xīng means star."),
   ("liù", "lyoh (falling)", "iu: 'yoh'", "iu sounds like 'yoh', as in 'yo-yo'. liù means six."),
  ]),
 ("py_u_umlaut", "j q x y with ü", [
   "After j, q, x and y, the vowel ü is written as plain u, because those letters never come before a real u.",
   "So qù, xué and yuè all use ü, said with rounded lips. After l and n you must write the dots: lǜ and nǚ.",
  ], [
   ("lǜ", "lew (round lips, dipping)", "ü after l: written with dots", "ü after l, with rounded lips. lǜ means green."),
   ("nǚ", "nyew (round lips)", "ü after n: written with dots", "ü after n, with rounded lips. nǚ means woman."),
   ("qù", "chyew (round lips)", "u after q is ü", "Written qu but really qü. qù means go."),
   ("xué", "shweh (round lips)", "u after x is ü", "Written xue but really xüe. xué means study."),
   ("yuè", "yweh (round lips)", "u after y is ü", "Written yue but really yüe. yuè means moon or month."),
  ]),
]

def flat():
    """(card id, pinyin, approximate sound, tip, hint, unit id) in order."""
    out, n = [], 0
    for uid, title, intro, sylls in UNITS:
        for pinyin, sound, tip, hint in sylls:
            n += 1
            out.append((str(n), pinyin, sound, tip, hint, uid))
    return out
