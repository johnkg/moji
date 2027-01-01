import 'character_parts.dart';

/// Curated choices avoid ambiguous shapes. The notes are selective, so a
/// missing annotation alone would not make a safe distractor.
class ComponentPrompt {
  const ComponentPrompt(this.cue, this.question, this.choices, this.answer,
      {this.lookup = false, this.reverse = false});

  final String cue;
  final String question;
  final List<String> choices;
  final String answer;
  final bool lookup;
  final bool reverse;

  String get form => reverse ? cue : answer;
  CharacterParts get parts => characterParts[form]!;

  bool matches(String option, String lang) {
    final entry = reverse ? parts : characterParts[option]!;
    return entry.matches(reverse ? option : cue, radicalsOnly: lookup, scope: lang);
  }
}

// Each path begins with the same shape in two different forms. The final
// lookup uses the dictionary for the active language. See docs/character-parts.md.
const componentPrompts = {
  'ja': [
    ComponentPrompt('木', 'Which character has this shape on the left?',
        ['田', '校', '雨'], '校'),
    ComponentPrompt('木', 'Find the tree shape again, this time with a short line near its base.',
        ['本', '山', '水'], '本'),
    ComponentPrompt('目', 'Which character has this shape at the top?',
        ['口', '月', '見'], '見'),
    ComponentPrompt('見', 'Which radical indexes this character in Kanjipedia?',
        ['目', '見', '日'], '見', lookup: true, reverse: true),
    ComponentPrompt('六', 'Which radical does Jitenon use for this character?',
        ['八', '亠', '二'], '八', lookup: true, reverse: true),
  ],
  'zh': [
    ComponentPrompt('日', 'Which character has this shape beside 月?',
        ['水', '明', '山'], '明'),
    ComponentPrompt('日', 'Find the same shape again, this time beside 乍.',
        ['火', '好', '昨'], '昨'),
    ComponentPrompt('斤', 'Which character has this shape beside 口?',
        ['听', '他', '米'], '听'),
    ComponentPrompt('斤', 'Which character does Hàndiǎn index under this radical?',
        ['听', '新', '好'], '新', lookup: true),
    ComponentPrompt('六', 'Which radical does Hàndiǎn use for this character?',
        ['二', '八', '亠'], '亠', lookup: true, reverse: true),
  ],
};

// Recall a part from the opening question, then locate it in a new layout.
// The target forms and the two dictionary keys are sourced in
// docs/character-parts.md. These are comparisons of modern printed shapes.
const transferPrompts = {
  'ja': [
    ComponentPrompt('校', 'Which shape did you see on the left of this character?',
        ['木', '田', '口'], '木', reverse: true),
    ComponentPrompt('木', 'In 校 this shape was narrow. Where can you trace it across the lower half instead?',
        ['山', '来', '雨'], '来'),
  ],
  'zh': [
    ComponentPrompt('明', 'Which shape did you see on the left of this character?',
        ['火', '日', '山'], '日', reverse: true),
    ComponentPrompt('日', 'In 明 this shape was on the left. Where does it sit above the other strokes instead?',
        ['好', '水', '是'], '是'),
  ],
};
