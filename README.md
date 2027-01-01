# Moji

Learn to read and speak basic Japanese and Mandarin. Flutter, web-first.

## Learning foundations in progress

Use **Explore → Character guide → Practice parts** for five questions in the selected language. Spot a shape in two characters, then compare visible parts with dictionary lookup keys. Each answer shows the guide note. Retry missed questions or replay with shuffled choices. From the results, select **Try a new shape** to recall the part on the left and recognize it in a new position. The two-question challenge has its own retry and replay controls. Scores stay in this session and leave XP and scheduled reviews unchanged.

Open **Explore → Character guide → Index** for the offline character decks. The current 60 kanji and 95 hanzi cards contain 126 distinct forms, with 29 written identically in both decks. Filter by deck or select **Both** to compare readings and meanings. This matches exact written forms only. Use **Shared characters** for selected comparisons involving different forms.

Choose **Index → Parts** to browse [radical and component notes](docs/character-parts.md) on all 126 indexed forms. Search 也 to compare 他 and 她, then use **Radicals only** to restrict lookup to dictionary radicals. Memory tips describe ways to remember shapes.

The index shows the readings and senses included in Moji, with selected visual components and optional memory tips. It does not establish JLPT or HSK coverage. The character guide also has curated examples beyond the indexed decks.

## Version 2.2 · Real Conversations

Open **Explore → Real conversations** for ten everyday situations per language. Each scene has a listening question and two valid replies with different endings. Expand Grammar to hear shorter chunks and read the explanation. Replay the model and repeat aloud, optionally checking the recognized words with the microphone.

- Playback uses a device voice at 0.6×, 0.8×, 1× or 1.2×. If a compatible voice is unavailable, use the transcript. Speech recognition checks words, not individual sounds or tones.
- Earn listening credit by answering correctly on the first try without the transcript. Visit both endings and earn listening credit to master a scene. Speaking matches are tracked separately. Progress is stored in local stats and included in backups.
- **Explore → Shared characters** compares Japanese and Mandarin readings, simplified forms and differences in meaning.

## Version 2.1

- Expand **Daily missions** on Learn. The order adapts to due reviews, missed items and completed activities. Finish any two missions to claim 10 XP once per local day across both languages. The third is optional.
- **Mistake practice** appears in Practice when a completed lesson or flashcard review records a missed card. Quick recall asks up to five questions, awards 1 XP per correct answer and never reschedules reviews. Correct answers lower an item's priority.
- Open **Character mastery** from Practice or Profile to inspect kana, kanji or hanzi. Cards due for review or with unresolved mistakes need another look. Retained cards have an interval of at least 21 days.
- Learn shows the current stage in groups of four units. The mascot reacts to answers and celebrates completed lessons. Reduced motion follows device settings.
- Older saves and backups start with empty mission counters and mistake history. Existing review schedules still inform the daily plan and mastery grid.

## Version 2.0

New learners choose Japanese or Mandarin, a starting course and a daily XP goal. Saved learners skip setup. The existing progress and backup formats are unchanged.

- **Learn** shows the next unit and a connected course roadmap. Tap locked units for prerequisites.
- **Practice** opens speaking and handwriting drills for unlocked material.
- **Explore** includes chapter stories and a phrasebook with audio.
- **Review** groups due cards, weak cards and individual decks.
- **Profile** covers goals, progress, friends when configured, and backups.

Lessons show the current phase, answer feedback, first-try score and a shortcut to the next unit.

## First run

```
cd moji
flutter create . --platforms=web,android   # adds web/ and android/ folders, keeps lib/
flutter pub get
flutter test
flutter run -d chrome
```

## Deployment

Every push to `main` runs `.github/workflows/pages.yml`: analyze, test, build web, deploy to GitHub Pages.

One-time setup: repo Settings > Pages > Source: **GitHub Actions**. Free Pages needs a public repo.

Site: https://johnkg.github.io/moji/

## Course content

Each language has two paths. Units unlock in order inside each path.

