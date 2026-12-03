-- Student activity history for Knight Academy.
-- Run once in Supabase SQL Editor. No IP addresses or message contents are collected.

create table if not exists public.ka_student_activity (
  id bigint generated always as identity primary key,
  student_id uuid not null references auth.users(id) on delete cascade,
  page_path text not null check (char_length(page_path) between 1 and 120),
  page_title text not null check (char_length(page_title) between 1 and 160),
  section_title text not null default '' check (char_length(section_title) <= 160),
  visited_at timestamptz not null default now()
);

create index if not exists ka_student_activity_student_time_idx
  on public.ka_student_activity(student_id, visited_at desc);
create index if not exists ka_student_activity_time_idx
  on public.ka_student_activity(visited_at desc);

alter table public.ka_student_activity enable row level security;
revoke all on public.ka_student_activity from anon, authenticated;

create or replace function public.ka_log_student_activity(
  p_page_path text,
  p_page_title text,
  p_section_title text default ''
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid()
      and p.role::text = 'student'
      and p.approved is true
  ) then
    raise exception 'فقط دانش‌آموز تأییدشده می‌تواند گزارش بازدید ثبت کند.'
      using errcode = '42501';
  end if;

  insert into public.ka_student_activity
    (student_id, page_path, page_title, section_title)
  values (
    auth.uid(),
    left(coalesce(nullif(trim(p_page_path), ''), 'unknown'), 120),
    left(coalesce(nullif(trim(p_page_title), ''), 'صفحه آکادمی'), 160),
    left(coalesce(trim(p_section_title), ''), 160)
  );
end;
$$;

create or replace function public.ka_creator_student_activity_v1(
  p_from timestamptz,
  p_to timestamptz,
  p_student_id uuid default null
)
returns table(
  activity_id bigint,
  student_id uuid,
  student_name text,
  page_path text,
  page_title text,
  section_title text,
  visited_at timestamptz
)
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid()
      and p.role::text = 'creator'
      and p.approved is true
  ) then
    raise exception 'فقط Creator تأییدشده اجازه مشاهده گزارش فعالیت را دارد.'
      using errcode = '42501';
  end if;

  if p_from is null or p_to is null or p_to <= p_from then
    raise exception 'بازه زمانی گزارش معتبر نیست.';
  end if;

  return query
    select a.id,
      a.student_id,
      coalesce(nullif(cp.display_name, ''), nullif(u.raw_user_meta_data->>'full_name', ''), 'دانش‌آموز'),
      a.page_path,
      a.page_title,
      a.section_title,
      a.visited_at
    from public.ka_student_activity a
    join public.ka_profiles p on p.id = a.student_id
    join auth.users u on u.id = a.student_id
    left join public.ka_chat_profiles cp on cp.user_id = a.student_id
    where p.role::text = 'student'
      and p.approved is true
      and a.visited_at >= p_from
      and a.visited_at < p_to
      and (p_student_id is null or a.student_id = p_student_id)
    order by a.visited_at desc;
end;
$$;

revoke all on function public.ka_log_student_activity(text, text, text) from public, anon;
revoke all on function public.ka_creator_student_activity_v1(timestamptz, timestamptz, uuid) from public, anon;
grant execute on function public.ka_log_student_activity(text, text, text) to authenticated;
grant execute on function public.ka_creator_student_activity_v1(timestamptz, timestamptz, uuid) to authenticated;
