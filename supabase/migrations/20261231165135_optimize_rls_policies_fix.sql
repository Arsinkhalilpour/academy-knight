-- Optimize RLS evaluation and remove redundant permissive policy overlap.
-- This migration changes policy expressions only; it does not alter or delete user data.
-- All role checks, ownership checks, approval checks, and staff boundaries are preserved.

-- 1) Evaluate auth.uid() once per statement rather than once per row.
DO $$
DECLARE
  p record;
  new_using text;
  new_check text;
  stmt text;
BEGIN
  FOR p IN
    SELECT *
    FROM pg_policies
    WHERE schemaname = 'public'
      AND (
        regexp_replace(
          coalesce(qual, ''),
          '\(\s*SELECT\s+auth[.]uid[(][)]\s+AS\s+uid\s*\)',
          '',
          'gi'
        ) ~* 'auth[.]uid[(][)]'
        OR
        regexp_replace(
          coalesce(with_check, ''),
          '\(\s*SELECT\s+auth[.]uid[(][)]\s+AS\s+uid\s*\)',
          '',
          'gi'
        ) ~* 'auth[.]uid[(][)]'
      )
  LOOP
    new_using := CASE
      WHEN p.qual IS NULL THEN NULL
      ELSE replace(p.qual, 'auth.uid()', '(select auth.uid())')
    END;
    new_check := CASE
      WHEN p.with_check IS NULL THEN NULL
      ELSE replace(p.with_check, 'auth.uid()', '(select auth.uid())')
    END;

    stmt := format('ALTER POLICY %I ON %I.%I', p.policyname, p.schemaname, p.tablename);
    IF new_using IS NOT NULL THEN
      stmt := stmt || format(' USING (%s)', new_using);
    END IF;
    IF new_check IS NOT NULL THEN
      stmt := stmt || format(' WITH CHECK (%s)', new_check);
    END IF;
    EXECUTE stmt;
  END LOOP;
END;
$$;

-- 2) Several staff ALL policies only repeated access already granted by broader
-- approved-user SELECT policies. Split their write permissions into INSERT,
-- UPDATE and DELETE policies so SELECT is handled by one read policy.
DO $$
DECLARE
  spec record;
  old_policy record;
  prefix_name text;
BEGIN
  FOR spec IN
    SELECT *
    FROM (VALUES
      ('ka_chat_profiles', 'users manage own chat profile', 'chat_profile_own'),
      ('ka_class_agenda', 'staff manage agenda', 'class_agenda_staff'),
      ('ka_class_breakout_members', 'staff manage breakout members', 'breakout_members_staff'),
      ('ka_class_breakout_rooms', 'staff manage breakout rooms', 'breakout_rooms_staff'),
      ('ka_class_quizzes', 'staff manage class quizzes', 'class_quizzes_staff'),
      ('ka_class_schedules', 'staff manage schedules', 'class_schedules_staff'),
      ('ka_class_sessions', 'staff manage class sessions', 'class_sessions_staff'),
      ('ka_class_tasks', 'staff manage class tasks', 'class_tasks_staff'),
      ('ka_subjects', 'ka_subjects_admin_manage', 'subjects_admin')
    ) AS v(tablename, policyname, prefix_name)
  LOOP
    SELECT *
    INTO old_policy
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = spec.tablename
      AND policyname = spec.policyname
      AND cmd = 'ALL';

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Expected policy %.% was not found', spec.tablename, spec.policyname;
    END IF;

    EXECUTE format('DROP POLICY %I ON public.%I', old_policy.policyname, old_policy.tablename);

    IF old_policy.with_check IS NOT NULL THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I AS %s FOR INSERT TO authenticated WITH CHECK (%s)',
        spec.prefix_name || '_ins',
        spec.tablename,
        lower(old_policy.permissive),
        old_policy.with_check
      );
    END IF;

    IF old_policy.qual IS NOT NULL AND old_policy.with_check IS NOT NULL THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I AS %s FOR UPDATE TO authenticated USING (%s) WITH CHECK (%s)',
        spec.prefix_name || '_upd',
        spec.tablename,
        lower(old_policy.permissive),
        old_policy.qual,
        old_policy.with_check
      );
    END IF;

    IF old_policy.qual IS NOT NULL THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I AS %s FOR DELETE TO authenticated USING (%s)',
        spec.prefix_name || '_del',
        spec.tablename,
        lower(old_policy.permissive),
        old_policy.qual
      );
    END IF;
  END LOOP;
END;
$$;

-- 3) Consolidate the two independent SELECT rules for classroom mic grants.
DROP POLICY IF EXISTS "students read own class mic permission" ON public.ka_class_mic_permissions;
DROP POLICY IF EXISTS "teachers read class mic permissions" ON public.ka_class_mic_permissions;
CREATE POLICY "class mic permission read own or teacher"
ON public.ka_class_mic_permissions
AS PERMISSIVE
FOR SELECT TO authenticated
USING (
  user_id = (select auth.uid())
  OR EXISTS (
    SELECT 1
    FROM public.ka_profiles p
    WHERE p.id = (select auth.uid())
      AND p.role = 'teacher'
      AND p.approved IS TRUE
  )
);

