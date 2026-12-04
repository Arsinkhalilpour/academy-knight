-- Fix Creator effort overview names using the same fallback as the members directory.
-- Read-only report; this function does not grant or revoke effort cards.

create or replace function public.ka_creator_effort_overview_v1()
returns table (
  student_id uuid,
  student_name text,
  teacher_cards bigint,
  admin_cards bigint,
  certificate_count bigint,
  latest_award_at timestamptz
)
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
begin
  if not exists (
    select 1 from public.ka_profiles viewer
    where viewer.id = auth.uid()
      and viewer.approved is true
      and viewer.role::text = 'creator'
  ) then
    raise exception 'فقط Creator تأییدشده به گزارش پاداش دسترسی دارد.'
      using errcode = '42501';
  end if;

  return query
  select
    p.id,
    coalesce(
      nullif(trim(cp.display_name), ''),
      nullif(trim(u.raw_user_meta_data->>'full_name'), ''),
      nullif(trim(u.raw_user_meta_data->>'name'), ''),
      'دانش‌آموز بدون نام'
    )::text,
    count(a.id) filter (where a.awarder_role = 'teacher'),
    count(a.id) filter (where a.awarder_role = 'admin'),
    (select count(*) from public.ka_effort_certificates c where c.student_id = p.id),
    max(a.created_at)
  from public.ka_profiles p
  join auth.users u on u.id = p.id
  left join public.ka_chat_profiles cp on cp.user_id = p.id
  left join public.ka_effort_awards a on a.student_id = p.id
  where p.role::text = 'student'
    and p.approved is true
  group by p.id, cp.display_name, u.raw_user_meta_data
  order by coalesce(
    nullif(trim(cp.display_name), ''),
    nullif(trim(u.raw_user_meta_data->>'full_name'), ''),
    nullif(trim(u.raw_user_meta_data->>'name'), ''),
    'دانش‌آموز بدون نام'
  );
end;
$$;

revoke all on function public.ka_creator_effort_overview_v1() from public, anon;
grant execute on function public.ka_creator_effort_overview_v1() to authenticated;
