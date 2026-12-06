import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/story.dart';

/// Story files under assets/story/, one per language.
const List<String> storyFiles = ['ja', 'zh'];

Story parseStory(String source) => Story.fromJson(jsonDecode(source) as Map<String, dynamic>);

Future<List<Story>> loadStories() async {
  return [
    for (final name in storyFiles) parseStory(await rootBundle.loadString('assets/story/$name.json')),
  ];
}
