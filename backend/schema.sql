-- Moji friends and weekly ranking. Run this once in a Supabase project
-- (SQL editor), or in any Postgres 13+ with the pgcrypto extension.
--
-- Design: no accounts. Each device keeps a random secret token and the server
-- stores only its SHA-256 hash. Tables are closed to direct access; the app
-- calls the moji_* functions below (as Supabase RPC), which check the token.
-- Friends are added by a private code, so nobody is shown to strangers.

create extension if not exists pgcrypto;

create table if not exists moji_players (
  id         uuid primary key default gen_random_uuid(),
  token_hash text not null unique,
  code       text not null unique,
  name       text not null check (char_length(name) between 1 and 24),
  streak     int  not null default 0 check (streak between 0 and 100000),
  level      int  not null default 1 check (level between 1 and 100000),
  created_at timestamptz not null default now(),
  seen_at    timestamptz not null default now()
);

create table if not exists moji_days (
  player uuid not null references moji_players (id) on delete cascade,
  day    date not null,
  xp     int  not null check (xp between 0 and 5000),
  primary key (player, day)
);

create table if not exists moji_friends (
  a uuid not null references moji_players (id) on delete cascade,
  b uuid not null references moji_players (id) on delete cascade,
  primary key (a, b),
  check (a <> b)
);

alter table moji_players enable row level security;
alter table moji_days    enable row level security;
alter table moji_friends enable row level security;
-- No policies: only the security-definer functions below can touch the tables.

-- The player who owns a token, or an error.
create or replace function moji_player(p_token text) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare found uuid;
begin
  if p_token is null or char_length(p_token) < 24 then
    raise exception 'bad token' using errcode = '28000';
  end if;
  select id into found from moji_players
   where token_hash = encode(digest(p_token, 'sha256'), 'hex');
  if found is null then
    raise exception 'unknown player' using errcode = '28000';
  end if;
  return found;
end $$;

-- Creates the player for this token, or renames them. Returns their friend code.
create or replace function moji_join(p_token text, p_name text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  hash text;
  new_code text;
  result text;
  clean text := btrim(coalesce(p_name, ''));
begin
  if p_token is null or char_length(p_token) < 24 then
    raise exception 'bad token' using errcode = '28000';
  end if;
  if char_length(clean) not between 1 and 24 then
    raise exception 'name must be 1 to 24 characters';
  end if;
  hash := encode(digest(p_token, 'sha256'), 'hex');

  update moji_players set name = clean, seen_at = now()
   where token_hash = hash returning code into result;
  if result is not null then
    return result;
  end if;

  loop
    new_code := '';
    for i in 1..8 loop
      new_code := new_code || substr(alphabet, 1 + floor(random() * char_length(alphabet))::int, 1);
    end loop;
    begin
      insert into moji_players (token_hash, code, name) values (hash, new_code, clean);
      return new_code;
    exception when unique_violation then
      -- a clash on the code (rare): try another
      null;
    end;
  end loop;
end $$;

-- Saves the player's streak, level and recent days. p_days looks like
-- {"2026-12-10": 40, "2026-12-09": 25}. A day's XP only ever goes up.
create or replace function moji_sync(p_token text, p_streak int, p_level int, p_days jsonb) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare
  me uuid := moji_player(p_token);
  entry record;
  n int := 0;
begin
  update moji_players
     set streak = least(greatest(coalesce(p_streak, 0), 0), 100000),
         level  = least(greatest(coalesce(p_level, 1), 1), 100000),
         seen_at = now()
   where id = me;

  if p_days is not null and jsonb_typeof(p_days) = 'object' then
    for entry in select key, value from jsonb_each_text(p_days) loop
      n := n + 1;
      exit when n > 31;
      insert into moji_days (player, day, xp)
      values (me, entry.key::date, least(greatest(entry.value::int, 0), 5000))
      on conflict (player, day) do update set xp = greatest(moji_days.xp, excluded.xp);
    end loop;
  end if;
end $$;

-- Adds a friend by code, both ways. Returns their name.
create or replace function moji_add_friend(p_token text, p_code text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  me uuid := moji_player(p_token);
  other uuid;
  other_name text;
begin
  select id, name into other, other_name from moji_players where code = upper(btrim(p_code));
  if other is null then
    raise exception 'no player has that code';
  end if;
  if other = me then
    raise exception 'that is your own code';
  end if;
  insert into moji_friends (a, b) values (me, other), (other, me) on conflict do nothing;
  return other_name;
end $$;

create or replace function moji_remove_friend(p_token text, p_code text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare
  me uuid := moji_player(p_token);
  other uuid;
begin
  select id into other from moji_players where code = upper(btrim(p_code));
  if other is not null then
    delete from moji_friends where (a = me and b = other) or (a = other and b = me);
  end if;
end $$;

-- You and your friends: name, code, streak, level and the last three weeks of XP.
create or replace function moji_circle(p_token text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare
  me uuid := moji_player(p_token);
begin
  return coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'code', p.code,
        'name', p.name,
        'streak', p.streak,
        'level', p.level,
        'me', p.id = me,
        'days', coalesce((
          select jsonb_object_agg(to_char(d.day, 'YYYY-MM-DD'), d.xp)
            from moji_days d
           where d.player = p.id and d.day >= current_date - 21
        ), '{}'::jsonb)
      )
      order by (p.id = me) desc, p.name
    )
    from moji_players p
    where p.id = me
       or p.id in (select b from moji_friends where a = me)
  ), '[]'::jsonb);
end $$;

-- The app may only call the functions, never read the tables.
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'anon') then
    revoke all on moji_players, moji_days, moji_friends from anon, authenticated;
    revoke all on function moji_player(text) from public, anon, authenticated;
    grant execute on function
      moji_join(text, text), moji_sync(text, int, int, jsonb), moji_add_friend(text, text),
      moji_remove_friend(text, text), moji_circle(text)
      to anon, authenticated;
  end if;
end $$;
