/// Counters belong to Stats.todayKey and are shared across both languages.
class Quests {
  const Quests({this.lesson = false, this.recalls = 0, this.skill = false, this.claimed = false});

  final bool lesson;
  final int recalls;
  final bool skill;
  final bool claimed;
  static const bonus = 10;
  static const target = 3;
  int get completed => [lesson, recalls >= target, skill].where((v) => v).length;
  bool get ready => completed >= 2 && !claimed;

  Quests add({bool lesson = false, int recalls = 0, bool skill = false, bool claim = false}) => Quests(
        lesson: this.lesson || lesson,
        recalls: (this.recalls + recalls).clamp(0, target),
        skill: this.skill || skill,
        claimed: claimed || claim,
      );

  Map<String, dynamic> toJson() => {'lesson': lesson, 'recalls': recalls, 'skill': skill, 'claimed': claimed};
  factory Quests.fromJson(Map<String, dynamic> data) => Quests(
        lesson: data['lesson'] == true,
        recalls: (data['recalls'] as int? ?? 0).clamp(0, target),
        skill: data['skill'] == true,
        claimed: data['claimed'] == true,
      );
}
