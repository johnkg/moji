// Accept plain keyboard input for pinyin tones and Japanese long vowels.
String searchable(String text) {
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