- **Speak** (sound first): phrases shown in romaji or pinyin, native text small. Exercises: see the phrase and pick its meaning, hear it and pick its meaning. Japanese and Mandarin: 3 units each, 12 phrases each, then an "Everyday sentences" path of 8 units and 41 sentences each (introductions, what and where, wants, eating out, directions, getting help, small talk).
- **Read**: a short explanation, each new character with a memory hint and audio, then read it, hear it, and read words built from it.
  - Japanese: all 46 hiragana and all 46 katakana, 10 units each.
  - Japanese kanji: 60 common kanji in 12 units (numbers, days, nature, body, people, size, school, verbs, travel), each with the reading you meet first, other readings in the hint, and compound words (日本, 学校, 月曜日). Learn the kana first.
  - Japanese extras for each script: voiced sounds (が, ざ, だ, ば) and handakuten (ぱ), combined sounds (きゃ, しゅ, ちょ), small っ, and the katakana long mark ー. 12 units for hiragana, 13 for katakana. Words in these units use the basic kana of the same script, so do the basic path first.
  - Mandarin: tones, numbers 1 to 10, and about 90 more common hanzi in 20 units (family, school, food, verbs, time, directions, qualities, question words), with compound words built from characters already taught.
- Wrong answers come back once. Finishing a unit puts its items into flashcard review, due the next day.
- Flashcard decks with spaced repetition (SM-2 style, Again / Hard / Good / Easy)
- Audio: recorded voice clips for every Japanese and Mandarin character, word, phrase and sentence (generated with the open-source Kokoro model, see `tool/AUDIO_NOTES.md`), with device or browser text-to-speech as the fallback
- **Everyday words** (a speaking path for each language): 18 units, 95 words each. Numbers, days of the week, today and tomorrow, months, colours, food, drinks, family, places, travel, shopping and weather.
- **Mixed review**: a tile above each language's flashcard decks that mixes the cards needing the most work from every deck of that language (forgotten before, then most overdue), up to 20 at a time.
- **Pinyin sounds** (a reading path for Mandarin, 44 syllables in 11 units): hear a syllable and pick the pinyin, with the confusable sounds grouped together (b p m f, d t n l, g k h, j q x, zh ch sh r, z c s), then vowels, compound and nasal endings, and ü. Each syllable has its own recorded clip.
- **Read: sentences** (new path for each language): 8 units of 5 sentences each, in kana for Japanese (は, です, か, の, を, に, で, も, と, い-adjectives, not and past) and in the hanzi already learned for Mandarin (是, 吗, 不, 很, 的, 想, question words, time words). Each sentence is read and matched to its meaning, completed by picking the missing particle, heard and matched to the written sentence, and built by tapping word chips into the right order.
- **Write** (pencil button on kana and Mandarin hanzi units; combined sounds like きゃ are written one character at a time, and the long mark ー has no pencil button): for each character, watch the strokes in order, trace over a guide, then write from memory. The check is loose: each stroke must start and end near the right place and go the right way. 5 XP per character written from memory.
- **Home screen**: a language switch (Japanese or Mandarin), today's progress towards your daily goal, a Continue card that jumps to your next unfinished unit, then collapsible course sections (Speak, Read) with a progress bar each, and the flashcard decks folded away.
- **Daily goal**: pick 20, 30, 50 or 100 XP a day. Today's progress shows on the home screen, and reaching it is celebrated on the finished screen.
- **Progress screen** (the chart icon): level, current and best streak, days the goal was reached, XP for the last 7 days, lessons and flashcards per language (including how many are well known), the cards you forget most, and your badges.
- **Badges**: milestones for lessons finished, streaks, daily goals, levels, flashcards reviewed and characters written, plus one for finishing each course.
- **Streak freeze**: reaching a 7-day streak earns a freeze (up to two saved). A freeze covers one missed day, so a single slip does not end a long streak. The home screen says when one has covered a day.
- **Story** (each language): a trip told in 8 chapters (Mike in Tokyo, Mark in Beijing). Each chapter is a short scene and 4 to 6 spoken lines taken from the Everyday sentences path, so every line has a recorded clip. A chapter opens as you finish lessons in that language, and the English can be hidden to read and listen first.
- **Your week** (on the progress screen): XP, days studied, days at your goal, a day-by-day chart, the streak and freezes, and a line comparing with the week before. "Copy my week" puts a one-line summary on the clipboard to share.
- **Dark mode**: follows the device by default. The moon/sun icon on the home screen switches between Same as device, Light and Dark, and the choice is remembered. Colours come from one seed for both themes; the green "right" colours have separate light and dark values that keep 4.5:1 contrast (`lib/theme/app_theme.dart`).
- **Install and offline**: Moji is a PWA. Chrome and Edge offer an install icon in the address bar, Android and desktop get an **Install app** button in Settings, and on iPhone use Share, then Add to Home Screen. After the first visit the whole app (lessons, audio, drawing engine, about 17 MB) is kept on the device and opens with no connection. A new deploy replaces the kept copy by itself. Details below.
- **Backup and restore** (Settings, the gear icon): progress lives only in the browser, so Save backup file downloads one JSON file with your flashcards, finished lessons and stats. Restore from file (or paste copied text) shows what is on this device next to what is in the backup, asks first, and offers Undo. The friends identity and the theme are not in a backup.
- **Say it aloud** (speaking units): the microphone listens, and the phrase is scored loosely against what you should have said, so an accent is not penalised, only wrong words. Each phrase said well earns 3 XP once. If the browser has no speech recognition (Firefox) or the microphone is blocked, it falls back to repeat-after-me with no XP. Skip and Try again are always there. Best in Chrome or Edge; recognition runs on the browser's own service, so it needs a connection.
- **Friends and weekly ranking** (optional): add friends by a private code and compare XP from Monday, streaks and a "together" streak. It needs a small server and is hidden until one is configured: see [docs/social-setup.md](docs/social-setup.md). The server SQL is `backend/schema.sql`.
- XP, levels and a daily streak. A unit gives 20 XP (5 on a redo) plus 2 per exercise right first try; a flashcard not marked Again gives 2. A level is 100 XP. The streak counts days in a row with any activity.
- Progress saved on device

