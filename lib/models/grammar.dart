class GrammarPoint {
  const GrammarPoint(this.pattern, this.use, this.note, this.example,
      this.reading, this.translation);

  final String pattern, use, note, example, reading, translation;

  bool matches(String query) {
    final term = searchable(query);
    return term.isEmpty || [pattern, use, note, example, reading, translation]
        .any((field) => searchable(field).contains(term));
  }

  // Accept plain keyboard input for pinyin tones and Japanese long vowels.
  static String searchable(String text) {
    var value = text.trim().toLowerCase().replaceAll('u:', 'v');
    const vowels = {
      'āáǎà': 'a', 'ēéěè': 'e', 'īíǐì': 'i',
      'ōóǒò': 'o', 'ūúǔù': 'u', 'üǖǘǚǜ': 'v',
    };
    for (final group in vowels.entries) {
      value = value.replaceAll(RegExp('[${group.key}]'), group.value);
    }
    return value;
  }
}

// Original examples. Pattern references for Japanese are Irodori Starter,
// lessons 3, 4, 5, 8 and 9. Mandarin follows Elementary Chinese I at MSU.
// https://www.irodori.jpf.go.jp/assets/data/starter/pdf/X_contents_en.pdf
// https://openbooks.lib.msu.edu/chs101/open/download?type=pdf
const beginnerGrammar = {
  'ja': [
    GrammarPoint('は … です', 'Identify the topic',
        'Put は after the topic and です after the noun that identifies it. Read this は as wa.',
        'これは地図です。', 'Kore wa chizu desu.', 'This is a map.'),
    GrammarPoint('か', 'Ask a yes or no question',
        'Add か at the end of a polite statement. Keep the other words in place.',
        'これはお茶ですか。', 'Kore wa ocha desu ka?', 'Is this tea?'),
    GrammarPoint('も', 'Say “too”',
        'Use も in place of は when the same thing is true of another topic.',
        '私も学生です。', 'Watashi mo gakusei desu.', 'I am a student too.'),
    GrammarPoint('の', 'Show possession',
        'Put the owner before の and the thing they own after it.',
        'これは姉の傘です。', 'Kore wa ane no kasa desu.', 'This is my older sister’s umbrella.'),
    GrammarPoint('と', 'Join two nouns',
        'Put と between the two items. Here both are objects of the same verb.',
        'パンと卵を食べます。', 'Pan to tamago o tabemasu.', 'I eat bread and eggs.'),
    GrammarPoint('を', 'Mark the object',
        'Put を after the thing the verb acts on. Read this particle as o.',
        '水を飲みます。', 'Mizu o nomimasu.', 'I drink water.'),
    GrammarPoint('で', 'Say where an action happens',
        'Place で after the location of the activity. Here the activity is reading.',
        '公園で本を読みます。', 'Kōen de hon o yomimasu.', 'I read a book in the park.'),
    GrammarPoint('から … まで', 'Give a time range',
        'Use から after the starting time and まで after the ending time.',
        '二時から五時まで働きます。', 'Niji kara goji made hatarakimasu.', 'I work from two to five.'),
  ],
  'zh': [
    GrammarPoint('是', 'Identify someone',
        'Use 是 between two noun phrases to say who someone is. The second phrase tells us the person’s role.',
        '她是老师。', 'Tā shì lǎoshī.', 'She is a teacher.'),
    GrammarPoint('吗', 'Ask a yes or no question',
        'Add 吗 to a statement to ask whether it is true. The word order stays the same.',
        '你喝茶吗？', 'Nǐ hē chá ma?', 'Do you drink tea?'),
    GrammarPoint('不', 'Make a negative statement',
        'Put 不 before the verb to deny a habit or preference. Here it applies to 喝.',
        '我不喝咖啡。', 'Wǒ bù hē kāfēi.', 'I don’t drink coffee.'),
    GrammarPoint('也', 'Say “also”',
        'When someone else does the same thing, put 也 after the subject and before the verb.',
        '她也喝茶。', 'Tā yě hē chá.', 'She drinks tea too.'),
    GrammarPoint('想', 'Say what you want to do',
        'Put 想 before the action you would like to take.',
        '我想学中文。', 'Wǒ xiǎng xué Zhōngwén.', 'I want to learn Chinese.'),
    GrammarPoint('Subject + verb + object', 'Describe an action',
        'Start with who acts, then the action, then its object. Here 看 comes before 书.',
        '他看书。', 'Tā kàn shū.', 'He reads books.'),
    GrammarPoint('哪', 'Ask which one',
        'Put 哪 where the choice goes. In 哪国人, the missing information is the country.',
        '她是哪国人？', 'Tā shì nǎ guó rén?', 'What country is she from?'),
    GrammarPoint('了', 'Describe a completed action',
        'After a verb, 了 can mark an action as complete. Here 昨天 tells us when it happened. 了 alone does not mark past tense.',
        '我昨天买了两本书。', 'Wǒ zuótiān mǎi le liǎng běn shū.', 'I bought two books yesterday.'),
  ],
};
