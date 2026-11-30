-- Knight Academy: secure teacher grading RPC for exam attempts.
-- Run once in Supabase SQL Editor. Safe to re-run.

create or replace function public.ka_exam_grade_attempt_v1(
  target_attempt uuid,
  target_score numeric,
  target_evaluation text default null,
  target_feedback text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  attempt_row public.ka_exam_attempts%rowtype;
  actor_role text;
begin
  select p.role::text into actor_role
  from public.ka_profiles p
  where p.id = auth.uid()
    and p.approved is true
    and p.role::text in ('teacher', 'admin', 'creator');

  if actor_role is null then
    raise exception 'فقط معلم یا مدیر تأییدشده می‌تواند پاسخ‌ها را تصحیح کند.'
      using errcode = '42501';
  end if;

  select a.* into attempt_row
  from public.ka_exam_attempts a
  join public.ka_exams e on e.id = a.exam_id
  where a.id = target_attempt
    and e.created_by = auth.uid()
  for update of a;

  if not found then
    raise exception 'پاسخ آزمون پیدا نشد یا متعلق به آزمون شما نیست.';
  end if;

  if target_score is null or target_score < 0
     or target_score > coalesce(attempt_row.max_score, 0) then
    raise exception 'نمره باید بین صفر و حداکثر بارم آزمون باشد.';
  end if;

  if target_evaluation is not null
     and target_evaluation not in ('خیلی خوب','خوب','قابل قبول','نیاز به تلاش بیشتر') then
    raise exception 'مقدار ارزیابی معتبر نیست.';
  end if;

  update public.ka_exam_attempts
  set score = target_score,
      status = 'graded',
      evaluation = target_evaluation,
      feedback = left(coalesce(target_feedback, ''), 3000),
      graded_at = now()
  where id = target_attempt;

  return jsonb_build_object(
    'graded', true,
    'score', target_score,
    'max_score', attempt_row.max_score,
    'status', 'graded'
  );
end;
$$;

revoke all on function public.ka_exam_grade_attempt_v1(uuid, numeric, text, text) from public, anon;
grant execute on function public.ka_exam_grade_attempt_v1(uuid, numeric, text, text) to authenticated;
