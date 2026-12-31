-- Keep the guest status capability endpoint but harden its execution context.
-- The only caller-controlled input is an unguessable UUID generated with crypto.randomUUID().
-- The function returns only the matching request status, never the row or guest data.

CREATE OR REPLACE FUNCTION public.ka_guest_request_status(p_token uuid)
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT status
  FROM public.ka_guest_requests
  WHERE guest_token = p_token
  LIMIT 1;
$function$;

COMMENT ON FUNCTION public.ka_guest_request_status(uuid) IS
  'Intentional public capability endpoint: requires the unguessable guest_token and returns only the matching request status. SECURITY DEFINER is retained to allow anonymous token polling while request rows remain protected by RLS.';
