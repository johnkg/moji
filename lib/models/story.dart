/// One spoken line of a story: who says it, in the language being learned.
class StoryLine {
  const StoryLine({required this.who, required this.native, required this.reading, required this.meaning});

  final String who;
  final String native;
  final String reading;
  final String meaning;

  factory StoryLine.fromJson(Map<String, dynamic> json) => StoryLine(
        who: json['who'] as String,
        native: json['native'] as String,
        reading: json['reading'] as String,
        meaning: json['meaning'] as String,
      );
}

/// A short scene and the lines spoken in it. Opens once [unlockAt] lessons are finished.
class StoryChapter {
  const StoryChapter({
    required this.id,
    required this.title,
    required this.unlockAt,
    required this.scene,
    required this.lines,
  });

  final String id;
  final String title;
  final int unlockAt;
  final String scene;
  final List<StoryLine> lines;

  factory StoryChapter.fromJson(Map<String, dynamic> json) => StoryChapter(
        id: json['id'] as String,
        title: json['title'] as String,
        unlockAt: (json['unlockAt'] as num).toInt(),
        scene: json['scene'] as String,
        lines: [for (final l in json['lines'] as List<dynamic>) StoryLine.fromJson(l as Map<String, dynamic>)],
      );
}

/// A trip told in chapters, for one language.
class Story {
  const Story({required this.lang, required this.title, required this.intro, required this.chapters});

  final String lang;
  final String title;
  final String intro;
  final List<StoryChapter> chapters;

  bool isOpen(StoryChapter chapter, int lessonsDone) => lessonsDone >= chapter.unlockAt;

  /// How many chapters are open after [lessonsDone] finished lessons.
  int openCount(int lessonsDone) => chapters.where((c) => isOpen(c, lessonsDone)).length;

  /// The first chapter that is still closed, or null when all are open.
  StoryChapter? nextClosed(int lessonsDone) {
    for (final c in chapters) {
      if (!isOpen(c, lessonsDone)) return c;
    }
    return null;
  }

  factory Story.fromJson(Map<String, dynamic> json) => Story(
        lang: json['lang'] as String,
        title: json['title'] as String,
        intro: json['intro'] as String,
        chapters: [
          for (final c in json['chapters'] as List<dynamic>) StoryChapter.fromJson(c as Map<String, dynamic>),
        ],
      );
}
