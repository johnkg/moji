/// Selected modern shapes, checked against the entries in docs/character-parts.md.
/// A visual comparison is not a claim about the origin of a character.
class CharacterParts {
  const CharacterParts(this.radical, this.note, {this.other, this.memory});

  final String radical;
  final String? other;
  final String note;
  final String? memory;

  bool matches(String query, {required bool radicalsOnly}) {
    if (query.isEmpty || radical == query) return true;
    // Include the full and left-side forms in the person family.
    if (const {'人', '亻'}.contains(query) && const {'人', '亻'}.contains(radical)) {
      return true;
    }
    return !radicalsOnly && other == query;
  }
}

const characterParts = <String, CharacterParts>{
  '木': CharacterParts('木', 'The whole character is the radical. Compare the narrower left side of 校.'),
  '本': CharacterParts('木', 'Look for the short horizontal line across the lower part of 木. Compare the two deck meanings before translating.'),
  '校': CharacterParts('木', '木 is on the left and 交 on the right. Compare Japanese kou with Mandarin xiào.', other: '交'),
  '人': CharacterParts('人', 'The whole character is the radical. Look for its left-side shape 亻 in 你.'),
  '你': CharacterParts('亻', 'Find the person radical on the left and 尔 on the right.', other: '尔'),
  '他': CharacterParts('亻', 'Compare 他 with 她. The right side stays 也 while the left changes.', other: '也'),
  '们': CharacterParts('亻', 'In this simplified form, 亻 sits beside 门.', other: '门'),
  '女': CharacterParts('女', 'Compare the full shape here with its narrower shape on the left of 好.'),
  '她': CharacterParts('女', 'The left side is 女. The right side 也 also appears in 他.', other: '也'),
  '好': CharacterParts('女', 'Look for 女 on the left and 子 on the right.', other: '子'),
  '姐': CharacterParts('女', 'Compare the horizontal lines in 且 with the crossing strokes in the right side of 妹.', other: '且'),
  '妹': CharacterParts('女', 'On the right, 未 has a shorter upper horizontal stroke and a longer lower one.', other: '未'),
  '日': CharacterParts('日', 'One horizontal line runs inside the frame. Compare 口, which has no inner line.'),
  '明': CharacterParts('日', '日 is the lookup radical. 月 is the visible part on the right.',
      other: '月', memory: 'Picture the sun and moon together to recall the two shapes.'),
  '昨': CharacterParts('日', 'The narrow 日 on the left sits beside 乍.', other: '乍'),
  '曜': CharacterParts('日', 'Look for a narrow 日 to the left of the larger 翟.', other: '翟'),
  '口': CharacterParts('口', 'The whole character is the radical. It becomes smaller on the left of 吃 and 喝.'),
  '吃': CharacterParts('口', 'Compare 口 on the left with the curved final stroke of 乞 on the right.', other: '乞'),
  '喝': CharacterParts('口', 'The small 口 is on the left. The taller right side is 曷.', other: '曷'),
  '田': CharacterParts('田', 'A vertical and a horizontal line divide the frame.',
      memory: 'Picture four small plots in a field.'),
  '男': CharacterParts('田', 'The radical 田 sits above 力. Look below the frame for the two strokes of 力.', other: '力'),
};
