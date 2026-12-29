/// Membership references the existing Deck.keyFor IDs. A name is unique
/// within its language. Renaming keeps the same card keys.
class CustomDeck {
  CustomDeck(this.lang, this.name, Iterable<String> keys)
      : keys = Set.unmodifiable(keys);

  final String lang;
  final String name;
  final Set<String> keys;

  CustomDeck without(String key) => keys.contains(key)
      ? CustomDeck(lang, name, keys.where((k) => k != key))
      : this;

  Map<String, dynamic> toJson() => {
    'lang': lang,
    'name': name,
    'keys': keys.toList()..sort(),
  };

  static String? nameError(String name, String lang, Iterable<CustomDeck> others) {
    if (name.trim().isEmpty) return 'Enter a deck name';
    if (others.any((d) => d.lang == lang && d.name.toLowerCase() == name.trim().toLowerCase())) {
      return 'This deck name is already in use';
    }
    return null;
  }

  static List<CustomDeck> decode(List<dynamic> raw, Set<String> saved) {
    final decks = <CustomDeck>[];
    for (final item in raw) {
      final lang = item['lang'] as String;
      final name = (item['name'] as String).trim();
      final keys = (item['keys'] as List).cast<String>();
      if (!const ['ja', 'zh'].contains(lang) ||
          nameError(name, lang, decks) != null || !keys.every(saved.contains)) {
        throw const FormatException('Invalid custom deck');
      }
      decks.add(CustomDeck(lang, name, keys));
    }
    return List.unmodifiable(decks);
  }
}
