-- UFE Pathfinder – database schema (run once in Supabase → SQL Editor)

create table if not exists public.quiz_submissions (
  id            uuid primary key,                       -- generated in the browser
  name          text not null check (char_length(name)   between 1 and 120),
  school        text not null check (char_length(school) between 1 and 160),
  phone         text not null check (char_length(phone)  between 8 and 30),
  email         text not null check (char_length(email)  between 5 and 160 and email like '%_@_%._%'),
  area          text not null check (char_length(area)   between 2 and 100),
  language      text not null default 'en' check (language in ('en','ar','fr')),
  answers       jsonb,                                  -- 10 answers (filled at the end)
  top_major     text,                                   -- best-matching major
  results       jsonb,                                  -- top 5 majors with score + percent
  created_at    timestamptz not null default now(),     -- quiz started
  completed_at  timestamptz                             -- quiz finished (null = abandoned)
);

create index if not exists quiz_submissions_created_idx on public.quiz_submissions (created_at desc);
create index if not exists quiz_submissions_major_idx   on public.quiz_submissions (top_major);

-- Lock the table: the public (anon) key may ONLY insert. It can never read, edit or delete.
alter table public.quiz_submissions enable row level security;

drop policy if exists "anon can insert" on public.quiz_submissions;
create policy "anon can insert" on public.quiz_submissions
  for insert to anon
  with check (completed_at is null and answers is null and results is null and top_major is null);

revoke all on public.quiz_submissions from anon, authenticated;
grant insert (id, name, school, phone, email, area, language) on public.quiz_submissions to anon;

-- Finishing the quiz: updates ONLY that row, ONLY once, ONLY the result columns.
create or replace function public.complete_submission(
  p_id uuid, p_answers jsonb, p_results jsonb, p_top_major text
) returns void
language sql security definer set search_path = public as $$
  update public.quiz_submissions
     set answers = p_answers,
         results = p_results,
         top_major = left(p_top_major, 20),
         completed_at = now()
   where id = p_id and completed_at is null
     and jsonb_typeof(p_answers) = 'array' and jsonb_array_length(p_answers) <= 20
     and jsonb_typeof(p_results) = 'array' and jsonb_array_length(p_results) <= 11;
$$;
revoke all on function public.complete_submission(uuid, jsonb, jsonb, text) from public;
grant execute on function public.complete_submission(uuid, jsonb, jsonb, text) to anon;

-- Handy view for the dashboard (Table Editor → quiz_overview)
create or replace view public.quiz_overview as
  select created_at, completed_at is not null as finished, name, school, phone, email, area,
         language, top_major, results
    from public.quiz_submissions order by created_at desc;
