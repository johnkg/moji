# Friends and the weekly ranking: setup

The friends feature needs a small server. Without one the app works exactly as before and
the Friends card is hidden. The server is a free Supabase project (Postgres). Nothing in the
app depends on Supabase specifically: `lib/social/social_service.dart` is the only place
that talks to it.

## What friends can see

Your chosen name, level, streak, and XP per day for the last two weeks. Nothing else: no
email, no account, no lesson content. You find each other with a private 8-character code.
Adding a friend is mutual.

## Set it up

1. Create a project at supabase.com.
2. Open **SQL Editor**, paste all of `backend/schema.sql`, and run it. It is safe to run again.
3. Open **Project Settings > API** and copy the **Project URL** and the **anon public** key.
4. Build with them:

   ```
   flutter build web --release \
     --dart-define=SUPABASE_URL=https://YOURPROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```

   For `flutter run`, pass the same two flags.
5. For GitHub Pages, add repository secrets `SUPABASE_URL` and `SUPABASE_ANON_KEY`
   (Settings > Secrets and variables > Actions). `.github/workflows/pages.yml` passes them
   to the build. With the secrets unset, the site builds without friends.

The anon key is meant to be public; it ships in the web app. Safety comes from the schema:
row level security is on with no policies, so the tables cannot be read directly, and the only
way in is the `moji_*` functions, each of which checks a secret token that stays on the device.

## How it works

- Each device makes a random secret token. The server stores only its hash.
- `moji_join` creates the player and returns the friend code. `moji_sync` saves streak, level
  and recent daily XP. `moji_add_friend` and `moji_remove_friend` manage friends.
  `moji_circle` returns you and your friends.
- The ranking is XP from Monday of the current week, computed on the device.
- The app sends your numbers a few seconds after you earn XP, and when you open the Friends
  screen.

## Limits to know about

- There is no sign-in. Losing the browser data loses the identity, and you join again under
  a new code. Friends then add the new one.
- Anyone who has the anon key could call the functions in bulk, so a determined person could
  create many players. If that matters, add rate limiting (Supabase Edge Function or a
  `pg_cron` cleanup of players with no recent days) before opening the app widely.
- Names are not moderated. Friends only ever see names of people whose code they typed.
