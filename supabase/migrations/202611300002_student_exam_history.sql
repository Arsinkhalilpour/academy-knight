-- Knight Academy: hide deleted-exam results from history and ensure cascade cleanup.
-- Run once in Supabase SQL Editor. Safe to re-run.

-- Remove any orphaned attempt records and enforce cascading deletion for future exam deletions.
do $$
declare
  fk record;
begin
  for fk in
    select conname
    from pg_constraint
    where conrelid = 'public.ka_exam_attempts'::regclass
      and confrelid = 'public.ka_exams'::regclass
      and contype = 'f'
  loop
    execute format('alter table public.ka_exam_attempts drop constraint %I', fk.conname);
  end loop;

  delete from public.ka_exam_attempts a
  where not exists (
    select 1 from public.ka_exams e where e.id = a.exam_id
  );

  alter table public.ka_exam_attempts
    add constraint ka_exam_attempts_exam_id_fkey
    foreign key (exam_id) references public.ka_exams(id) on delete cascade;
end;
$$;

-- Return only the signed-in student's own results and only while the exam still exists.
-- Expired exams remain in history; deleted exams cannot appear because of the inner join.
create or replace function public.ka_student_exam_history_v1()
returns table (
  id uuid,
  exam_id uuid,
  attempt_no integer,
  status text,
  score numeric,
  max_score numeric,
  evaluation text,
  submitted_at timestamptz,
  exam_title text,
  score_policy text
)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if not exists (
    select 1
    from public.ka_profiles p
    where p.id = auth.uid()
      and p.approved is true
      and p.role::text = 'student'
  ) then
    raise exception 'فقط دانش‌آموز تأییدشده می‌تواند تاریخچهٔ آزمون خود را ببیند.'
      using errcode = '42501';
  end if;

  return query
  select
    a.id,
    a.exam_id,
    a.attempt_no,
    a.status,
    a.score,
    a.max_score,
    a.evaluation,
    a.submitted_at,
    e.title,
    e.score_policy
  from public.ka_exam_attempts a
  join public.ka_exams e on e.id = a.exam_id
  where a.student_id = auth.uid()
  order by a.submitted_at desc;
end;
$$;

revoke all on function public.ka_student_exam_history_v1() from public, anon;
grant execute on function public.ka_student_exam_history_v1() to authenticated;
