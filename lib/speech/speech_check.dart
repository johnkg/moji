/// Checking what a learner said against what they were meant to say. Pure logic
/// and a small interface, so it can be tested without a microphone.

enum SpeechProblem {
  /// This browser or device cannot listen.
  unavailable,

  /// The microphone was refused.
  permissionDenied,

  /// It listened but heard nothing it could make words of.
  nothingHeard,

  /// Something else went wrong.
  failed,
}

/// What came back from one listen: the words it thought it heard (best guess
/// first), or the reason there are none.
class SpeechOutcome {
  const SpeechOutcome.heard(this.heard) : problem = null;
  const SpeechOutcome.problem(SpeechProblem this.problem) : heard = const [];

  final List<String> heard;
  final SpeechProblem? problem;

  bool get ok => problem == null && heard.isNotEmpty;
}

/// Listens to the microphone once. Swap this for another recogniser here.
abstract class SpeechListener {
  /// True when this device or browser can recognise speech.
  Future<bool> isAvailable();

  /// Listens for one phrase in [lang] ('ja' or 'zh').
  Future<SpeechOutcome> listen(String lang);

  /// Stops listening and throws away anything heard.
  Future<void> cancel();
}

/// A listener for places with no speech recognition. Used until a real one is given.
class UnavailableListener implements SpeechListener {
  const UnavailableListener();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<SpeechOutcome> listen(String lang) async => const SpeechOutcome.problem(SpeechProblem.unavailable);

  @override
  Future<void> cancel() async {}
}

enum Verdict { good, close, miss }

class SpeechScore {
  const SpeechScore(this.similarity, this.heard);

  /// 0 to 1, for the best of the guesses.
  final double similarity;

  /// The guess that matched best.
  final String heard;

  Verdict get verdict {
    if (similarity >= goodAt) return Verdict.good;
    if (similarity >= closeAt) return Verdict.close;
    return Verdict.miss;
  }

  static const double goodAt = 0.8;
  static const double closeAt = 0.5;
}

/// Lower case, no spaces or punctuation, and for Japanese katakana written as
/// hiragana, so "コーヒー" and "こーひー" count as the same.
String normalizeSpoken(String text, String lang) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    if (_dropped.hasMatch(ch)) continue;
    if (lang == 'ja' && rune >= 0x30A1 && rune <= 0x30F6) {
      buffer.writeCharCode(rune - 0x60);
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

final RegExp _dropped = RegExp(r'[\s\p{P}\p{S}]', unicode: true);

/// How alike two texts are, from 0 (nothing in common) to 1 (the same).
double similarity(String a, String b) {
  if (a.isEmpty && b.isEmpty) return 1;
  if (a.isEmpty || b.isEmpty) return 0;
  final x = a.runes.toList();
  final y = b.runes.toList();
  var previous = List<int>.generate(y.length + 1, (j) => j);
  for (var i = 1; i <= x.length; i++) {
    final current = List<int>.filled(y.length + 1, 0)..[0] = i;
    for (var j = 1; j <= y.length; j++) {
      final cost = x[i - 1] == y[j - 1] ? 0 : 1;
      current[j] = [previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost].reduce((p, q) => p < q ? p : q);
    }
    previous = current;
  }
  final longest = x.length > y.length ? x.length : y.length;
  return 1 - previous[y.length] / longest;
}

/// Scores what was heard against [target]. The recogniser often offers several
/// guesses, so the best one counts. The check is loose on purpose: a recogniser
/// is not a teacher, and the point is to say it aloud.
SpeechScore scoreSpeech(String target, List<String> heard, String lang) {
  final want = normalizeSpoken(target, lang);
  var best = const SpeechScore(0, '');
  for (final guess in heard) {
    final s = similarity(want, normalizeSpoken(guess, lang));
    if (s > best.similarity || best.heard.isEmpty) best = SpeechScore(s, guess);
  }
  return best;
}