-- 4) This SELECT policy was identical to the SELECT access already included in
-- the staff ALL policy, so it is redundant.
DROP POLICY IF EXISTS "staff read quiz keys" ON public.ka_class_quiz_keys;

-- 5) Combine student-own and exam-owner staff access into one attempt read rule.
DROP POLICY IF EXISTS "students read own attempts" ON public.ka_exam_attempts;
DROP POLICY IF EXISTS "teachers read own exam attempts" ON public.ka_exam_attempts;
CREATE POLICY "exam attempts read own or authorized staff"
ON public.ka_exam_attempts
AS PERMISSIVE
FOR SELECT TO authenticated
USING (
  student_id = (select auth.uid())
  OR EXISTS (
    SELECT 1
    FROM public.ka_exams e
    JOIN public.ka_profiles p ON p.id = (select auth.uid())
    WHERE e.id = ka_exam_attempts.exam_id
      AND e.created_by = (select auth.uid())
      AND p.approved IS TRUE
      AND p.role IN ('teacher', 'admin', 'creator')
  )
);

-- 6) De-duplicate exam INSERT access and merge the owner/student SELECT paths.
-- Write access keeps the original owner + approved staff restrictions.
DROP POLICY IF EXISTS "approved teachers create exams" ON public.ka_exams;
DROP POLICY IF EXISTS "owners manage exams" ON public.ka_exams;
DROP POLICY IF EXISTS "students read published exams including scheduled" ON public.ka_exams;

CREATE POLICY "exams read own or published assigned"
ON public.ka_exams
AS PERMISSIVE
FOR SELECT TO authenticated
USING (
  (
    created_by = (select auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.ka_profiles p
      WHERE p.id = (select auth.uid())
        AND p.approved IS TRUE
        AND p.role IN ('teacher', 'admin', 'creator')
    )
  )
  OR
  (
    status = 'published'
    AND (
      cardinality(assignment_user_ids) = 0
      OR (select auth.uid()) = ANY (assignment_user_ids)
    )
    AND EXISTS (
      SELECT 1
      FROM public.ka_profiles p
      WHERE p.id = (select auth.uid())
        AND p.approved IS TRUE
        AND p.role = 'student'
    )
  )
);

CREATE POLICY "exams owner insert"
ON public.ka_exams
AS PERMISSIVE
FOR INSERT TO authenticated
WITH CHECK (
  created_by = (select auth.uid())
  AND EXISTS (
    SELECT 1
    FROM public.ka_profiles p
    WHERE p.id = (select auth.uid())
      AND p.approved IS TRUE
      AND p.role IN ('teacher', 'admin', 'creator')
  )
);

CREATE POLICY "exams owner update"
ON public.ka_exams
AS PERMISSIVE
FOR UPDATE TO authenticated
USING (
  created_by = (select auth.uid())
  AND EXISTS (
    SELECT 1
    FROM public.ka_profiles p
    WHERE p.id = (select auth.uid())
      AND p.approved IS TRUE
      AND p.role IN ('teacher', 'admin', 'creator')
  )
)
WITH CHECK (
  created_by = (select auth.uid())
  AND EXISTS (
    SELECT 1
    FROM public.ka_profiles p
    WHERE p.id = (select auth.uid())
      AND p.approved IS TRUE
      AND p.role IN ('teacher', 'admin', 'creator')
  )
);

CREATE POLICY "exams owner delete"
ON public.ka_exams
AS PERMISSIVE
FOR DELETE TO authenticated
USING (
  created_by = (select auth.uid())
  AND EXISTS (
    SELECT 1
    FROM public.ka_profiles p
    WHERE p.id = (select auth.uid())
      AND p.approved IS TRUE
      AND p.role IN ('teacher', 'admin', 'creator')
  )
);

-- 7) ka_profiles_read already contains the own-profile and staff/student cases
-- granted by the two narrower SELECT policies below.
DROP POLICY IF EXISTS "Users can read own profile" ON public.ka_profiles;
DROP POLICY IF EXISTS "ka_profiles_select_own_or_staff_students" ON public.ka_profiles;

-- 8) This public health endpoint returns only a constant status payload and
-- a timestamp; it does not read protected data, so SECURITY INVOKER is enough.
ALTER FUNCTION public.ka_public_health_check() SECURITY INVOKER;

-- The anonymous guest status endpoint intentionally remains SECURITY DEFINER:
-- the random guest_token is the capability required to poll a guest request,
-- and its response contains only that request's status.
COMMENT ON FUNCTION public.ka_guest_request_status(uuid) IS
  'Intentional public capability endpoint: requires the unguessable guest_token and returns only the matching request status.';
