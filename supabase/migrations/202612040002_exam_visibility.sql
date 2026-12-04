-- Show all published exams (including scheduled and expired) to their assigned approved students.
-- The exam UI disables attempts outside the time window; INSERT RLS and the validation trigger
-- continue to enforce the actual start/end times.
drop policy if exists "students read assigned published exams" on public.ka_exams;
create policy "students read assigned published exams" on public.ka_exams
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

-- Let assigned approved students see attached materials alongside scheduled/past exams too.
drop policy if exists "exam owners and assigned students read exam files" on storage.objects;
create policy "exam owners and assigned students read exam files"
on storage.objects for select to authenticated
using (
  bucket_id = 'ka-exam-files'
  and exists (
    select 1
    from public.ka_exams e
    join public.ka_profiles p on p.id = (select auth.uid())
    where e.id::text = (storage.foldername(name))[1]
      and (
        (e.created_by = (select auth.uid())
         and p.approved is true
         and p.role::text in ('teacher','admin','creator'))
        or
        (e.status = 'published'
         and (cardinality(e.assignment_user_ids)=0 or (select auth.uid()) = any(e.assignment_user_ids))
         and p.approved is true
         and p.role::text = 'student')
      )
  )
);
