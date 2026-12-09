-- =====================================================================
-- UNIT 2b JEOPARDY on Supabase
-- Lives in the same Supabase project as the homework platforms and the hall pass.
-- Teachers log in with their AP Stats homework teacher password (aps_teacher_check).
-- Students join with a short code and never log in.
--
-- Questions and answers are stored HERE, not in the web page, so students can't
-- find the key in the page source. A student's screen only receives the question
-- the teacher has opened, and the answer only after the teacher reveals it.
--
-- Adds new jp_ tables and functions only. Does not touch homework or hall pass data.
-- Safe to re-run (re-running also refreshes the question bank).
-- =====================================================================

-- ---------- TABLES ----------
create table if not exists jp_banks (
  id         text primary key,             -- 'unit2b'
  title      text not null,
  data       jsonb not null,               -- {categories:[{name, stem, questions:[{id, pts, q, extra, a:[lines], note}]}]}
  updated_at timestamptz not null default now()
);

create table if not exists jp_games (
  code       text primary key,             -- join code, e.g. 'K7QM'
  teacher_id int  not null references aps_teachers(id) on delete cascade,
  bank_id    text not null references jp_banks(id) on delete cascade,
  state      jsonb not null,               -- teams, scores, turn, used squares, open question, timer
  ver        int  not null default 1,      -- bumps on every change (stops two teacher devices overwriting each other)
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists jp_games_teacher on jp_games(teacher_id, updated_at desc);

-- No policies: the tables can only be reached through the functions below.
alter table jp_banks enable row level security;
alter table jp_games enable row level security;

-- ---------- QUESTION BANK: Math Medic Unit 2b Review FRQs ----------
insert into jp_banks(id, title, data) values ('unit2b', 'Unit 2b Review', $j${
"categories": [
 {"name": "Screen Time",
  "stem": "Trusha’s phone keeps track of her screen time. Over the past year, her screen time has followed an approximately normal distribution with a mean of 255 minutes and a standard deviation of 29 minutes. Suppose a day from the past year is randomly selected and Trusha’s screen time from that day is recorded.",
  "questions": [
   {"id": "A1", "pts": 100,
    "q": "Identify and classify the random variable of interest.",
    "a": ["Trusha’s screen time (in minutes) on the randomly selected day.",
          "Quantitative. It is a continuous random variable, since time can take any value in an interval."]},
   {"id": "A2", "pts": 200,
    "q": "Calculate the probability that Trusha’s screen time on that randomly selected day is less than 4 hours.",
    "a": ["4 hours = 240 minutes.",
          "Normal distribution, μ = 255, σ = 29: X ~ N(255, 29).",
          "z = (240 − 255) ÷ 29 ≈ −0.52",
          "P(X < 240) ≈ 0.302"]},
   {"id": "A3", "pts": 300,
    "q": "Suppose five days from the past year are randomly selected. Calculate the probability Trusha’s screen time is less than 4 hours for none of the randomly selected days.",
    "a": ["For one day, P(less than 4 hours) = 0.302.",
          "P(none) = (1 − 0.302)⁵ ≈ 0.166",
          "OR binomial with n = 5, p = 0.302: P(X = 0) ≈ 0.166"],
    "note": "The key shows 0.1657 (from p rounded to 0.302) and 0.166. Using the unrounded p ≈ 0.3025 gives 0.1651. Accept any of these."},
   {"id": "A4", "pts": 400,
    "extra": "Trusha’s friend Mariana has also been tracking her screen time over the past year. Her screen time is approximately normally distributed with a mean of 245 minutes and a standard deviation of 37 minutes. A day from the past year is randomly selected for Trusha, and a separate day is randomly selected for Mariana.",
    "q": "Describe the distribution of the difference in screen time for Trusha and Mariana.",
    "a": ["D = T − M",
          "Shape: approximately normal (a difference of independent normal random variables).",
          "μ_D = μ_T − μ_M = 255 − 245 = 10 minutes",
          "σ_D = √(σ_T² + σ_M²) = √(29² + 37²) ≈ 47.011 minutes",
          "D ~ N(10, 47.011)"]},
   {"id": "A5", "pts": 500,
    "extra": "Trusha’s friend Mariana has also been tracking her screen time over the past year. Her screen time is approximately normally distributed with a mean of 245 minutes and a standard deviation of 37 minutes. A day from the past year is randomly selected for Trusha, and a separate day is randomly selected for Mariana.",
    "q": "Calculate the probability that the screen time for Trusha’s randomly selected day is less than the screen time for Mariana’s randomly selected day.",
    "a": ["Trusha less than Mariana means D = T − M < 0.",
          "Normal distribution, μ = 10, σ = 47.011: D ~ N(10, 47.011).",
          "z = (0 − 10) ÷ 47.011 ≈ −0.21",
          "P(D < 0) ≈ 0.416"]}
  ]},
 {"name": "Lock Screen: One Day",
  "stem": "Every hour, Trusha’s phone randomly selects one of the photos from her “Favorites” album for her lock screen wallpaper, with replacement. In Trusha’s “Favorites” album, 3.8% of the photos are of her dog, Mance. For one 24-hour period, Trusha records the number of lock screen photos that are of Mance.",
  "questions": [
   {"id": "B1", "pts": 100,
    "q": "Define the random variable of interest and state how the variable is distributed.",
    "a": ["X = the number of lock screen photos that are of Trusha’s dog Mance in one 24-hour period.",
          "Binomial with n = 24 and p = 0.038.",
          "Binary: Mance or not. Independent: chosen with replacement. Number: n = 24. Same probability: p = 0.038."]},
   {"id": "B2", "pts": 200,
    "q": "Calculate the probability that Trusha’s lock screen will display Mance as the wallpaper exactly 2 times in a 24-hour period.",
    "a": ["P(X = 2) = (24 choose 2)(0.038)²(0.962)²² ≈ 0.170",
          "OR binomial distribution, n = 24, p = 0.038: P(X = 2) ≈ 0.170"]},
   {"id": "B3", "pts": 300,
    "q": "Calculate the probability that Trusha’s lock screen will display Mance as the wallpaper at most 2 times in a 24-hour period.",
    "a": ["P(X ≤ 2) = P(X = 0) + P(X = 1) + P(X = 2)",
          "Binomial distribution, n = 24, p = 0.038",
          "P(X ≤ 2) ≈ 0.939"]},
   {"id": "B4", "pts": 400,
    "q": "Calculate the probability that Trusha’s lock screen will display Mance as the wallpaper at least 2 times in a 24-hour period.",
    "a": ["P(X ≥ 2) = P(X = 2) + P(X = 3) + … + P(X = 24)",
          "= 1 − P(X ≤ 1)",
          "Binomial distribution, n = 24, p = 0.038",
          "P(X ≥ 2) ≈ 0.231"]},
   {"id": "B5", "pts": 500,
    "q": "Calculate the probability that Trusha’s lock screen will NOT display Mance as the wallpaper in a 24-hour period.",
    "a": ["P(X = 0) = (0.962)²⁴ ≈ 0.395",
          "OR binomial distribution, n = 24, p = 0.038: P(X = 0) ≈ 0.395"]}
  ]},
 {"name": "Lock Screen: Two Weeks",
  "stem": "Every hour, Trusha’s phone randomly selects one of the photos from her “Favorites” album for her lock screen wallpaper, with replacement. In Trusha’s “Favorites” album, 3.8% of the photos are of her dog, Mance. For two straight weeks (336 hours), Trusha records the number of lock screen photos that are of Mance.",
  "questions": [
   {"id": "C1", "pts": 100,
    "q": "Is the 10% condition met? Explain.",
    "a": ["The 10% condition is not needed, since Trusha’s lock screen chooses photos from her Favorites album with replacement.",
          "With replacement, the selections are already independent."]},
   {"id": "C2", "pts": 200,
    "q": "Is the large counts condition met? Explain.",
    "a": ["n = 336, p = 0.038",
          "np = 336(0.038) = 12.768 ≥ 10",
          "n(1 − p) = 336(0.962) = 323.232 ≥ 10",
          "Yes, the large counts condition is met."]},
   {"id": "C3", "pts": 300,
    "q": "Why is checking the conditions important?",
    "a": ["We check the 10% condition when sampling without replacement, because independence is one of the binomial requirements (needed for calculating probabilities).",
          "We check large counts so that the normal approximation can be used."]},
   {"id": "C4", "pts": 400,
    "q": "Calculate the mean and standard deviation of the distribution of the number of photos of Mance in 336 lock screen photos.",
    "a": ["μ_X = np = 336(0.038) = 12.768",
          "σ_X = √(np(1 − p)) = √(336 · 0.038 · 0.962) ≈ 3.505"]},
   {"id": "C5", "pts": 500,
    "q": "Calculate the probability that the number of Mance photos on Trusha’s lock screen in 336 hours is more than 15.",
    "a": ["Normal approximation: X ≈ N(12.768, 3.505)",
          "Normal distribution, μ = 12.768, σ = 3.505",
          "P(X > 15) ≈ 0.262"],
    "note": "The key uses the normal approximation: Normal, μ = 12.768, σ = 3.505, P(X > 15) ≈ 0.262. The exact binomial answer is Binomial, n = 336, p = 0.038, P(X > 15) ≈ 0.213. Decide ahead of time whether you will accept it."}
  ]}
]}$j$::jsonb)
on conflict (id) do update set title = excluded.title, data = excluded.data, updated_at = now();

-- ---------- HELPERS ----------
create or replace function jp_teacher(p_password text) returns int
language plpgsql stable security definer set search_path = public as $$
declare t int;
begin
  t := aps_teacher_check(p_password);
  if t is null then raise exception 'Wrong password'; end if;
  return t;
end $$;

create or replace function jp_owned(p_teacher int, p_code text) returns jp_games
language plpgsql stable security definer set search_path = public as $$
declare g jp_games;
begin
  select * into g from jp_games where code = upper(trim(p_code));
  if not found or g.teacher_id <> p_teacher then raise exception 'That game is not one of yours.'; end if;
  return g;
end $$;

-- ---------- TEACHER API (homework teacher password) ----------
-- Who am I, which question banks exist, and my recent games (to resume one)
create or replace function jp_teacher_home(p_password text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t int;
begin
  t := jp_teacher(p_password);
  return jsonb_build_object(
    'me', (select name from aps_teachers where id = t),
    'banks', (select coalesce(jsonb_agg(jsonb_build_object('id', id, 'title', title) order by id), '[]') from jp_banks),
    'games', (select coalesce(jsonb_agg(jsonb_build_object('code', g.code, 'title', b.title, 'updated_at', g.updated_at,
                      'teams', jsonb_array_length(coalesce(g.state->'teams', '[]'))) order by g.updated_at desc), '[]')
                from jp_games g join jp_banks b on b.id = g.bank_id
               where g.teacher_id = t and g.updated_at > now() - interval '3 days'));
end $$;

-- The full bank WITH answers, for the teacher's screen only
create or replace function jp_teacher_bank(p_password text, p_code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t int; g jp_games;
begin
  t := jp_teacher(p_password);
  g := jp_owned(t, p_code);
  return (select jsonb_build_object('id', id, 'title', title, 'data', data) from jp_banks where id = g.bank_id);
end $$;

-- Start a new game: returns its join code
create or replace function jp_start(p_password text, p_bank text, p_teams jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t int; c text; teams jsonb; n int; i int;
  alphabet text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
begin
  t := jp_teacher(p_password);
  if not exists (select 1 from jp_banks where id = p_bank) then raise exception 'Unknown question set.'; end if;
  if jsonb_typeof(p_teams) <> 'array' then raise exception 'Teams must be a list.'; end if;
  n := jsonb_array_length(p_teams);
  if n < 1 or n > 12 then raise exception 'Use between 1 and 12 teams.'; end if;
  select jsonb_agg(jsonb_build_object('name', left(trim(x), 30), 'score', 0)) into teams
    from jsonb_array_elements_text(p_teams) x;
  if exists (select 1 from jsonb_array_elements(teams) e where e->>'name' = '') then raise exception 'Every team needs a name.'; end if;

  delete from jp_games where teacher_id = t and updated_at < now() - interval '7 days';   -- tidy up old games
  loop
    c := '';
    for i in 1..4 loop c := c || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1); end loop;
    exit when not exists (select 1 from jp_games where code = c);
  end loop;
  insert into jp_games(code, teacher_id, bank_id, state)
  values (c, t, p_bank, jsonb_build_object('teams', teams, 'turn', 0, 'used', '[]'::jsonb, 'open', null, 'ended', false));
  return jsonb_build_object('code', c);
end $$;

-- Save the whole game state. p_ver must match, so two teacher devices can't overwrite each other.
create or replace function jp_set(p_password text, p_code text, p_ver int, p_state jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t int; g jp_games;
begin
  t := jp_teacher(p_password);
  g := jp_owned(t, p_code);
  if g.ver <> p_ver then raise exception 'conflict: the game changed on another screen. Try again.'; end if;
  if jsonb_typeof(p_state) <> 'object' or octet_length(p_state::text) > 20000 then raise exception 'Bad game state.'; end if;
  update jp_games set state = p_state, ver = ver + 1, updated_at = now() where code = g.code;
  return jsonb_build_object('ver', g.ver + 1);
end $$;

-- ---------- PUBLIC (students and the projector) ----------
-- Board, scores, and the open question. The answer is included only after the teacher reveals it.
create or replace function jp_view(p_code text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare g jp_games; b jp_banks; o jsonb; cat jsonb; q jsonb; question jsonb := null;
begin
  select * into g from jp_games where code = upper(trim(coalesce(p_code, '')));
  if not found then raise exception 'No game with that code. Check the code on the board.'; end if;
  select * into b from jp_banks where id = g.bank_id;
  o := g.state->'open';
  if o is not null and jsonb_typeof(o) = 'object' then
    select c, x into cat, q
      from jsonb_array_elements(b.data->'categories') c, jsonb_array_elements(c->'questions') x
     where x->>'id' = o->>'id' limit 1;
    if q is not null then
      question := jsonb_build_object('id', q->>'id', 'pts', q->'pts', 'cat', cat->>'name',
        'stem', cat->>'stem', 'extra', q->>'extra', 'q', q->>'q',
        'a', case when coalesce((o->>'revealed')::boolean, false) then q->'a' else null end);
    end if;
  end if;
  return jsonb_build_object(
    'code', g.code, 'title', b.title, 'ver', g.ver, 'now', now(),
    'board', (select jsonb_agg(jsonb_build_object('name', c->>'name',
                'squares', (select jsonb_agg(jsonb_build_object('id', x->>'id', 'pts', x->'pts')) from jsonb_array_elements(c->'questions') x)))
                from jsonb_array_elements(b.data->'categories') c),
    'state', g.state,
    'question', question);
end $$;

-- ---------- PERMISSIONS ----------
do $$ declare f record; begin
  for f in select p.oid::regprocedure sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname like 'jp\_%' loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
  end loop;
end $$;
grant execute on function jp_view(text) to anon, authenticated;
grant execute on function jp_teacher_home(text) to anon, authenticated;
grant execute on function jp_teacher_bank(text, text) to anon, authenticated;
grant execute on function jp_start(text, text, jsonb) to anon, authenticated;
grant execute on function jp_set(text, text, int, jsonb) to anon, authenticated;

-- Check: should list 15 questions
select jsonb_array_length(c->'questions') as questions, c->>'name' as category
  from jp_banks, jsonb_array_elements(data->'categories') c where id = 'unit2b';
