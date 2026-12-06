import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_check.dart';

/// Recognises speech with the browser or device recogniser (Chrome and Edge on
/// the web, and the system recogniser on Android and iOS).
class DeviceSpeechListener implements SpeechListener {
  DeviceSpeechListener({SpeechToText? engine}) : _stt = engine ?? SpeechToText();

  final SpeechToText _stt;

  static const Map<String, String> _locales = {'ja': 'ja-JP', 'zh': 'zh-CN'};

  bool? _ready;
  Completer<SpeechOutcome>? _pending;
  List<String> _partial = const [];

  Future<bool> _init() async {
    if (_ready != null) return _ready!;
    try {
      _ready = await _stt.initialize(onError: _onError, onStatus: _onStatus);
    } catch (error) {
      debugPrint('Speech recognition could not start: $error');
      _ready = false;
    }
    return _ready!;
  }

  @override
  Future<bool> isAvailable() => _init();

  void _finish(SpeechOutcome outcome) {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) pending.complete(outcome);
  }

  void _onError(SpeechRecognitionError error) {
    final id = error.errorMsg;
    if (id.contains('permission') || id == 'not-allowed' || id == 'service-not-allowed') {
      _finish(const SpeechOutcome.problem(SpeechProblem.permissionDenied));
    } else if (id.contains('no_match') || id.contains('no-speech') || id.contains('timeout')) {
      _finish(SpeechOutcome.problem(SpeechProblem.nothingHeard));
    } else {
      debugPrint('Speech recognition error: $id');
      _finish(const SpeechOutcome.problem(SpeechProblem.failed));
    }
  }

  void _onStatus(String status) {
    if (status != 'done' && status != 'notListening') return;
    // The last result can arrive just after the status.
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      _finish(_partial.isNotEmpty
          ? SpeechOutcome.heard(_partial)
          : const SpeechOutcome.problem(SpeechProblem.nothingHeard));
    });
  }

  @override
  Future<SpeechOutcome> listen(String lang) async {
    if (!await _init()) return const SpeechOutcome.problem(SpeechProblem.unavailable);
    await cancel();
    _partial = const [];
    final pending = _pending = Completer<SpeechOutcome>();
    try {
      await _stt.listen(
        onResult: (result) {
          final words = [
            for (final alt in result.alternates)
              if (alt.recognizedWords.trim().isNotEmpty) alt.recognizedWords,
          ];
          if (words.isNotEmpty) _partial = words;
          if (result.finalResult) _finish(_partial.isNotEmpty ? SpeechOutcome.heard(_partial) : SpeechOutcome.problem(SpeechProblem.nothingHeard));
        },
        listenOptions: SpeechListenOptions(
          localeId: _locales[lang] ?? lang,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );
    } catch (error) {
      debugPrint('Speech recognition failed: $error');
      _finish(const SpeechOutcome.problem(SpeechProblem.failed));
    }
    final outcome = await pending.future.timeout(
      const Duration(seconds: 11),
      onTimeout: () => _partial.isNotEmpty
          ? SpeechOutcome.heard(_partial)
          : const SpeechOutcome.problem(SpeechProblem.nothingHeard),
    );
    if (_stt.isListening) await _stt.stop();
    return outcome;
  }

  @override
  Future<void> cancel() async {
    _finish(const SpeechOutcome.problem(SpeechProblem.nothingHeard));
    _pending = null;
    if (_ready == true && _stt.isListening) await _stt.cancel();
  }
}
