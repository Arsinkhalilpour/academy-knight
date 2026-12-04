-- Tighten messaging access: every read/write requires the current account to remain approved.
-- Safe to re-run. Run this file in Supabase SQL Editor after deploying it from GitHub.

create or replace function public.ka_chat_is_member(gid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.ka_chat_is_approved_user((select auth.uid()))
     and exists (
       select 1
       from public.ka_chat_group_members m
       where m.group_id = gid
         and m.user_id = (select auth.uid())
     );
$$;

create or replace function public.ka_chat_is_owner(gid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.ka_chat_is_approved_user((select auth.uid()))
     and exists (
       select 1
       from public.ka_chat_groups g
       where g.id = gid
         and g.created_by = (select auth.uid())
     );
$$;

revoke all on function public.ka_chat_is_member(uuid) from public, anon;
revoke all on function public.ka_chat_is_owner(uuid) from public, anon;
grant execute on function public.ka_chat_is_member(uuid) to authenticated;
grant execute on function public.ka_chat_is_owner(uuid) to authenticated;

-- Direct messages: both participants must still be approved; the caller must be one of them.
drop policy if exists "participants read direct messages" on public.ka_chat_messages;
create policy "participants read direct messages"
on public.ka_chat_messages
for select to authenticated
using (
  public.ka_chat_is_approved_user((select auth.uid()))
  and (
    (sender_id = (select auth.uid()) and public.ka_chat_is_approved_user(recipient_id))
    or
    (recipient_id = (select auth.uid()) and public.ka_chat_is_approved_user(sender_id))
  )
);

drop policy if exists "send direct messages as self" on public.ka_chat_messages;
create policy "send direct messages as self"
on public.ka_chat_messages
for insert to authenticated
with check (
  sender_id = (select auth.uid())
  and public.ka_chat_is_approved_user((select auth.uid()))
  and public.ka_chat_is_approved_user(recipient_id)
);

drop policy if exists "senders delete own direct messages" on public.ka_chat_messages;
create policy "senders delete own direct messages"
on public.ka_chat_messages
for delete to authenticated
using (
  sender_id = (select auth.uid())
  and public.ka_chat_is_approved_user((select auth.uid()))
);

-- Groups and memberships: membership checks now also require an approved current account.
drop policy if exists "members view groups" on public.ka_chat_groups;
create policy "members view groups"
on public.ka_chat_groups
for select to authenticated
using (public.ka_chat_is_member(id));

drop policy if exists "approved users create groups" on public.ka_chat_groups;
create policy "approved users create groups"
on public.ka_chat_groups
for insert to authenticated
with check (
  created_by = (select auth.uid())
  and public.ka_chat_is_approved_user((select auth.uid()))
);

drop policy if exists "owner updates group" on public.ka_chat_groups;
create policy "owner updates group"
on public.ka_chat_groups
for update to authenticated
using (public.ka_chat_is_owner(id))
with check (
  created_by = (select auth.uid())
  and public.ka_chat_is_approved_user((select auth.uid()))
);

drop policy if exists "owners delete own groups" on public.ka_chat_groups;
create policy "owners delete own groups"
on public.ka_chat_groups
for delete to authenticated
using (public.ka_chat_is_owner(id));

drop policy if exists "members see group membership" on public.ka_chat_group_members;
create policy "members see group membership"
on public.ka_chat_group_members
for select to authenticated
using (public.ka_chat_is_member(group_id));

drop policy if exists "group owner adds members" on public.ka_chat_group_members;
create policy "group owner adds members"
on public.ka_chat_group_members
for insert to authenticated
with check (
  public.ka_chat_is_owner(group_id)
  and public.ka_chat_is_approved_user(user_id)
);

drop policy if exists "group owner removes members" on public.ka_chat_group_members;
create policy "group owner removes members"
on public.ka_chat_group_members
for delete to authenticated
using (
  public.ka_chat_is_owner(group_id)
  or (
    user_id = (select auth.uid())
    and public.ka_chat_is_approved_user((select auth.uid()))
  )
);

drop policy if exists "members read group messages" on public.ka_chat_group_messages;
create policy "members read group messages"
on public.ka_chat_group_messages
for select to authenticated
using (public.ka_chat_is_member(group_id));

drop policy if exists "members send group messages" on public.ka_chat_group_messages;
create policy "members send group messages"
on public.ka_chat_group_messages
for insert to authenticated
with check (
  sender_id = (select auth.uid())
  and public.ka_chat_is_member(group_id)
);

drop policy if exists "senders delete own group messages" on public.ka_chat_group_messages;
create policy "senders delete own group messages"
on public.ka_chat_group_messages
for delete to authenticated
using (
  sender_id = (select auth.uid())
  and public.ka_chat_is_member(group_id)
);

-- Teacher inbox is retained for compatibility, but only approved students/teachers can use it.
drop policy if exists "students and teachers read teacher messages" on public.ka_teacher_messages;
create policy "students and teachers read teacher messages"
on public.ka_teacher_messages
for select to authenticated
using (
  (
    student_id = (select auth.uid())
    and public.ka_chat_user_has_role((select auth.uid()), 'student')
  )
  or public.ka_chat_user_has_role((select auth.uid()), 'teacher')
);

drop policy if exists "students and teachers send teacher messages" on public.ka_teacher_messages;
create policy "students and teachers send teacher messages"
on public.ka_teacher_messages
for insert to authenticated
with check (
  sender_id = (select auth.uid())
  and (
    (
      sender_role = 'student'
      and student_id = (select auth.uid())
      and public.ka_chat_user_has_role((select auth.uid()), 'student')
    )
    or
    (
      sender_role = 'teacher'
      and public.ka_chat_user_has_role((select auth.uid()), 'teacher')
      and public.ka_chat_user_has_role(student_id, 'student')
    )
  )
);
