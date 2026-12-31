-- Prevent pending/unapproved signed-in accounts from using chat helper RPCs
-- to enumerate another user's approval status or role.
-- Approved users retain the helper behavior required by chat RLS policies.

CREATE OR REPLACE FUNCTION public.ka_chat_is_approved_user(uid uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    EXISTS (
      SELECT 1
      FROM public.ka_profiles target
      WHERE target.id = uid
        AND target.approved IS TRUE
    )
    AND EXISTS (
      SELECT 1
      FROM public.ka_profiles viewer
      WHERE viewer.id = (SELECT auth.uid())
        AND viewer.approved IS TRUE
    );
$function$;

CREATE OR REPLACE FUNCTION public.ka_chat_user_has_role(uid uuid, expected_role text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    public.ka_chat_is_approved_user((SELECT auth.uid()))
    AND EXISTS (
      SELECT 1
      FROM public.ka_profiles target
      WHERE target.id = uid
        AND target.approved IS TRUE
        AND target.role::text = expected_role
    );
$function$;

-- Keep the intended authenticated-only API surface.
REVOKE ALL ON FUNCTION public.ka_chat_is_approved_user(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.ka_chat_user_has_role(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.ka_chat_is_approved_user(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.ka_chat_user_has_role(uuid, text) TO authenticated;
