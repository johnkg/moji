import 'dart:convert';

import 'package:flutter/services.dart';

class Line {
  Line.fromJson(Map<String, dynamic> data)
      : parts = (data['parts'] as List).cast<String>(),
        reading = data['reading'] as String,
        meaning = data['meaning'] as String,
        grammar = data['grammar'] as String;
  final List<String> parts;
  final String reading, meaning, grammar;
  String get text => parts.join();
}

class Branch {
  Branch.fromJson(Map<String, dynamic> data)
      : reply = Line.fromJson(data['reply']),
        result = Line.fromJson(data['result']);
  final Line reply, result;
}

class Dialogue {
  Dialogue.fromJson(Map<String, dynamic> data)
      : id = data['id'],
        lang = data['lang'],
        title = data['title'],
        name = data['name'],
        distractors = (data['distractors'] as List).cast<String>(),
        prompt = Line.fromJson(data['prompt']),
        branches = [for (final branch in data['branches']) Branch.fromJson(branch)];
  final String id, lang, title, name;
  final List<String> distractors;
  final Line prompt;
  final List<Branch> branches;

  String ending(int index) => '$id/ending/$index';
  String get listening => '$id/listening';
  String get spoken => '$id/spoken';
  int endings(Set<String> saved) => branches.asMap().keys.where((i) => saved.contains(ending(i))).length;
  bool mastered(Set<String> saved) => endings(saved) == branches.length && saved.contains(listening);
}

List<Dialogue> parseDialogues(String json) => [for (final row in jsonDecode(json)) Dialogue.fromJson(row)];
Future<List<Dialogue>> loadDialogues() async =>
    parseDialogues(await rootBundle.loadString('assets/conversations.json'));
