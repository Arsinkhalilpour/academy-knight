-- Show published exams to assigned students even before/after their time window.
-- Attempt submission remains restricted by the existing INSERT policy and validation trigger.
-- Safe to re-run.

drop policy if exists "students read assigned published exams" on public.ka_exams;
create policy "students read assigned published exams"
on public.ka_exams
for select to authenticated
using (
  status = 'published'
  and (cardinality(assignment_user_ids)=0 or (select auth.uid()) = any(assignment_user_ids))
  and exists (
    select 1 from public.ka_profiles p
    where p.id=(select auth.uid())
      and p.approved is true
      and p.role::text='student'
  )
);

-- Let assigned students download attachments for published exams in any time state.
-- The exam owner retains access to their own files.
drop policy if exists "exam owners and assigned students read exam files" on storage.objects;
create policy "exam owners and assigned students read exam files"
on storage.objects
for select to authenticated
using (
  bucket_id = 'ka-exam-files'
  and exists (
    select 1
    from public.ka_exams e
    join public.ka_profiles p on p.id = (select auth.uid())
    where e.id::text = (storage.foldername(name))[1]
      and (
        (
          e.created_by = (select auth.uid())
          and p.approved is true
          and p.role::text in ('teacher','admin','creator')
        )
        or
        (
          e.status = 'published'
          and (cardinality(e.assignment_user_ids)=0 or (select auth.uid()) = any(e.assignment_user_ids))
          and p.approved is true
          and p.role::text = 'student'
        )
      )
  )
);