## Layout

- `assets/lessons/*.json` - courses and units. Edit `tool/gen_lessons.py`, then `python3 tool/gen_lessons.py`.
- `assets/story/*.json` - the story chapters. Edit `tool/gen_story.py`, then `python3 tool/gen_story.py`. Lines are looked up in the lesson courses, so they always match a lesson item and have audio.
- `assets/decks/*.json` - flashcards. Edit `tool/gen_decks.py`, then `python3 tool/gen_decks.py`.
- `lib/lessons/exercise.dart` - builds the exercises for a unit.
- `lib/srs/scheduler.dart` - `Scheduler` interface; swap SM-2 for FSRS here.
- `lib/services/progress_store.dart` - `ProgressStore` interface; swap for SQLite or sync here.
- `lib/services/speaker.dart` - `Speaker` interface; swap for recorded audio or cloud TTS here.

## Content and licences

All deck content is hand-written for this project.

**Kokoro** (voice clips in `assets/audio/`): model by hexgrad, Apache-2.0, run through kokoro-onnx. Voices `jf_alpha` and `zm_yunxi`. The clips are generated audio; regenerate them with `tool/gen_audio.py`.

**KanjiVG** (stroke order of hiragana, katakana and the first 60 kanji, `assets/strokes/ja_kana.json`): Copyright (C) 2009-2011 Ulrich Apel, licensed CC BY-SA 3.0, http://kanjivg.tagaini.net. The file is a modified version (paths sampled into points; small ゃゅょ ャュョ derived from や ゆ よ ヤ ユ ヨ by scaling and moving them) and stays under the same licence. Regenerate with `tool/gen_strokes.py`.

**Make Me a Hanzi** via hanzi-writer-data (stroke order of the Mandarin hanzi, `assets/strokes/zh_hanzi.json`): outlines from Arphic Technology fonts, Arphic Public License, text in `assets/strokes/ARPHICPL.TXT`. The file is a modified version (centre lines only, rescaled). Regenerate with `tool/gen_hanzi_strokes.py`.

When adding CC-CEDICT, JMdict, KanjiVG or Tatoeba data, record the licence here.

## Install and offline: how it works

- `web/` is committed: `index.html`, `manifest.json`, icons, `flutter_bootstrap.js` and `sw.js`. Flutter's own service worker is deprecated and only removes itself, so `flutter_bootstrap.js` leaves it out and `index.html` registers Moji's `sw.js` after the first screen is drawn.
- `sw.js` is a template. After `flutter build web`, run `python3 tool/make_sw.py build/web` (CI does). It writes a version (a hash of the files) and the list of files to keep. With no version stamped, the worker only keeps what you visit.
- Install keeps files a few at a time, skips ones it already has, retries failures, and fails (to be retried on the next visit) rather than switching to a copy with holes in it.
- Only the drawing engine build the browser uses is kept up front (Chrome and Edge versus the rest), about 17 MB in Chrome. Friends requests and anything off-site are never kept.
- Icons are drawn by `python3 tool/gen_icons.py` (needs Pillow and a CJK font). The manifest colours match the app's teal.
- Back up before clearing browser data: removing site data also removes the kept copy and the progress.

## Next

1. Check speech recognition and the friends server on real devices (both were only tested with fakes and a local Postgres here).
2. Friends hardening if it opens widely: rate limits and name moderation (docs/social-setup.md, "Limits").
3. Voice follow-ups: Korean needs another voice source; Japanese word-final ん and combined sounds are the weakest clips (tool/AUDIO_NOTES.md)
