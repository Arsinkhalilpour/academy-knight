-- Align exam attachment visibility with the published-exam list.
-- Published assigned students may read attachments before/after the attempt window;
-- the exam start/deadline remains enforced by the exam start/submit RPC and INSERT policy.
-- Owners retain access only while approved and in an authorized staff role.

DROP POLICY IF EXISTS "exam owners and assigned students read exam files" ON storage.objects;

CREATE POLICY "exam owners and assigned students read exam files"
ON storage.objects
AS PERMISSIVE
FOR SELECT TO authenticated
USING (
  bucket_id = 'ka-exam-files'
  AND EXISTS (
    SELECT 1
    FROM public.ka_exams e
    JOIN public.ka_profiles p ON p.id = (SELECT auth.uid())
    WHERE e.id::text = (storage.foldername(name))[1]
      AND (
        (
          e.created_by = (SELECT auth.uid())
          AND p.approved IS TRUE
          AND p.role IN ('teacher','admin','creator')
        )
        OR
        (
          e.status = 'published'
          AND (
            cardinality(e.assignment_user_ids) = 0
            OR (SELECT auth.uid()) = ANY(e.assignment_user_ids)
          )
          AND p.approved IS TRUE
          AND p.role = 'student'
        )
      )
  )
);
