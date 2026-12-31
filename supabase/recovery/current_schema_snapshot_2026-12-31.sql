-- KNIGHT ACADEMY DATABASE SCHEMA SNAPSHOT
-- Captured from Supabase project rdsermutogewhcdsyoon on 2026-12-31 (post-hardening).
-- STRUCTURE ONLY: no Auth users, table rows, uploaded objects, secrets, API keys, or private data.
-- Recovery reference, not a live migration. Review platform/version prerequisites before restoring.
-- Managed schemas auth/storage/realtime, Supabase roles, and platform triggers are assumed to exist.
-- SET check_function_bodies is disabled only while creating the captured function set so
-- functions can be created before their dependencies; restore it immediately afterwards.

-- 1. Public tables, constraints, and indexes
CREATE TABLE IF NOT EXISTS public.ka_academy_files (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  lesson_id uuid NOT NULL,
  file_name text NOT NULL,
  file_path text NOT NULL,
  uploaded_by uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_certificates (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  card_milestone integer NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_chat_group_members (
  group_id uuid NOT NULL,
  user_id uuid NOT NULL,
  member_role text DEFAULT 'member'::text NOT NULL,
  joined_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_chat_group_messages (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  group_id uuid NOT NULL,
  sender_id uuid NOT NULL,
  body text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_chat_groups (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  name text NOT NULL,
  created_by uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_chat_messages (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  sender_id uuid NOT NULL,
  recipient_id uuid NOT NULL,
  body text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_chat_profiles (
  user_id uuid NOT NULL,
  display_name text NOT NULL,
  username text NOT NULL,
  bio text DEFAULT ''::text NOT NULL,
  avatar_url text,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_agenda (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  title text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL,
  completed boolean DEFAULT false NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_attendance (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  user_id uuid NOT NULL,
  display_name text NOT NULL,
  joined_at timestamp with time zone DEFAULT now() NOT NULL,
  left_at timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.ka_class_breakout_members (
  room_id uuid NOT NULL,
  user_id uuid NOT NULL,
  assigned_by uuid,
  assigned_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_breakout_rooms (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  room_name text NOT NULL,
  title text NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_feedback (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  user_id uuid NOT NULL,
  rating smallint NOT NULL,
  comment text DEFAULT ''::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_mic_permissions (
  user_id uuid NOT NULL,
  room_code text DEFAULT 'KNIGHT-CLASS'::text NOT NULL,
  allowed boolean DEFAULT false NOT NULL,
  updated_by uuid NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_questions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  user_id uuid NOT NULL,
  display_name text NOT NULL,
  question text NOT NULL,
  answer text,
  answered_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_quiz_keys (
  quiz_id uuid NOT NULL,
  correct_index integer NOT NULL,
  created_by uuid
);

CREATE TABLE IF NOT EXISTS public.ka_class_quiz_responses (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  quiz_id uuid NOT NULL,
  user_id uuid NOT NULL,
  choice integer NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_quizzes (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  question text NOT NULL,
  options jsonb NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_schedules (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  title text NOT NULL,
  description text DEFAULT ''::text NOT NULL,
  scheduled_at timestamp with time zone NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_sessions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  room_code text NOT NULL,
  title text DEFAULT 'کلاس آنلاین آکادمی نایت'::text NOT NULL,
  status text DEFAULT 'scheduled'::text NOT NULL,
  scheduled_at timestamp with time zone,
  started_at timestamp with time zone,
  ended_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_signals (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  room_code text NOT NULL,
  sender_id uuid NOT NULL,
  target_id uuid,
  signal_type text NOT NULL,
  payload jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_class_tasks (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  session_id uuid NOT NULL,
  title text NOT NULL,
  assigned_to uuid,
  due_at timestamp with time zone,
  completed boolean DEFAULT false NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_announcements (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_by uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_audit_logs (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  actor_id uuid,
  action text NOT NULL,
  target_type text NOT NULL,
  target_id text,
  details jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_emergency_history (
  id bigint GENERATED BY DEFAULT AS IDENTITY NOT NULL,
  emergency_mode boolean NOT NULL,
  emergency_message text,
  actor_id uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_feature_flags (
  feature_key text NOT NULL,
  enabled boolean DEFAULT true NOT NULL,
  updated_by uuid,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_manager_permissions (
  user_id uuid NOT NULL,
  can_accounts boolean DEFAULT false NOT NULL,
  can_groups boolean DEFAULT false NOT NULL,
  can_exams boolean DEFAULT false NOT NULL,
  can_announcements boolean DEFAULT false NOT NULL,
  can_features boolean DEFAULT false NOT NULL,
  can_audit boolean DEFAULT false NOT NULL,
  can_backup boolean DEFAULT false NOT NULL,
  updated_by uuid,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  can_dashboard boolean DEFAULT false NOT NULL,
  can_content boolean DEFAULT false NOT NULL,
  can_staff_management boolean DEFAULT false NOT NULL,
  can_rewards boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_creator_presence (
  user_id uuid NOT NULL,
  last_seen timestamp with time zone DEFAULT now() NOT NULL,
  current_page text
);

CREATE TABLE IF NOT EXISTS public.ka_creator_system_settings (
  id boolean DEFAULT true NOT NULL,
  emergency_mode boolean DEFAULT false NOT NULL,
  emergency_message text DEFAULT 'آکادمی موقتاً در حالت اضطراری است. لطفاً بعداً دوباره مراجعه کنید.'::text NOT NULL,
  updated_by uuid,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  announcements_global_visible boolean DEFAULT false NOT NULL,
  announcements_show_admin boolean DEFAULT true NOT NULL,
  announcements_show_teacher boolean DEFAULT true NOT NULL,
  announcements_show_student boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_effort_awards (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  awarded_by uuid NOT NULL,
  awarder_role text NOT NULL,
  note text DEFAULT ''::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_effort_cards (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  teacher_id uuid NOT NULL,
  note text DEFAULT ''::text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_effort_certificates (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  source_role text NOT NULL,
  milestone_number integer NOT NULL,
  issued_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_exam_answer_keys (
  exam_id uuid NOT NULL,
  answer_key jsonb DEFAULT '{}'::jsonb NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_exam_attempts (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  exam_id uuid NOT NULL,
  student_id uuid NOT NULL,
  answers jsonb DEFAULT '{}'::jsonb NOT NULL,
  score numeric(7,2),
  max_score numeric(7,2),
  feedback text DEFAULT ''::text NOT NULL,
  evaluation text,
  status text DEFAULT 'submitted'::text NOT NULL,
  submitted_at timestamp with time zone DEFAULT now() NOT NULL,
  graded_at timestamp with time zone,
  attempt_no integer DEFAULT 1 NOT NULL,
  started_at timestamp with time zone,
  expires_at timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.ka_exams (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  created_by uuid NOT NULL,
  title text NOT NULL,
  subject text DEFAULT ''::text NOT NULL,
  description text DEFAULT ''::text NOT NULL,
  questions jsonb DEFAULT '[]'::jsonb NOT NULL,
  status text DEFAULT 'draft'::text NOT NULL,
  grading_mode text DEFAULT 'teacher'::text NOT NULL,
  starts_at timestamp with time zone,
  ends_at timestamp with time zone,
  duration_minutes integer DEFAULT 30 NOT NULL,
  max_attempts integer DEFAULT 1 NOT NULL,
  score_policy text DEFAULT 'highest'::text NOT NULL,
  assignment_user_ids uuid[] DEFAULT '{}'::uuid[] NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  attachments jsonb DEFAULT '[]'::jsonb NOT NULL,
  camera_required boolean DEFAULT false NOT NULL,
  microphone_required boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_guest_requests (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  guest_token uuid NOT NULL,
  display_name text NOT NULL,
  room_code text DEFAULT 'KNIGHT-CLASS'::text NOT NULL,
  status text DEFAULT 'pending'::text NOT NULL,
  requested_at timestamp with time zone DEFAULT now() NOT NULL,
  reviewed_by uuid,
  reviewed_at timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.ka_help_tickets (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  subject text NOT NULL,
  message text NOT NULL,
  category text DEFAULT 'general'::text NOT NULL,
  status text DEFAULT 'open'::text NOT NULL,
  staff_reply text,
  handled_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_leaderboard_optins (
  user_id uuid NOT NULL,
  display_alias text NOT NULL,
  enabled boolean DEFAULT false NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_lessons (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  title text NOT NULL,
  description text DEFAULT ''::text,
  subject_id bigint,
  created_by uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  published boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_notifications (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  recipient_id uuid NOT NULL,
  sender_id uuid,
  sender_role text NOT NULL,
  category text DEFAULT 'general'::text NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  link_url text,
  read_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_profiles (
  id uuid NOT NULL,
  full_name text DEFAULT ''::text NOT NULL,
  email text DEFAULT ''::text NOT NULL,
  role text DEFAULT 'student'::text NOT NULL,
  approved boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  rejected boolean DEFAULT false NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_student_activity (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  student_id uuid NOT NULL,
  page_path text NOT NULL,
  page_title text NOT NULL,
  section_title text DEFAULT ''::text NOT NULL,
  visited_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_subjects (
  id bigint GENERATED BY DEFAULT AS IDENTITY NOT NULL,
  name text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_support_sessions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  creator_id uuid NOT NULL,
  target_user_id uuid NOT NULL,
  creator_name text DEFAULT 'سازنده آکادمی'::text NOT NULL,
  status text DEFAULT 'active'::text NOT NULL,
  started_at timestamp with time zone DEFAULT now() NOT NULL,
  ended_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_teacher_messages (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  sender_id uuid NOT NULL,
  sender_role text NOT NULL,
  message text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_tutor_history (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  question text NOT NULL,
  answer text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  conversation_id uuid DEFAULT gen_random_uuid() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_tutor_memory (
  user_id uuid NOT NULL,
  memory_text text DEFAULT ''::text NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ka_tutor_rate_limits (
  user_id uuid NOT NULL,
  window_started_at timestamp with time zone DEFAULT now() NOT NULL,
  request_count integer DEFAULT 0 NOT NULL
);

ALTER TABLE public.ka_academy_files ADD CONSTRAINT ka_academy_files_lesson_id_fkey FOREIGN KEY (lesson_id) REFERENCES ka_lessons(id) ON DELETE CASCADE;
ALTER TABLE public.ka_academy_files ADD CONSTRAINT ka_academy_files_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_academy_files ADD CONSTRAINT ka_academy_files_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES ka_profiles(id);
ALTER TABLE public.ka_certificates ADD CONSTRAINT ka_certificates_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_certificates ADD CONSTRAINT ka_certificates_student_id_card_milestone_key UNIQUE (student_id, card_milestone);
ALTER TABLE public.ka_certificates ADD CONSTRAINT ka_certificates_student_id_fkey FOREIGN KEY (student_id) REFERENCES ka_profiles(id);
ALTER TABLE public.ka_chat_group_members ADD CONSTRAINT ka_chat_group_members_group_id_fkey FOREIGN KEY (group_id) REFERENCES ka_chat_groups(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_group_members ADD CONSTRAINT ka_chat_group_members_member_role_check CHECK (member_role = ANY (ARRAY['owner'::text, 'member'::text]));
ALTER TABLE public.ka_chat_group_members ADD CONSTRAINT ka_chat_group_members_pkey PRIMARY KEY (group_id, user_id);
ALTER TABLE public.ka_chat_group_members ADD CONSTRAINT ka_chat_group_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_group_messages ADD CONSTRAINT ka_chat_group_messages_body_check CHECK (char_length(body) >= 1 AND char_length(body) <= 2000);
ALTER TABLE public.ka_chat_group_messages ADD CONSTRAINT ka_chat_group_messages_group_id_fkey FOREIGN KEY (group_id) REFERENCES ka_chat_groups(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_group_messages ADD CONSTRAINT ka_chat_group_messages_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_chat_group_messages ADD CONSTRAINT ka_chat_group_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_groups ADD CONSTRAINT ka_chat_groups_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_groups ADD CONSTRAINT ka_chat_groups_name_check CHECK (char_length(name) >= 2 AND char_length(name) <= 70);
ALTER TABLE public.ka_chat_groups ADD CONSTRAINT ka_chat_groups_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_chat_messages ADD CONSTRAINT ka_chat_messages_body_check CHECK (char_length(body) >= 1 AND char_length(body) <= 2000);
ALTER TABLE public.ka_chat_messages ADD CONSTRAINT ka_chat_messages_check CHECK (sender_id <> recipient_id);
ALTER TABLE public.ka_chat_messages ADD CONSTRAINT ka_chat_messages_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_chat_messages ADD CONSTRAINT ka_chat_messages_recipient_id_fkey FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_messages ADD CONSTRAINT ka_chat_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_bio_check CHECK (char_length(bio) <= 160);
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_display_name_check CHECK (char_length(display_name) >= 2 AND char_length(display_name) <= 60);
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_username_check CHECK (username ~ '^[a-z0-9_]{3,24}$'::text);
ALTER TABLE public.ka_chat_profiles ADD CONSTRAINT ka_chat_profiles_username_key UNIQUE (username);
ALTER TABLE public.ka_class_agenda ADD CONSTRAINT ka_class_agenda_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_agenda ADD CONSTRAINT ka_class_agenda_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_agenda ADD CONSTRAINT ka_class_agenda_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_agenda ADD CONSTRAINT ka_class_agenda_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 180);
ALTER TABLE public.ka_class_attendance ADD CONSTRAINT ka_class_attendance_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_attendance ADD CONSTRAINT ka_class_attendance_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_attendance ADD CONSTRAINT ka_class_attendance_session_id_user_id_key UNIQUE (session_id, user_id);
ALTER TABLE public.ka_class_attendance ADD CONSTRAINT ka_class_attendance_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_breakout_members ADD CONSTRAINT ka_class_breakout_members_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_breakout_members ADD CONSTRAINT ka_class_breakout_members_pkey PRIMARY KEY (room_id, user_id);
ALTER TABLE public.ka_class_breakout_members ADD CONSTRAINT ka_class_breakout_members_room_id_fkey FOREIGN KEY (room_id) REFERENCES ka_class_breakout_rooms(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_breakout_members ADD CONSTRAINT ka_class_breakout_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_breakout_rooms ADD CONSTRAINT ka_class_breakout_rooms_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_breakout_rooms ADD CONSTRAINT ka_class_breakout_rooms_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_breakout_rooms ADD CONSTRAINT ka_class_breakout_rooms_room_name_key UNIQUE (room_name);
ALTER TABLE public.ka_class_breakout_rooms ADD CONSTRAINT ka_class_breakout_rooms_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_breakout_rooms ADD CONSTRAINT ka_class_breakout_rooms_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 100);
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_comment_check CHECK (char_length(comment) <= 1000);
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_rating_check CHECK (rating >= 1 AND rating <= 5);
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_session_id_user_id_key UNIQUE (session_id, user_id);
ALTER TABLE public.ka_class_feedback ADD CONSTRAINT ka_class_feedback_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_mic_permissions ADD CONSTRAINT ka_class_mic_permissions_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_class_mic_permissions ADD CONSTRAINT ka_class_mic_permissions_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);
ALTER TABLE public.ka_class_mic_permissions ADD CONSTRAINT ka_class_mic_permissions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_questions ADD CONSTRAINT ka_class_questions_answered_by_fkey FOREIGN KEY (answered_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_questions ADD CONSTRAINT ka_class_questions_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_questions ADD CONSTRAINT ka_class_questions_question_check CHECK (char_length(question) >= 2 AND char_length(question) <= 1000);
ALTER TABLE public.ka_class_questions ADD CONSTRAINT ka_class_questions_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_questions ADD CONSTRAINT ka_class_questions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_quiz_keys ADD CONSTRAINT ka_class_quiz_keys_correct_index_check CHECK (correct_index >= 0 AND correct_index <= 7);
ALTER TABLE public.ka_class_quiz_keys ADD CONSTRAINT ka_class_quiz_keys_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_quiz_keys ADD CONSTRAINT ka_class_quiz_keys_pkey PRIMARY KEY (quiz_id);
ALTER TABLE public.ka_class_quiz_keys ADD CONSTRAINT ka_class_quiz_keys_quiz_id_fkey FOREIGN KEY (quiz_id) REFERENCES ka_class_quizzes(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_quiz_responses ADD CONSTRAINT ka_class_quiz_responses_choice_check CHECK (choice >= 0 AND choice <= 7);
ALTER TABLE public.ka_class_quiz_responses ADD CONSTRAINT ka_class_quiz_responses_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_quiz_responses ADD CONSTRAINT ka_class_quiz_responses_quiz_id_fkey FOREIGN KEY (quiz_id) REFERENCES ka_class_quizzes(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_quiz_responses ADD CONSTRAINT ka_class_quiz_responses_quiz_id_user_id_key UNIQUE (quiz_id, user_id);
ALTER TABLE public.ka_class_quiz_responses ADD CONSTRAINT ka_class_quiz_responses_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_quizzes ADD CONSTRAINT ka_class_quizzes_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_quizzes ADD CONSTRAINT ka_class_quizzes_options_check CHECK (jsonb_typeof(options) = 'array'::text AND jsonb_array_length(options) >= 2 AND jsonb_array_length(options) <= 8);
ALTER TABLE public.ka_class_quizzes ADD CONSTRAINT ka_class_quizzes_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_quizzes ADD CONSTRAINT ka_class_quizzes_question_check CHECK (char_length(question) >= 2 AND char_length(question) <= 500);
ALTER TABLE public.ka_class_quizzes ADD CONSTRAINT ka_class_quizzes_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_schedules ADD CONSTRAINT ka_class_schedules_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_schedules ADD CONSTRAINT ka_class_schedules_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_schedules ADD CONSTRAINT ka_class_schedules_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 180);
ALTER TABLE public.ka_class_sessions ADD CONSTRAINT ka_class_sessions_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_sessions ADD CONSTRAINT ka_class_sessions_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_sessions ADD CONSTRAINT ka_class_sessions_room_code_key UNIQUE (room_code);
ALTER TABLE public.ka_class_sessions ADD CONSTRAINT ka_class_sessions_status_check CHECK (status = ANY (ARRAY['scheduled'::text, 'live'::text, 'ended'::text]));
ALTER TABLE public.ka_class_signals ADD CONSTRAINT ka_class_signals_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_signals ADD CONSTRAINT ka_class_signals_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_signals ADD CONSTRAINT ka_class_signals_target_id_fkey FOREIGN KEY (target_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_tasks ADD CONSTRAINT ka_class_tasks_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_tasks ADD CONSTRAINT ka_class_tasks_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_class_tasks ADD CONSTRAINT ka_class_tasks_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_class_tasks ADD CONSTRAINT ka_class_tasks_session_id_fkey FOREIGN KEY (session_id) REFERENCES ka_class_sessions(id) ON DELETE CASCADE;
ALTER TABLE public.ka_class_tasks ADD CONSTRAINT ka_class_tasks_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 180);
ALTER TABLE public.ka_creator_announcements ADD CONSTRAINT ka_creator_announcements_body_check CHECK (char_length(body) >= 2 AND char_length(body) <= 3000);
ALTER TABLE public.ka_creator_announcements ADD CONSTRAINT ka_creator_announcements_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.ka_creator_announcements ADD CONSTRAINT ka_creator_announcements_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_creator_announcements ADD CONSTRAINT ka_creator_announcements_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 120);
ALTER TABLE public.ka_creator_audit_logs ADD CONSTRAINT ka_creator_audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id);
ALTER TABLE public.ka_creator_audit_logs ADD CONSTRAINT ka_creator_audit_logs_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_creator_emergency_history ADD CONSTRAINT ka_creator_emergency_history_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_creator_emergency_history ADD CONSTRAINT ka_creator_emergency_history_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_creator_feature_flags ADD CONSTRAINT ka_creator_feature_flags_feature_key_check CHECK (feature_key = ANY (ARRAY['online_classroom'::text, 'messaging'::text, 'exams'::text, 'student_groups'::text]));
ALTER TABLE public.ka_creator_feature_flags ADD CONSTRAINT ka_creator_feature_flags_pkey PRIMARY KEY (feature_key);
ALTER TABLE public.ka_creator_feature_flags ADD CONSTRAINT ka_creator_feature_flags_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);
ALTER TABLE public.ka_creator_manager_permissions ADD CONSTRAINT ka_creator_manager_permissions_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_creator_manager_permissions ADD CONSTRAINT ka_creator_manager_permissions_user_id_fkey FOREIGN KEY (user_id) REFERENCES ka_profiles(id) ON DELETE CASCADE;
ALTER TABLE public.ka_creator_presence ADD CONSTRAINT ka_creator_presence_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_creator_presence ADD CONSTRAINT ka_creator_presence_user_id_fkey FOREIGN KEY (user_id) REFERENCES ka_profiles(id) ON DELETE CASCADE;
ALTER TABLE public.ka_creator_system_settings ADD CONSTRAINT ka_creator_system_settings_id_check CHECK (id);
ALTER TABLE public.ka_creator_system_settings ADD CONSTRAINT ka_creator_system_settings_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_effort_awards ADD CONSTRAINT ka_effort_awards_awarded_by_fkey FOREIGN KEY (awarded_by) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public.ka_effort_awards ADD CONSTRAINT ka_effort_awards_awarder_role_check CHECK (awarder_role = ANY (ARRAY['teacher'::text, 'admin'::text]));
ALTER TABLE public.ka_effort_awards ADD CONSTRAINT ka_effort_awards_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_effort_awards ADD CONSTRAINT ka_effort_awards_student_id_fkey FOREIGN KEY (student_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_effort_cards ADD CONSTRAINT ka_effort_cards_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_effort_cards ADD CONSTRAINT ka_effort_cards_student_id_fkey FOREIGN KEY (student_id) REFERENCES ka_profiles(id);
ALTER TABLE public.ka_effort_cards ADD CONSTRAINT ka_effort_cards_teacher_id_fkey FOREIGN KEY (teacher_id) REFERENCES ka_profiles(id);
ALTER TABLE public.ka_effort_certificates ADD CONSTRAINT ka_effort_certificates_milestone_number_check CHECK (milestone_number > 0);
ALTER TABLE public.ka_effort_certificates ADD CONSTRAINT ka_effort_certificates_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_effort_certificates ADD CONSTRAINT ka_effort_certificates_source_role_check CHECK (source_role = ANY (ARRAY['teacher'::text, 'admin'::text]));
ALTER TABLE public.ka_effort_certificates ADD CONSTRAINT ka_effort_certificates_student_id_fkey FOREIGN KEY (student_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_effort_certificates ADD CONSTRAINT ka_effort_certificates_student_id_source_role_milestone_num_key UNIQUE (student_id, source_role, milestone_number);
ALTER TABLE public.ka_exam_answer_keys ADD CONSTRAINT ka_exam_answer_keys_exam_id_fkey FOREIGN KEY (exam_id) REFERENCES ka_exams(id) ON DELETE CASCADE;
ALTER TABLE public.ka_exam_answer_keys ADD CONSTRAINT ka_exam_answer_keys_pkey PRIMARY KEY (exam_id);
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_evaluation_check CHECK (evaluation = ANY (ARRAY['خیلی خوب'::text, 'خوب'::text, 'قابل قبول'::text, 'نیاز به تلاش بیشتر'::text]));
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_exam_id_fkey FOREIGN KEY (exam_id) REFERENCES ka_exams(id) ON DELETE CASCADE;
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_exam_id_student_id_attempt_no_key UNIQUE (exam_id, student_id, attempt_no);
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_status_check CHECK (status = ANY (ARRAY['in_progress'::text, 'submitted'::text, 'graded'::text]));
ALTER TABLE public.ka_exam_attempts ADD CONSTRAINT ka_exam_attempts_student_id_fkey FOREIGN KEY (student_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_duration_minutes_check CHECK (duration_minutes >= 1 AND duration_minutes <= 240);
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_grading_mode_check CHECK (grading_mode = ANY (ARRAY['teacher'::text, 'ai'::text]));
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_max_attempts_check CHECK (max_attempts >= 1 AND max_attempts <= 20);
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_score_policy_check CHECK (score_policy = ANY (ARRAY['highest'::text, 'latest'::text, 'average'::text]));
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_status_check CHECK (status = ANY (ARRAY['draft'::text, 'published'::text, 'paused'::text, 'closed'::text]));
ALTER TABLE public.ka_exams ADD CONSTRAINT ka_exams_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 180);
ALTER TABLE public.ka_guest_requests ADD CONSTRAINT ka_guest_requests_display_name_check CHECK (char_length(btrim(display_name)) >= 2 AND char_length(btrim(display_name)) <= 40);
ALTER TABLE public.ka_guest_requests ADD CONSTRAINT ka_guest_requests_guest_token_key UNIQUE (guest_token);
ALTER TABLE public.ka_guest_requests ADD CONSTRAINT ka_guest_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_guest_requests ADD CONSTRAINT ka_guest_requests_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES auth.users(id);
ALTER TABLE public.ka_guest_requests ADD CONSTRAINT ka_guest_requests_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text]));
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_category_check CHECK (category = ANY (ARRAY['account'::text, 'lesson'::text, 'exam'::text, 'technical'::text, 'suggestion'::text, 'other'::text]));
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_handled_by_fkey FOREIGN KEY (handled_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_message_check CHECK (char_length(message) >= 5 AND char_length(message) <= 3000);
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_staff_reply_check CHECK (staff_reply IS NULL OR char_length(staff_reply) <= 3000);
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_status_check CHECK (status = ANY (ARRAY['open'::text, 'in_progress'::text, 'answered'::text, 'closed'::text]));
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_subject_check CHECK (char_length(subject) >= 3 AND char_length(subject) <= 140);
ALTER TABLE public.ka_help_tickets ADD CONSTRAINT ka_help_tickets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_leaderboard_optins ADD CONSTRAINT ka_leaderboard_optins_display_alias_check CHECK (char_length(display_alias) >= 2 AND char_length(display_alias) <= 24);
ALTER TABLE public.ka_leaderboard_optins ADD CONSTRAINT ka_leaderboard_optins_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_leaderboard_optins ADD CONSTRAINT ka_leaderboard_optins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_lessons ADD CONSTRAINT ka_lessons_created_by_fkey FOREIGN KEY (created_by) REFERENCES ka_profiles(id);
ALTER TABLE public.ka_lessons ADD CONSTRAINT ka_lessons_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_lessons ADD CONSTRAINT ka_lessons_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES ka_subjects(id) ON DELETE SET NULL;
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_body_check CHECK (char_length(body) >= 1 AND char_length(body) <= 2000);
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_category_check CHECK (category = ANY (ARRAY['general'::text, 'exam'::text, 'homework'::text, 'achievement'::text, 'schedule'::text, 'message'::text, 'system'::text]));
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_link_safe CHECK (link_url IS NULL OR link_url ~~ './%'::text OR link_url ~~ 'https://arsinkhalilpour.github.io/academy-knight/%'::text);
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_recipient_id_fkey FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_sender_role_check CHECK (sender_role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]));
ALTER TABLE public.ka_notifications ADD CONSTRAINT ka_notifications_title_check CHECK (char_length(title) >= 2 AND char_length(title) <= 140);
ALTER TABLE public.ka_profiles ADD CONSTRAINT ka_profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_profiles ADD CONSTRAINT ka_profiles_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_profiles ADD CONSTRAINT ka_profiles_role_check CHECK (role = ANY (ARRAY['student'::text, 'teacher'::text, 'admin'::text, 'creator'::text]));
ALTER TABLE public.ka_student_activity ADD CONSTRAINT ka_student_activity_page_path_check CHECK (char_length(page_path) >= 1 AND char_length(page_path) <= 120);
ALTER TABLE public.ka_student_activity ADD CONSTRAINT ka_student_activity_page_title_check CHECK (char_length(page_title) >= 1 AND char_length(page_title) <= 160);
ALTER TABLE public.ka_student_activity ADD CONSTRAINT ka_student_activity_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_student_activity ADD CONSTRAINT ka_student_activity_section_title_check CHECK (char_length(section_title) <= 160);
ALTER TABLE public.ka_student_activity ADD CONSTRAINT ka_student_activity_student_id_fkey FOREIGN KEY (student_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_subjects ADD CONSTRAINT ka_subjects_name_key UNIQUE (name);
ALTER TABLE public.ka_subjects ADD CONSTRAINT ka_subjects_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_support_sessions ADD CONSTRAINT ka_support_sessions_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_support_sessions ADD CONSTRAINT ka_support_sessions_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_support_sessions ADD CONSTRAINT ka_support_sessions_status_check CHECK (status = ANY (ARRAY['active'::text, 'ended'::text]));
ALTER TABLE public.ka_support_sessions ADD CONSTRAINT ka_support_sessions_target_user_id_fkey FOREIGN KEY (target_user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_teacher_messages ADD CONSTRAINT ka_teacher_messages_message_check CHECK (char_length(message) >= 1 AND char_length(message) <= 2000);
ALTER TABLE public.ka_teacher_messages ADD CONSTRAINT ka_teacher_messages_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_teacher_messages ADD CONSTRAINT ka_teacher_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_teacher_messages ADD CONSTRAINT ka_teacher_messages_sender_role_check CHECK (sender_role = ANY (ARRAY['student'::text, 'teacher'::text]));
ALTER TABLE public.ka_teacher_messages ADD CONSTRAINT ka_teacher_messages_student_id_fkey FOREIGN KEY (student_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_tutor_history ADD CONSTRAINT ka_tutor_history_answer_check CHECK (char_length(answer) >= 1 AND char_length(answer) <= 12000);
ALTER TABLE public.ka_tutor_history ADD CONSTRAINT ka_tutor_history_pkey PRIMARY KEY (id);
ALTER TABLE public.ka_tutor_history ADD CONSTRAINT ka_tutor_history_question_check CHECK (char_length(question) >= 1 AND char_length(question) <= 1500);
ALTER TABLE public.ka_tutor_history ADD CONSTRAINT ka_tutor_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_tutor_memory ADD CONSTRAINT ka_tutor_memory_memory_text_check CHECK (char_length(memory_text) <= 500);
ALTER TABLE public.ka_tutor_memory ADD CONSTRAINT ka_tutor_memory_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_tutor_memory ADD CONSTRAINT ka_tutor_memory_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.ka_tutor_rate_limits ADD CONSTRAINT ka_tutor_rate_limits_pkey PRIMARY KEY (user_id);
ALTER TABLE public.ka_tutor_rate_limits ADD CONSTRAINT ka_tutor_rate_limits_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE INDEX ka_files_lesson_idx ON public.ka_academy_files USING btree (lesson_id);
CREATE INDEX ka_certificates_student_idx ON public.ka_certificates USING btree (student_id);
CREATE INDEX ka_cards_student_idx ON public.ka_effort_cards USING btree (student_id);
CREATE INDEX ka_cards_teacher_idx ON public.ka_effort_cards USING btree (teacher_id);
CREATE INDEX ka_exam_attempts_student_idx ON public.ka_exam_attempts USING btree (student_id, exam_id);
CREATE INDEX ka_exams_created_by_idx ON public.ka_exams USING btree (created_by);
CREATE INDEX ka_exams_status_idx ON public.ka_exams USING btree (status);
CREATE INDEX ka_help_tickets_user_created_idx ON public.ka_help_tickets USING btree (user_id, created_at DESC);
CREATE INDEX ka_lessons_creator_idx ON public.ka_lessons USING btree (created_by);
CREATE INDEX ka_lessons_subject_idx ON public.ka_lessons USING btree (subject_id);
CREATE INDEX ka_notifications_recipient_created_idx ON public.ka_notifications USING btree (recipient_id, created_at DESC);
CREATE INDEX ka_student_activity_student_time_idx ON public.ka_student_activity USING btree (student_id, visited_at DESC);
CREATE INDEX ka_student_activity_time_idx ON public.ka_student_activity USING btree (visited_at DESC);
CREATE INDEX ka_teacher_messages_student_created_idx ON public.ka_teacher_messages USING btree (student_id, created_at);
CREATE INDEX ka_tutor_history_user_created_idx ON public.ka_tutor_history USING btree (user_id, created_at DESC);

-- 2. Public functions and execute privileges
SET check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.ka_admin_get_my_permissions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v jsonb;
begin
 if not exists(select 1 from public.ka_profiles where id=auth.uid() and role='admin' and approved=true) then
  raise exception 'approved_admin_required';
 end if;
 select jsonb_build_object(
  'dashboard',coalesce(can_dashboard,false),'content',coalesce(can_content,false),
  'staff_management',coalesce(can_staff_management,false),'rewards',coalesce(can_rewards,false)
 ) into v from public.ka_creator_manager_permissions where user_id=auth.uid();
 return coalesce(v,'{"dashboard":false,"content":false,"staff_management":false,"rewards":false}'::jsonb);
end; $function$

REVOKE ALL ON FUNCTION public."ka_admin_get_my_permissions"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_admin_get_my_permissions() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_admin_list_people()
 RETURNS TABLE(user_id uuid, full_name text, email text, role text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid() and p.role::text = 'admin' and p.approved is true
  ) then
    raise exception 'فقط مدیر تأییدشده اجازه دسترسی دارد.' using errcode = '42501';
  end if;
  return query
    select p.id,
      coalesce(u.raw_user_meta_data->>'full_name', ''),
      coalesce(u.email, ''),
      p.role::text
    from public.ka_profiles p
    join auth.users u on u.id = p.id
    where p.approved is true and p.role::text in ('student', 'teacher')
    order by lower(coalesce(u.raw_user_meta_data->>'full_name', u.email, ''));
end;
$function$

REVOKE ALL ON FUNCTION public."ka_admin_list_people"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_admin_list_people() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_admin_set_teacher_role(target_id uuid, new_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare target_role text;
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid() and p.role::text = 'admin' and p.approved is true
  ) then
    raise exception 'فقط مدیر تأییدشده اجازه تغییر دسترسی دارد.' using errcode = '42501';
  end if;
  if new_role is null or new_role not in ('student', 'teacher') then
    raise exception 'مدیر فقط می‌تواند دسترسی معلم را فعال یا لغو کند.';
  end if;
  if target_id = auth.uid() then
    raise exception 'تغییر نقش حساب خودتان مجاز نیست.';
  end if;
  select p.role::text into target_role
  from public.ka_profiles p
  where p.id = target_id and p.approved is true;
  if target_role not in ('student', 'teacher') then
    raise exception 'حساب هدف پیدا نشد یا قابل مدیریت نیست.';
  end if;
  execute format('update public.ka_profiles set role = %L where id = $1', new_role) using target_id;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_admin_set_teacher_role"(target_id uuid, new_role text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_admin_set_teacher_role(target_id uuid, new_role text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_award_certificate()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
    total_cards INTEGER;
    milestone INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO total_cards
    FROM public.ka_effort_cards
    WHERE student_id = NEW.student_id;

    IF total_cards >= 10 THEN
        milestone := (total_cards / 10) * 10;

        INSERT INTO public.ka_certificates
            (student_id, card_milestone)
        VALUES
            (NEW.student_id, milestone)
        ON CONFLICT (student_id, card_milestone)
        DO NOTHING;
    END IF;

    RETURN NEW;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_award_certificate"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_award_effort_card(target_student uuid, award_note text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  actor_role text;
  card_total integer;
  certificate_total integer;
  threshold integer;
  milestone integer;
begin
  select p.role::text into actor_role
  from public.ka_profiles p
  where p.id = auth.uid() and p.approved is true
    and p.role::text in ('teacher', 'admin');
  if actor_role is null then
    raise exception 'فقط معلم یا مدیر تأییدشده می‌تواند کارت تلاش بدهد.' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = target_student and p.role::text = 'student' and p.approved is true
  ) then
    raise exception 'دانش‌آموز تأییدشده پیدا نشد.';
  end if;

  perform pg_advisory_xact_lock(hashtext(target_student::text));
  insert into public.ka_effort_awards(student_id, awarded_by, awarder_role, note)
  values (target_student, auth.uid(), actor_role, left(coalesce(award_note, ''), 500));

  select count(*)::integer into card_total
  from public.ka_effort_awards
  where student_id = target_student and awarder_role = actor_role;

  threshold := case when actor_role = 'teacher' then 10 else 1 end;
  milestone := floor(card_total::numeric / threshold)::integer;
  insert into public.ka_effort_certificates(student_id, source_role, milestone_number)
  select target_student, actor_role, n
  from generate_series(1, milestone) as n
  on conflict (student_id, source_role, milestone_number) do nothing;

  select count(*)::integer into certificate_total
  from public.ka_effort_certificates
  where student_id = target_student;

  return jsonb_build_object(
    'card_total', card_total,
    'certificate_total', certificate_total,
    'award_role', actor_role,
    'threshold', threshold
  );
end;
$function$

REVOKE ALL ON FUNCTION public."ka_award_effort_card"(target_student uuid, award_note text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_award_effort_card(target_student uuid, award_note text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_chat_cleanup_deleted_academy_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 delete from public.ka_chat_messages
 where sender_id = old.id or recipient_id = old.id;

 delete from public.ka_chat_group_messages
 where sender_id = old.id;

 delete from public.ka_chat_group_members
 where user_id = old.id;

 delete from public.ka_chat_groups
 where created_by = old.id;

 delete from public.ka_chat_profiles
 where user_id = old.id;

 return old;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_chat_cleanup_deleted_academy_user"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_chat_get_roles(user_ids uuid[])
 RETURNS TABLE(user_id uuid, role text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select p.id, p.role::text
 from public.ka_profiles p
 where p.id = any(user_ids)
   and p.approved = true
   and public.ka_chat_is_approved_user((select auth.uid()));
$function$

REVOKE ALL ON FUNCTION public."ka_chat_get_roles"(user_ids uuid[]) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_chat_get_roles(user_ids uuid[]) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_chat_is_approved_user(uid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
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
$function$

REVOKE ALL ON FUNCTION public."ka_chat_is_approved_user"(uid uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_chat_is_approved_user(uid uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_chat_is_member(gid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select public.ka_chat_is_approved_user((select auth.uid()))
     and exists (
       select 1
       from public.ka_chat_group_members m
       where m.group_id = gid
         and m.user_id = (select auth.uid())
     );
$function$

REVOKE ALL ON FUNCTION public."ka_chat_is_member"(gid uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_chat_is_member(gid uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_chat_is_owner(gid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select public.ka_chat_is_approved_user((select auth.uid()))
     and exists (
       select 1
       from public.ka_chat_groups g
       where g.id = gid
         and g.created_by = (select auth.uid())
     );
$function$

REVOKE ALL ON FUNCTION public."ka_chat_is_owner"(gid uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_chat_is_owner(gid uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_chat_user_has_role(uid uuid, expected_role text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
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
$function$

REVOKE ALL ON FUNCTION public."ka_chat_user_has_role"(uid uuid, expected_role text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_chat_user_has_role(uid uuid, expected_role text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_add_group_member(p_group_id uuid, p_user_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 if not exists(select 1 from public.ka_profiles where id=p_user_id and approved=true) then raise exception 'Approved user not found'; end if;
 insert into public.ka_chat_group_members(group_id,user_id,member_role) values(p_group_id,p_user_id,'member') on conflict(group_id,user_id) do nothing;
 perform public.ka_creator_log('group_member_added','group',p_group_id::text,jsonb_build_object('user_id',p_user_id));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_add_group_member"(p_group_id uuid, p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_add_group_member(p_group_id uuid, p_user_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_approve_signup(target_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid() and p.role::text = 'creator' and p.approved is true
  ) then
    raise exception 'فقط Creator اجازه تأیید ثبت‌نام دارد.' using errcode = '42501';
  end if;
  update public.ka_profiles
  set approved = true
  where id = target_id and role::text = 'student' and approved is not true;
  if not found then
    raise exception 'درخواست در انتظار تأیید پیدا نشد.';
  end if;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_approve_signup"(target_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_approve_signup(target_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_approve_user(target_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.ka_profiles p
    WHERE p.id = auth.uid()
      AND p.role IN ('creator', 'admin')
      AND p.approved = true
  ) THEN
    RAISE EXCEPTION 'اجازه دسترسی ندارید';
  END IF;

  UPDATE public.ka_profiles
  SET approved = true, rejected = false
  WHERE id = target_id AND approved = false;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_approve_user"(target_id uuid) FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_audit_row_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
 v_old jsonb; v_new jsonb; v_id text; v_changed jsonb;
begin
 if tg_op <> 'INSERT' then v_old:=to_jsonb(old); end if;
 if tg_op <> 'DELETE' then v_new:=to_jsonb(new); end if;
 v_id:=coalesce(v_new->>'id',v_new->>'user_id',v_old->>'id',v_old->>'user_id','unknown');
 if tg_op='INSERT' then v_changed:=(select coalesce(jsonb_agg(key),'[]'::jsonb) from jsonb_object_keys(v_new) as key);
 elsif tg_op='DELETE' then v_changed:=(select coalesce(jsonb_agg(key),'[]'::jsonb) from jsonb_object_keys(v_old) as key);
 else
   select coalesce(jsonb_agg(n.key),'[]'::jsonb) into v_changed
   from jsonb_each(v_new) n
   join jsonb_each(v_old) o using(key)
   where n.value is distinct from o.value;
 end if;
 insert into public.ka_creator_audit_logs(actor_id,action,target_type,target_id,details,created_at)
 values(auth.uid(),lower(tg_op)||'_row',tg_table_name,v_id,jsonb_build_object('changed_fields',v_changed),now());
 if tg_op='DELETE' then return old; else return new; end if;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_audit_row_change"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_create_announcement(p_title text, p_body text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare new_id uuid;
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 insert into public.ka_creator_announcements(title,body,created_by) values(trim(p_title),trim(p_body),(select auth.uid())) returning id into new_id;
 perform public.ka_creator_log('announcement_created','announcement',new_id::text,jsonb_build_object('title',trim(p_title)));
 return new_id;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_create_announcement"(p_title text, p_body text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_create_announcement(p_title text, p_body text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_create_group(p_name text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare new_id uuid;
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 insert into public.ka_chat_groups(name,created_by) values (trim(p_name),(select auth.uid())) returning id into new_id;
 insert into public.ka_chat_group_members(group_id,user_id,member_role) values(new_id,(select auth.uid()),'owner');
 perform public.ka_creator_log('group_created','group',new_id::text,jsonb_build_object('name',trim(p_name)));
 return new_id;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_create_group"(p_name text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_create_group(p_name text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_create_lesson(lesson_title text, lesson_description text DEFAULT ''::text, make_published boolean DEFAULT false)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare new_id uuid;
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid() and p.role::text = 'creator' and p.approved is true
  ) then
    raise exception 'فقط Creator اجازه افزودن محتوا دارد.' using errcode = '42501';
  end if;
  if length(trim(coalesce(lesson_title, ''))) < 2 or length(lesson_title) > 150 then
    raise exception 'عنوان درس باید بین ۲ تا ۱۵۰ نویسه باشد.';
  end if;
  insert into public.ka_lessons (title, description, created_by, published)
  values (trim(lesson_title), left(coalesce(lesson_description, ''), 2000), auth.uid(), make_published)
  returning id into new_id;
  return new_id;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_create_lesson"(lesson_title text, lesson_description text, make_published boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_create_lesson(lesson_title text, lesson_description text, make_published boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_delete_group(p_group_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 if not exists(select 1 from public.ka_chat_groups where id=p_group_id) then raise exception 'Group not found'; end if;
 delete from public.ka_chat_group_messages where group_id=p_group_id;
 delete from public.ka_chat_group_members where group_id=p_group_id;
 delete from public.ka_chat_groups where id=p_group_id;
 perform public.ka_creator_log('group_deleted','group',p_group_id::text);
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_delete_group"(p_group_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_delete_group(p_group_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_effort_overview_v1()
 RETURNS TABLE(student_id uuid, student_name text, teacher_cards bigint, admin_cards bigint, certificate_count bigint, latest_award_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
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
$function$

REVOKE ALL ON FUNCTION public."ka_creator_effort_overview_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_effort_overview_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_accounts_v1()
 RETURNS TABLE(user_id uuid, full_name text, email text, role text, approved boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 return query
 select p.id,p.full_name,p.email,p.role,p.approved
 from public.ka_profiles p
 where p.role <> 'creator' and (p.approved is true or p.rejected is true)
 order by p.approved desc,lower(coalesce(p.full_name,''));
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_list_accounts_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_accounts_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_announcements()
 RETURNS TABLE(id uuid, title text, body text, active boolean, created_at timestamp with time zone)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select a.id,a.title,a.body,a.active,a.created_at from public.ka_creator_announcements a
 where public.ka_is_creator() order by a.created_at desc;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_announcements"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_announcements() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_audit_logs(p_limit integer DEFAULT 100)
 RETURNS TABLE(id bigint, actor_id uuid, actor_name text, action text, target_type text, target_id text, details jsonb, created_at timestamp with time zone)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select l.id,l.actor_id,coalesce(p.full_name,p.email,l.actor_id::text,'سیستم'),
        l.action,l.target_type,l.target_id,l.details,l.created_at
 from public.ka_creator_audit_logs l
 left join public.ka_profiles p on p.id=l.actor_id
 where public.ka_is_creator()
 order by l.created_at desc
 limit greatest(1,least(coalesce(p_limit,100),250));
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_audit_logs"(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_audit_logs(p_limit integer) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_emergency_history(p_limit integer DEFAULT 30)
 RETURNS TABLE(id bigint, emergency_mode boolean, emergency_message text, actor_name text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.ka_is_creator() then
    raise exception 'creator_only';
  end if;
  return query
  select h.id, h.emergency_mode, h.emergency_message,
         coalesce(p.full_name, 'حساب حذف‌شده')::text,
         h.created_at
  from public.ka_creator_emergency_history h
  left join public.ka_profiles p on p.id = h.actor_id
  order by h.created_at desc
  limit greatest(1, least(coalesce(p_limit,30),100));
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_emergency_history"(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_emergency_history(p_limit integer) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_exams()
 RETURNS TABLE(id uuid, title text, subject text, status text, created_at timestamp with time zone, created_by uuid)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select e.id,e.title,e.subject,e.status,e.created_at,e.created_by
 from public.ka_exams e where public.ka_is_creator() order by e.created_at desc;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_exams"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_exams() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_feature_flags()
 RETURNS TABLE(feature_key text, enabled boolean, updated_at timestamp with time zone)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$ select f.feature_key,f.enabled,f.updated_at from public.ka_creator_feature_flags f where public.ka_is_creator() order by f.feature_key; $function$

REVOKE ALL ON FUNCTION public."ka_creator_list_feature_flags"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_feature_flags() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_group_members(p_group_id uuid)
 RETURNS TABLE(user_id uuid, full_name text, email text, member_role text)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select m.user_id,coalesce(p.full_name,''),coalesce(p.email,''),m.member_role
 from public.ka_chat_group_members m left join public.ka_profiles p on p.id=m.user_id
 where public.ka_is_creator() and m.group_id=p_group_id order by m.joined_at;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_group_members"(p_group_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_group_members(p_group_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_groups()
 RETURNS TABLE(id uuid, name text, created_at timestamp with time zone, member_count bigint)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select g.id,g.name,g.created_at,count(m.user_id)
 from public.ka_chat_groups g left join public.ka_chat_group_members m on m.group_id=g.id
 where public.ka_is_creator()
 group by g.id,g.name,g.created_at order by g.created_at desc;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_groups"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_groups() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_manager_permissions()
 RETURNS TABLE(user_id uuid, full_name text, email text, can_accounts boolean, can_groups boolean, can_exams boolean, can_announcements boolean, can_features boolean, can_audit boolean, can_backup boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'creator_only'; end if;
 return query
 select k.id,coalesce(k.full_name,''),coalesce(k.email,''),coalesce(m.can_accounts,false),coalesce(m.can_groups,false),
 coalesce(m.can_exams,false),coalesce(m.can_announcements,false),coalesce(m.can_features,false),coalesce(m.can_audit,false),coalesce(m.can_backup,false)
 from public.ka_profiles k left join public.ka_creator_manager_permissions m on m.user_id=k.id
 where k.role='admin' and k.approved=true order by k.full_name;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_list_manager_permissions"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_manager_permissions() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_manager_permissions_v2()
 RETURNS TABLE(user_id uuid, full_name text, email text, can_dashboard boolean, can_content boolean, can_staff_management boolean, can_rewards boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'creator_only'; end if;
 return query
 select k.id,coalesce(k.full_name,''),coalesce(k.email,''),coalesce(m.can_dashboard,false),coalesce(m.can_content,false),coalesce(m.can_staff_management,false),coalesce(m.can_rewards,false)
 from public.ka_profiles k left join public.ka_creator_manager_permissions m on m.user_id=k.id
 where k.role='admin' and k.approved=true order by k.full_name;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_list_manager_permissions_v2"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_manager_permissions_v2() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_pending_users_v2()
 RETURNS TABLE(user_id uuid, full_name text, email text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
BEGIN

    -- بررسی دسترسی سازنده
    IF NOT EXISTS (
        SELECT 1
        FROM public.ka_profiles p
        WHERE p.id = auth.uid()
          AND p.role = 'creator'
          AND p.approved IS TRUE
    ) THEN
        RAISE EXCEPTION 'اجازه دسترسی ندارید.'
            USING ERRCODE = '42501';
    END IF;

    -- دریافت کاربران منتظر تأیید
    RETURN QUERY
    SELECT
        p.id::uuid,
        COALESCE(p.full_name, '')::text,
        COALESCE(p.email, '')::text,
        p.created_at::timestamptz
    FROM public.ka_profiles p
    WHERE p.approved IS NOT TRUE
      AND p.rejected IS NOT TRUE
      AND p.role = 'student'
    ORDER BY p.created_at ASC;

END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_pending_users_v2"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_pending_users_v2() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_presence()
 RETURNS TABLE(user_id uuid, full_name text, role text, current_page text, last_seen timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'creator_only'; end if;
 return query
 select p.user_id,coalesce(k.full_name,k.email,'کاربر'),k.role,p.current_page,p.last_seen
 from public.ka_creator_presence p join public.ka_profiles k on k.id=p.user_id
 where p.last_seen > now()-interval '3 minutes'
 order by p.last_seen desc;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_list_presence"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_presence() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_list_users()
 RETURNS TABLE(user_id uuid, email text, full_name text, role text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.ka_profiles p
    WHERE p.id = auth.uid()
      AND p.role = 'creator'
      AND p.approved = true
  ) THEN
    RAISE EXCEPTION 'فقط Creator اجازه دسترسی دارد';
  END IF;

  RETURN QUERY
  SELECT
    p.id,
    u.email::text,
    COALESCE(u.raw_user_meta_data->>'full_name', 'بدون نام'),
    p.role::text,
    u.created_at
  FROM public.ka_profiles p
  JOIN auth.users u ON u.id = p.id
  WHERE p.approved = true
    AND p.rejected = false
  ORDER BY u.created_at DESC;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_users"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_list_users_v2()
 RETURNS TABLE(user_id uuid, full_name text, email text, role text, approved boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
BEGIN

    -- بررسی دسترسی سازنده سایت
    IF NOT EXISTS (
        SELECT 1
        FROM public.ka_profiles p
        WHERE p.id = auth.uid()
          AND p.role = 'creator'
          AND p.approved IS TRUE
    ) THEN
        RAISE EXCEPTION 'اجازه دسترسی ندارید.'
            USING ERRCODE = '42501';
    END IF;

    -- دریافت اطلاعات کاربران
    RETURN QUERY
    SELECT
        p.id::uuid,
        COALESCE(p.full_name, '')::text,
        COALESCE(p.email, '')::text,
        p.role::text,
        p.approved::boolean
    FROM public.ka_profiles p
    WHERE p.approved IS TRUE
    ORDER BY LOWER(COALESCE(p.full_name, ''));

END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_list_users_v2"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_list_users_v2() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_log(p_action text, p_target_type text, p_target_id text, p_details jsonb DEFAULT '{}'::jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 insert into public.ka_creator_audit_logs(actor_id,action,target_type,target_id,details)
 values ((select auth.uid()),left(p_action,80),left(p_target_type,80),left(coalesce(p_target_id,''),160),coalesce(p_details,'{}'::jsonb));
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_log"(p_action text, p_target_type text, p_target_id text, p_details jsonb) FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_pending_users()
 RETURNS TABLE(user_id uuid, email text, full_name text, role text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.ka_profiles p
    WHERE p.id = auth.uid()
      AND p.role IN ('creator', 'admin')
      AND p.approved = true
  ) THEN
    RAISE EXCEPTION 'اجازه دسترسی ندارید';
  END IF;

  RETURN QUERY
  SELECT p.id, u.email::text,
    COALESCE(u.raw_user_meta_data->>'full_name', 'بدون نام'),
    p.role::text, u.created_at
  FROM public.ka_profiles p
  JOIN auth.users u ON u.id = p.id
  WHERE p.approved = false AND p.rejected = false
  ORDER BY u.created_at DESC;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_pending_users"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_reject_user(target_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.ka_profiles p
    WHERE p.id = auth.uid()
      AND p.role IN ('creator', 'admin')
      AND p.approved = true
  ) THEN
    RAISE EXCEPTION 'اجازه دسترسی ندارید';
  END IF;

  UPDATE public.ka_profiles
  SET rejected = true
  WHERE id = target_id AND approved = false;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_reject_user"(target_id uuid) FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_remove_group_member(p_group_id uuid, p_user_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 delete from public.ka_chat_group_members where group_id=p_group_id and user_id=p_user_id;
 perform public.ka_creator_log('group_member_removed','group',p_group_id::text,jsonb_build_object('user_id',p_user_id));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_remove_group_member"(p_group_id uuid, p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_remove_group_member(p_group_id uuid, p_user_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_rename_group(p_group_id uuid, p_name text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 update public.ka_chat_groups set name=trim(p_name) where id=p_group_id;
 if not found then raise exception 'Group not found'; end if;
 perform public.ka_creator_log('group_renamed','group',p_group_id::text,jsonb_build_object('name',trim(p_name)));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_rename_group"(p_group_id uuid, p_name text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_rename_group(p_group_id uuid, p_name text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_revoke_student_access_v1(target_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid()
      and p.role::text = 'creator'
      and p.approved is true
  ) then
    raise exception 'فقط Creator تأییدشده اجازه لغو دسترسی دارد.'
      using errcode = '42501';
  end if;

  update public.ka_profiles
  set approved = false
  where id = target_id
    and role::text = 'student'
    and approved is true;

  if not found then
    raise exception 'دانش‌آموز تأییدشده پیدا نشد یا دسترسی او قبلاً لغو شده است.';
  end if;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_revoke_student_access_v1"(target_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_revoke_student_access_v1(target_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_account_access(p_target_id uuid, p_enabled boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare target_role text;
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 select role into target_role from public.ka_profiles where id=p_target_id for update;
 if target_role is null then raise exception 'User not found'; end if;
 if target_role='creator' then raise exception 'Creator account cannot be changed here'; end if;
 update public.ka_profiles set approved=p_enabled,rejected=(not p_enabled) where id=p_target_id;
 perform public.ka_creator_log(case when p_enabled then 'account_reactivated' else 'account_suspended' end,'user',p_target_id::text,jsonb_build_object('role',target_role));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_account_access"(p_target_id uuid, p_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_account_access(p_target_id uuid, p_enabled boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_announcement_active(p_id uuid, p_active boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 update public.ka_creator_announcements set active=p_active where id=p_id;
 if not found then raise exception 'Announcement not found'; end if;
 perform public.ka_creator_log(case when p_active then 'announcement_activated' else 'announcement_hidden' end,'announcement',p_id::text);
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_announcement_active"(p_id uuid, p_active boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_announcement_active(p_id uuid, p_active boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_announcement_audience(p_admin boolean, p_teacher boolean, p_student boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 update public.ka_creator_system_settings
 set announcements_show_admin=p_admin,
     announcements_show_teacher=p_teacher,
     announcements_show_student=p_student,
     updated_by=(select auth.uid()), updated_at=now()
 where id=true;
 if not found then raise exception 'System settings row not found'; end if;
 perform public.ka_creator_log('announcement_audience_updated','system_setting','announcement_audience',
  jsonb_build_object('admin',p_admin,'teacher',p_teacher,'student',p_student));
 return true;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_set_announcement_audience"(p_admin boolean, p_teacher boolean, p_student boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_announcement_audience(p_admin boolean, p_teacher boolean, p_student boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_announcement_visibility(p_visible boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.ka_is_creator() then
    raise exception 'Creator access required';
  end if;
  update public.ka_creator_system_settings
  set announcements_global_visible = p_visible,
      updated_by = (select auth.uid()),
      updated_at = now()
  where id = true;
  if not found then
    raise exception 'System settings row not found';
  end if;
  perform public.ka_creator_log(
    case when p_visible then 'announcements_global_enabled' else 'announcements_global_disabled' end,
    'system_setting',
    'announcements_global_visible',
    jsonb_build_object('visible',p_visible)
  );
  return true;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_set_announcement_visibility"(p_visible boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_announcement_visibility(p_visible boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_emergency(p_enabled boolean, p_message text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_message text;
begin
  if not public.ka_is_creator() then
    raise exception 'creator_only';
  end if;

  update public.ka_creator_system_settings
  set emergency_mode = p_enabled,
      emergency_message = coalesce(nullif(left(trim(p_message),500),''), emergency_message),
      updated_by = auth.uid(),
      updated_at = now()
  where id = true
  returning emergency_message into v_message;

  insert into public.ka_creator_emergency_history(emergency_mode, emergency_message, actor_id)
  values (p_enabled, v_message, auth.uid());

  perform public.ka_creator_log(
    case when p_enabled then 'emergency_enabled' else 'emergency_disabled' end,
    'system',
    'global',
    jsonb_build_object('message', coalesce(v_message,''))
  );
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_set_emergency"(p_enabled boolean, p_message text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_emergency(p_enabled boolean, p_message text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_exam_status(p_exam_id uuid, p_status text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 if p_status not in ('draft','published','closed') then raise exception 'Invalid exam status'; end if;
 update public.ka_exams set status=p_status,updated_at=now() where id=p_exam_id;
 if not found then raise exception 'Exam not found'; end if;
 perform public.ka_creator_log('exam_status_changed','exam',p_exam_id::text,jsonb_build_object('status',p_status));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_exam_status"(p_exam_id uuid, p_status text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_exam_status(p_exam_id uuid, p_status text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_feature_flag(p_key text, p_enabled boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'Creator access required'; end if;
 if p_key not in ('online_classroom','messaging','exams','student_groups') then raise exception 'Invalid feature key'; end if;
 insert into public.ka_creator_feature_flags(feature_key,enabled,updated_by,updated_at)
 values(p_key,p_enabled,(select auth.uid()),now())
 on conflict(feature_key) do update set enabled=excluded.enabled,updated_by=excluded.updated_by,updated_at=now();
 perform public.ka_creator_log('feature_flag_changed','feature',p_key,jsonb_build_object('enabled',p_enabled));
 return true;
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_feature_flag"(p_key text, p_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_feature_flag(p_key text, p_enabled boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_manager_permissions(p_user_id uuid, p_can_accounts boolean, p_can_groups boolean, p_can_exams boolean, p_can_announcements boolean, p_can_features boolean, p_can_audit boolean, p_can_backup boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'creator_only'; end if;
 if not exists(select 1 from public.ka_profiles where id=p_user_id and role='admin' and approved=true) then raise exception 'approved_admin_required'; end if;
 insert into public.ka_creator_manager_permissions(user_id,can_accounts,can_groups,can_exams,can_announcements,can_features,can_audit,can_backup,updated_by,updated_at)
 values(p_user_id,p_can_accounts,p_can_groups,p_can_exams,p_can_announcements,p_can_features,p_can_audit,p_can_backup,auth.uid(),now())
 on conflict(user_id) do update set can_accounts=excluded.can_accounts,can_groups=excluded.can_groups,can_exams=excluded.can_exams,can_announcements=excluded.can_announcements,can_features=excluded.can_features,can_audit=excluded.can_audit,can_backup=excluded.can_backup,updated_by=excluded.updated_by,updated_at=now();
 perform public.ka_creator_log('manager_permissions_updated','profile',p_user_id::text,jsonb_build_object('permissions',jsonb_build_object('accounts',p_can_accounts,'groups',p_can_groups,'exams',p_can_exams,'announcements',p_can_announcements,'features',p_can_features,'audit',p_can_audit,'backup',p_can_backup)));
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_manager_permissions"(p_user_id uuid, p_can_accounts boolean, p_can_groups boolean, p_can_exams boolean, p_can_announcements boolean, p_can_features boolean, p_can_audit boolean, p_can_backup boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_manager_permissions(p_user_id uuid, p_can_accounts boolean, p_can_groups boolean, p_can_exams boolean, p_can_announcements boolean, p_can_features boolean, p_can_audit boolean, p_can_backup boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_manager_permissions_v2(p_user_id uuid, p_can_dashboard boolean, p_can_content boolean, p_can_staff_management boolean, p_can_rewards boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.ka_is_creator() then raise exception 'creator_only'; end if;
 if not exists(select 1 from public.ka_profiles where id=p_user_id and role='admin' and approved=true) then raise exception 'approved_admin_required'; end if;
 insert into public.ka_creator_manager_permissions(user_id,can_dashboard,can_content,can_staff_management,can_rewards,updated_by,updated_at)
 values(p_user_id,p_can_dashboard,p_can_content,p_can_staff_management,p_can_rewards,auth.uid(),now())
 on conflict(user_id) do update set can_dashboard=excluded.can_dashboard,can_content=excluded.can_content,can_staff_management=excluded.can_staff_management,can_rewards=excluded.can_rewards,updated_by=excluded.updated_by,updated_at=now();
 perform public.ka_creator_log('manager_permissions_updated','profile',p_user_id::text,jsonb_build_object('dashboard',p_can_dashboard,'content',p_can_content,'staff_management',p_can_staff_management,'rewards',p_can_rewards));
end; $function$

REVOKE ALL ON FUNCTION public."ka_creator_set_manager_permissions_v2"(p_user_id uuid, p_can_dashboard boolean, p_can_content boolean, p_can_staff_management boolean, p_can_rewards boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_manager_permissions_v2(p_user_id uuid, p_can_dashboard boolean, p_can_content boolean, p_can_staff_management boolean, p_can_rewards boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_set_role(target_id uuid, new_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM public.ka_profiles
  WHERE id=auth.uid() AND role='creator' AND approved=true
 ) THEN
  RAISE EXCEPTION 'فقط Creator اجازه تغییر نقش دارد';
 END IF;

 IF new_role NOT IN ('student','teacher','admin') THEN
  RAISE EXCEPTION 'نقش انتخاب‌شده معتبر نیست';
 END IF;

 UPDATE public.ka_profiles
 SET role=new_role
 WHERE id=target_id
 AND approved=true
 AND rejected=false
 AND role<>'creator';

 IF NOT FOUND THEN
  RAISE EXCEPTION 'کاربر پیدا نشد یا امکان تغییر نقش ندارد';
 END IF;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_set_role"(target_id uuid, new_role text) FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_creator_set_user_role(target_id uuid, new_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare target_role text;
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id = auth.uid() and p.role::text = 'creator' and p.approved is true
  ) then
    raise exception 'فقط Creator اجازه تغییر نقش دارد.' using errcode = '42501';
  end if;
  if new_role is null or new_role not in ('student', 'teacher', 'admin') then
    raise exception 'این نقش قابل واگذاری نیست.';
  end if;
  if target_id = auth.uid() then
    raise exception 'تغییر نقش حساب مالک اصلی مجاز نیست.';
  end if;
  select p.role::text into target_role
  from public.ka_profiles p where p.id = target_id and p.approved is true;
  if target_role is null or target_role = 'creator' then
    raise exception 'حساب هدف پیدا نشد یا قابل تغییر نیست.';
  end if;
  execute format('update public.ka_profiles set role = %L where id = $1', new_role) using target_id;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_set_user_role"(target_id uuid, new_role text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_set_user_role(target_id uuid, new_role text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_student_activity_v1(p_from timestamp with time zone, p_to timestamp with time zone, p_student_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(activity_id bigint, student_id uuid, student_name text, page_path text, page_title text, section_title text, visited_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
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
$function$

REVOKE ALL ON FUNCTION public."ka_creator_student_activity_v1"(p_from timestamp with time zone, p_to timestamp with time zone, p_student_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_student_activity_v1(p_from timestamp with time zone, p_to timestamp with time zone, p_student_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_creator_support_snapshot(p_session_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_snapshot jsonb;
begin
  if not exists (
    select 1
    from public.ka_profiles creator_profile
    where creator_profile.id = (select auth.uid())
      and creator_profile.role = 'creator'
      and creator_profile.approved is true
  ) then
    raise exception 'فقط Creator تأییدشده اجازه مشاهده نمای پشتیبانی را دارد'
      using errcode = '42501';
  end if;

  select jsonb_build_object(
    'session_id', support.id,
    'creator_name', support.creator_name,
    'started_at', support.started_at,
    'user_id', target.id,
    'full_name', coalesce(nullif(target.full_name, ''), 'بدون نام'),
    'role', target.role,
    'approved', target.approved,
    'created_at', target.created_at,
    'current_page', presence.current_page,
    'last_seen', presence.last_seen
  )
  into v_snapshot
  from public.ka_support_sessions support
  join public.ka_profiles target on target.id = support.target_user_id
  left join public.ka_creator_presence presence on presence.user_id = target.id
  where support.id = p_session_id
    and support.creator_id = (select auth.uid())
    and support.status = 'active';

  if v_snapshot is null then
    raise exception 'جلسه فعال پیدا نشد یا به این حساب تعلق ندارد'
      using errcode = '42501';
  end if;

  insert into public.ka_creator_audit_logs
    (actor_id, action, target_type, target_id, details)
  values
    ((select auth.uid()), 'support_readonly_view_opened', 'support_session',
     p_session_id::text,
     jsonb_build_object('mode', 'read_only', 'private_content_loaded', false));

  return v_snapshot;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_creator_support_snapshot"(p_session_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_creator_support_snapshot(p_session_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_answers_valid_v1(p_exam_id uuid, p_answers jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_questions jsonb;
  v_key text;
  v_value jsonb;
  v_index integer;
  v_question jsonb;
  v_scalar text;
begin
  if jsonb_typeof(coalesce(p_answers, '{}'::jsonb)) <> 'object' then
    return false;
  end if;

  select e.questions into v_questions
  from public.ka_exams e where e.id = p_exam_id;

  if v_questions is null or jsonb_typeof(v_questions) <> 'array' then
    return false;
  end if;

  for v_key, v_value in
    select key, value from jsonb_each(coalesce(p_answers, '{}'::jsonb))
  loop
    if v_key !~ '^[0-9]+$' then return false; end if;
    v_index := v_key::integer;
    if v_index < 0 or v_index >= jsonb_array_length(v_questions) then return false; end if;
    v_question := v_questions -> v_index;

    if v_value = 'null'::jsonb then
      continue;
    end if;

    if v_question ->> 'type' = 'mcq' then
      if jsonb_typeof(v_value) not in ('string','number') then return false; end if;
      v_scalar := v_value #>> '{}';
      if v_scalar !~ '^[0-7]$' then return false; end if;
      if v_scalar::integer >= jsonb_array_length(v_question -> 'options') then return false; end if;
    elsif v_question ->> 'type' = 'written' then
      if jsonb_typeof(v_value) <> 'string' then return false; end if;
      if char_length(v_value #>> '{}') > 10000 then return false; end if;
    else
      return false;
    end if;
  end loop;

  return true;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_answers_valid_v1"(p_exam_id uuid, p_answers jsonb) FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_exam_autograde_mcq_v1()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  qs jsonb;
  keys jsonb;
  q jsonb;
  i integer := 0;
  total numeric := 0;
  earned numeric := 0;
  has_written boolean := false;
begin
  if tg_op = 'UPDATE' and old.status <> 'in_progress' then
    return new;
  end if;

  select e.questions, coalesce(k.answer_key, '{}'::jsonb)
  into qs, keys
  from public.ka_exams e
  left join public.ka_exam_answer_keys k on k.exam_id = e.id
  where e.id = new.exam_id;

  if qs is null then
    raise exception 'آزمون پیدا نشد.';
  end if;

  for q in select value from jsonb_array_elements(qs)
  loop
    total := total + coalesce((q->>'points')::numeric, 0);
    if q->>'type' = 'mcq' then
      if new.answers->>i::text is not null
         and new.answers->>i::text = keys->>i::text then
        earned := earned + coalesce((q->>'points')::numeric, 0);
      end if;
    elsif q->>'type' = 'written' then
      has_written := true;
    end if;
    i := i + 1;
  end loop;

  new.max_score := total;

  if new.status = 'in_progress' then
    new.score := 0;
    return new;
  end if;

  new.score := earned;
  if has_written then
    new.status := 'submitted';
    new.graded_at := null;
    new.feedback := 'سؤال‌های چهارگزینه‌ای تصحیح شدند؛ سؤال‌های تشریحی منتظر معلم هستند.';
  else
    new.status := 'graded';
    new.graded_at := now();
    new.feedback := 'تصحیح خودکار انجام شد.';
  end if;
  return new;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_autograde_mcq_v1"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_exam_grade_attempt_v1(target_attempt uuid, target_score numeric, target_evaluation text, target_feedback text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_exam_id uuid;
  v_max_score numeric;
  v_status text;
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id=(select auth.uid())
      and p.approved is true
      and p.role in ('teacher','admin','creator')
  ) then
    raise exception 'فقط معلم، مدیر یا سازنده تأییدشده اجازه تصحیح دارد.' using errcode='42501';
  end if;

  select a.exam_id,a.max_score,a.status
  into v_exam_id,v_max_score,v_status
  from public.ka_exam_attempts a
  join public.ka_exams e on e.id=a.exam_id
  where a.id=target_attempt and e.created_by=(select auth.uid())
  for update of a;

  if not found then raise exception 'پاسخ آزمون پیدا نشد یا متعلق به شما نیست.'; end if;
  if v_status not in ('submitted','graded') then raise exception 'این پاسخ هنوز آماده تصحیح نیست.'; end if;
  if target_score is null or target_score<0 or target_score>coalesce(v_max_score,0) then
    raise exception 'نمره باید بین صفر و حداکثر بارم باشد.';
  end if;
  if target_evaluation is not null and target_evaluation not in ('خیلی خوب','خوب','قابل قبول','نیاز به تلاش بیشتر') then
    raise exception 'ارزیابی انتخاب‌شده معتبر نیست.';
  end if;

  update public.ka_exam_attempts
  set score=target_score,status='graded',graded_at=now(),
      evaluation=target_evaluation,
      feedback=left(coalesce(target_feedback,''),2000)
  where id=target_attempt;

  return true;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_grade_attempt_v1"(target_attempt uuid, target_score numeric, target_evaluation text, target_feedback text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_exam_grade_attempt_v1(target_attempt uuid, target_score numeric, target_evaluation text, target_feedback text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_list_students_v1()
 RETURNS TABLE(student_id uuid, full_name text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id=(select auth.uid())
      and p.approved is true
      and p.role in ('teacher','admin','creator')
  ) then
    raise exception 'دسترسی کارکنان تأییدشده لازم است.' using errcode='42501';
  end if;

  return query
  select p.id,
    coalesce(nullif(btrim(p.full_name),''),nullif(btrim(u.raw_user_meta_data->>'full_name'),''),'دانش‌آموز')::text
  from public.ka_profiles p
  join auth.users u on u.id=p.id
  where p.approved is true and p.role='student'
  order by lower(coalesce(nullif(p.full_name,''),u.raw_user_meta_data->>'full_name','دانش‌آموز'));
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_list_students_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_exam_list_students_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_save_progress_v1(p_attempt_id uuid, p_answers jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_attempt public.ka_exam_attempts%rowtype;
begin
  select * into v_attempt
  from public.ka_exam_attempts a
  where a.id=p_attempt_id and a.student_id=(select auth.uid())
  for update;

  if not found or v_attempt.status <> 'in_progress' then
    raise exception 'تلاش فعال آزمون پیدا نشد.' using errcode='42501';
  end if;
  if v_attempt.expires_at <= now() then raise exception 'زمان آزمون پایان یافته است.'; end if;
  if not public.ka_exam_answers_valid_v1(v_attempt.exam_id,coalesce(p_answers,'{}'::jsonb)) then
    raise exception 'قالب پاسخ‌ها معتبر نیست.';
  end if;

  update public.ka_exam_attempts set answers=coalesce(p_answers,'{}'::jsonb)
  where id=p_attempt_id;
  return true;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_save_progress_v1"(p_attempt_id uuid, p_answers jsonb) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_exam_save_progress_v1(p_attempt_id uuid, p_answers jsonb) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_start_attempt_v1(p_exam_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_user uuid := (select auth.uid());
  v_exam public.ka_exams%rowtype;
  v_attempt public.ka_exam_attempts%rowtype;
  v_now timestamptz := now();
begin
  if v_user is null then raise exception 'ابتدا وارد حساب شو.' using errcode='42501'; end if;
  if not exists (
    select 1 from public.ka_profiles p
    where p.id=v_user and p.approved is true and p.role='student'
  ) then raise exception 'فقط دانش‌آموز تأییدشده می‌تواند در آزمون شرکت کند.' using errcode='42501'; end if;

  select * into v_exam from public.ka_exams e where e.id=p_exam_id for update;
  if not found then raise exception 'آزمون پیدا نشد.'; end if;

  update public.ka_exam_attempts a
  set status='submitted'
  where a.exam_id=p_exam_id and a.student_id=v_user
    and a.status='in_progress' and a.expires_at <= v_now;

  if v_exam.status <> 'published' then
    return jsonb_build_object('error','این آزمون اکنون منتشرشده نیست.');
  end if;
  if v_exam.starts_at is not null and v_exam.starts_at > v_now then
    return jsonb_build_object('error','زمان شروع آزمون هنوز نرسیده است.');
  end if;
  if v_exam.ends_at is not null and v_exam.ends_at < v_now then
    return jsonb_build_object('error','مهلت شرکت در آزمون پایان یافته است.');
  end if;
  if cardinality(v_exam.assignment_user_ids)>0 and not (v_user=any(v_exam.assignment_user_ids)) then
    return jsonb_build_object('error','این آزمون برای حساب شما اختصاص داده نشده است.');
  end if;

  select * into v_attempt
  from public.ka_exam_attempts a
  where a.exam_id=p_exam_id and a.student_id=v_user
    and a.status='in_progress' and a.expires_at>v_now
  order by a.started_at desc limit 1;

  if found then
    return jsonb_build_object('attempt_id',v_attempt.id,'attempt_no',v_attempt.attempt_no,
      'answers',v_attempt.answers,'started_at',v_attempt.started_at,'expires_at',v_attempt.expires_at,
      'resumed',true);
  end if;

  if (select count(*) from public.ka_exam_attempts a where a.exam_id=p_exam_id and a.student_id=v_user) >= v_exam.max_attempts then
    return jsonb_build_object('error','تعداد دفعات مجاز شرکت در این آزمون تمام شده است.');
  end if;

  insert into public.ka_exam_attempts(exam_id,student_id,answers,status,started_at,expires_at)
  values (
    p_exam_id,v_user,'{}'::jsonb,'in_progress',v_now,
    case when v_exam.ends_at is not null
      then least(v_now + make_interval(mins => v_exam.duration_minutes),v_exam.ends_at)
      else v_now + make_interval(mins => v_exam.duration_minutes)
    end
  )
  returning * into v_attempt;

  return jsonb_build_object('attempt_id',v_attempt.id,'attempt_no',v_attempt.attempt_no,
    'answers',v_attempt.answers,'started_at',v_attempt.started_at,'expires_at',v_attempt.expires_at,
    'resumed',false);
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_start_attempt_v1"(p_exam_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_exam_start_attempt_v1(p_exam_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_submit_attempt_v1(p_attempt_id uuid, p_answers jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_attempt public.ka_exam_attempts%rowtype;
  v_answers jsonb;
begin
  select * into v_attempt
  from public.ka_exam_attempts a
  where a.id=p_attempt_id and a.student_id=(select auth.uid())
  for update;

  if not found or v_attempt.status <> 'in_progress' then
    raise exception 'این تلاش قبلاً ثبت شده یا در دسترس نیست.' using errcode='42501';
  end if;

  -- Once the server deadline has passed, accept only the last server-saved answers.
  if v_attempt.expires_at <= now() then
    v_answers := coalesce(v_attempt.answers,'{}'::jsonb);
  else
    v_answers := coalesce(p_answers,v_attempt.answers,'{}'::jsonb);
  end if;

  if not public.ka_exam_answers_valid_v1(v_attempt.exam_id,v_answers) then
    raise exception 'قالب پاسخ‌ها معتبر نیست.';
  end if;

  update public.ka_exam_attempts
  set answers=v_answers,status='submitted'
  where id=p_attempt_id
  returning * into v_attempt;

  return jsonb_build_object('status',v_attempt.status,'score',v_attempt.score,
    'max_score',v_attempt.max_score,'feedback',v_attempt.feedback,
    'deadline_passed',v_attempt.expires_at <= now());
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_submit_attempt_v1"(p_attempt_id uuid, p_answers jsonb) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_exam_submit_attempt_v1(p_attempt_id uuid, p_answers jsonb) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_exam_validate_attempt_v1()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  exam_row public.ka_exams%rowtype;
  used_count integer;
begin
  select * into exam_row
  from public.ka_exams
  where id = new.exam_id
  for update;

  if not found or exam_row.status <> 'published' then
    raise exception 'این آزمون در دسترس نیست.';
  end if;

  if exam_row.starts_at is not null and exam_row.starts_at > now() then
    raise exception 'زمان شروع آزمون هنوز نرسیده است.';
  end if;

  if exam_row.ends_at is not null and exam_row.ends_at < now() then
    raise exception 'مهلت شرکت در آزمون پایان یافته است.';
  end if;

  if cardinality(exam_row.assignment_user_ids) > 0
     and not (new.student_id = any(exam_row.assignment_user_ids)) then
    raise exception 'این آزمون برای حساب شما اختصاص داده نشده است.';
  end if;

  select count(*) into used_count
  from public.ka_exam_attempts
  where exam_id = new.exam_id
    and student_id = new.student_id;

  if used_count >= exam_row.max_attempts then
    raise exception 'تعداد دفعات مجاز شرکت در این آزمون تمام شده است.';
  end if;

  new.attempt_no := used_count + 1;
  return new;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_exam_validate_attempt_v1"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_guard_help_ticket()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
 if tg_op='INSERT' then
  if new.status <> 'open' or new.staff_reply is not null or new.handled_by is not null then
   raise exception 'New requests must start open and cannot contain staff replies.';
  end if;
  return new;
 end if;
 if new.id is distinct from old.id
 or new.user_id is distinct from old.user_id
 or new.subject is distinct from old.subject
 or new.message is distinct from old.message
 or new.category is distinct from old.category
 or new.created_at is distinct from old.created_at then
  raise exception 'Ticket identity and original message are immutable.';
 end if;
 return new;
end; $function$

REVOKE ALL ON FUNCTION public."ka_guard_help_ticket"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_guard_help_ticket() TO PUBLIC;

CREATE OR REPLACE FUNCTION public.ka_guard_notification_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
 if new.id is distinct from old.id
 or new.recipient_id is distinct from old.recipient_id
 or new.sender_id is distinct from old.sender_id
 or new.sender_role is distinct from old.sender_role
 or new.category is distinct from old.category
 or new.title is distinct from old.title
 or new.body is distinct from old.body
 or new.link_url is distinct from old.link_url
 or new.created_at is distinct from old.created_at then
  raise exception 'Only read status can be changed.';
 end if;
 return new;
end; $function$

REVOKE ALL ON FUNCTION public."ka_guard_notification_update"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_guard_notification_update() TO PUBLIC;

CREATE OR REPLACE FUNCTION public.ka_guest_request_status(p_token uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT status
  FROM public.ka_guest_requests
  WHERE guest_token = p_token
  LIMIT 1;
$function$

REVOKE ALL ON FUNCTION public."ka_guest_request_status"(p_token uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_guest_request_status(p_token uuid) TO anon;
GRANT EXECUTE ON FUNCTION public.ka_guest_request_status(p_token uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
    INSERT INTO public.ka_profiles
        (id, full_name, email, role, approved)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
        COALESCE(NEW.email, ''),
        'student',
        FALSE
    );

    RETURN NEW;
END;
$function$

REVOKE ALL ON FUNCTION public."ka_handle_new_user"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    SELECT EXISTS (
        SELECT 1
        FROM public.ka_profiles
        WHERE id = (SELECT auth.uid())
          AND approved = TRUE
          AND role IN ('admin', 'creator')
    );
$function$

REVOKE ALL ON FUNCTION public."ka_is_admin"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_is_admin() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_is_approved()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    SELECT COALESCE(
        (SELECT approved
         FROM public.ka_profiles
         WHERE id = (SELECT auth.uid())),
        FALSE
    );
$function$

REVOKE ALL ON FUNCTION public."ka_is_approved"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_is_approved() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_is_approved_staff(p_user_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.ka_profiles target
    where target.id = p_user_id
      and target.approved = true
      and target.role in ('teacher','admin','creator')
      and exists (
        select 1 from public.ka_profiles caller
        where caller.id = (select auth.uid()) and caller.approved = true
      )
  );
$function$

REVOKE ALL ON FUNCTION public."ka_is_approved_staff"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_is_approved_staff(p_user_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_is_creator()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    SELECT EXISTS (
        SELECT 1
        FROM public.ka_profiles
        WHERE id = (SELECT auth.uid())
          AND approved = TRUE
          AND role = 'creator'
    );
$function$

REVOKE ALL ON FUNCTION public."ka_is_creator"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_is_creator() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_is_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    SELECT EXISTS (
        SELECT 1
        FROM public.ka_profiles
        WHERE id = (SELECT auth.uid())
          AND approved = TRUE
          AND role IN ('teacher', 'admin', 'creator')
    );
$function$

REVOKE ALL ON FUNCTION public."ka_is_staff"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_is_staff() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_log_student_activity(p_page_path text, p_page_title text, p_section_title text DEFAULT ''::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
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
$function$

REVOKE ALL ON FUNCTION public."ka_log_student_activity"(p_page_path text, p_page_title text, p_section_title text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_log_student_activity(p_page_path text, p_page_title text, p_section_title text) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_members_directory_v1()
 RETURNS TABLE(display_name text, username text, bio text, avatar_url text, role text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles viewer
    where viewer.id = auth.uid() and viewer.approved is true
  ) then
    raise exception 'فقط اعضای تأییدشده می‌توانند فهرست اعضا را ببینند.'
      using errcode = '42501';
  end if;

  return query
    select
      coalesce(nullif(cp.display_name, ''), nullif(u.raw_user_meta_data->>'full_name', ''), 'عضو آکادمی'),
      coalesce(cp.username, ''),
      coalesce(cp.bio, ''),
      cp.avatar_url,
      p.role::text
    from public.ka_profiles p
    join auth.users u on u.id = p.id
    left join public.ka_chat_profiles cp on cp.user_id = p.id
    where p.approved is true
    order by lower(coalesce(nullif(cp.display_name, ''), nullif(u.raw_user_meta_data->>'full_name', ''), 'عضو آکادمی'));
end;
$function$

REVOKE ALL ON FUNCTION public."ka_members_directory_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_members_directory_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_my_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    SELECT role
    FROM public.ka_profiles
    WHERE id = (SELECT auth.uid());
$function$

REVOKE ALL ON FUNCTION public."ka_my_role"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_my_role() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_on_auth_user_created()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  insert into public.ka_profiles (id, role, approved)
  values (new.id, 'student', false)
  on conflict (id) do nothing;
  return new;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_on_auth_user_created"() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.ka_public_health_check()
 RETURNS jsonb
 LANGUAGE sql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  select jsonb_build_object('ok', true, 'service', 'database', 'checked_at', clock_timestamp());
$function$

REVOKE ALL ON FUNCTION public."ka_public_health_check"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_public_health_check() TO anon;
GRANT EXECUTE ON FUNCTION public.ka_public_health_check() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_review_guest_request(p_request_id bigint, p_approve boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin if not exists (select 1 from public.ka_profiles p where p.id = auth.uid() and p.approved = true and p.role = 'teacher') then raise exception 'فقط معلم اجازه تأیید مهمان را دارد'; end if; update public.ka_guest_requests set status = case when p_approve then 'approved' else 'rejected' end, reviewed_by = auth.uid(), reviewed_at = now() where id = p_request_id and status = 'pending'; return found; end; $function$

REVOKE ALL ON FUNCTION public."ka_review_guest_request"(p_request_id bigint, p_approve boolean) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_review_guest_request(p_request_id bigint, p_approve boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_revoke_latest_effort_card(target_student uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  actor_role text;
  removed_id uuid;
  card_total integer;
  certificate_total integer;
  milestone integer;
BEGIN
  SELECT p.role::text INTO actor_role
  FROM public.ka_profiles p
  WHERE p.id = auth.uid()
    AND p.approved IS TRUE
    AND p.role::text IN ('teacher', 'admin');

  IF actor_role IS NULL THEN
    RAISE EXCEPTION 'فقط معلم یا مدیر تأییدشده می‌تواند کارت را پس بگیرد.';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext(target_student::text));

  DELETE FROM public.ka_effort_awards a
  WHERE a.id = (
    SELECT a2.id
    FROM public.ka_effort_awards a2
    WHERE a2.student_id = target_student
      AND a2.awarded_by = auth.uid()
      AND a2.awarder_role = actor_role
    ORDER BY a2.created_at DESC, a2.id DESC
    LIMIT 1
  )
  RETURNING id INTO removed_id;

  IF removed_id IS NULL THEN
    RAISE EXCEPTION 'کارت قابل پس‌گرفتن از طرف شما برای این دانش‌آموز پیدا نشد.';
  END IF;

  SELECT count(*)::integer INTO card_total
  FROM public.ka_effort_awards
  WHERE student_id = target_student
    AND awarder_role = actor_role;

  IF actor_role = 'teacher' THEN
    milestone := floor(card_total::numeric / 10)::integer;
  ELSE
    milestone := card_total;
  END IF;

  DELETE FROM public.ka_effort_certificates
  WHERE student_id = target_student
    AND source_role = actor_role
    AND milestone_number > milestone;

  SELECT count(*)::integer INTO certificate_total
  FROM public.ka_effort_certificates
  WHERE student_id = target_student;

  RETURN jsonb_build_object(
    'removed', true,
    'card_total', card_total,
    'certificate_total', certificate_total
  );
END;
$function$

REVOKE ALL ON FUNCTION public."ka_revoke_latest_effort_card"(target_student uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_revoke_latest_effort_card(target_student uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_staff_list_students()
 RETURNS TABLE(student_id uuid, full_name text, email text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.ka_profiles p
        WHERE p.id = auth.uid()
          AND p.approved IS TRUE
          AND p.role::text IN ('teacher', 'admin')
    ) THEN
        RAISE EXCEPTION 'دسترسی معلم یا مدیر تأییدشده لازم است.';
    END IF;

    RETURN QUERY
    SELECT
        p.id::uuid,
        COALESCE(u.raw_user_meta_data->>'full_name', '')::text,
        COALESCE(u.email::text, '')::text
    FROM public.ka_profiles p
    JOIN auth.users u ON u.id = p.id
    WHERE p.approved IS TRUE
      AND p.role::text = 'student'
    ORDER BY lower(
        COALESCE(u.raw_user_meta_data->>'full_name', u.email::text, '')
    );
END;
$function$

REVOKE ALL ON FUNCTION public."ka_staff_list_students"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_staff_list_students() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_student_exam_history_v1()
 RETURNS TABLE(id uuid, exam_id uuid, attempt_no integer, status text, score numeric, max_score numeric, evaluation text, submitted_at timestamp with time zone, exam_title text, score_policy text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id=(select auth.uid()) and p.approved is true and p.role='student'
  ) then
    raise exception 'فقط دانش‌آموز تأییدشده می‌تواند تاریخچه آزمون خود را ببیند.'
      using errcode='42501';
  end if;

  return query
  select a.id,a.exam_id,a.attempt_no,a.status,a.score,a.max_score,a.evaluation,
    a.submitted_at,e.title,e.score_policy
  from public.ka_exam_attempts a
  join public.ka_exams e on e.id=a.exam_id
  where a.student_id=(select auth.uid()) and a.status in ('submitted','graded')
  order by a.submitted_at desc;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_student_exam_history_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_student_exam_history_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_student_exam_history_v2()
 RETURNS TABLE(id uuid, exam_id uuid, attempt_no integer, status text, score numeric, max_score numeric, evaluation text, feedback text, submitted_at timestamp with time zone, exam_title text, score_policy text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not exists (
    select 1 from public.ka_profiles p
    where p.id=(select auth.uid()) and p.approved is true and p.role='student'
  ) then
    raise exception 'فقط دانش‌آموز تأییدشده می‌تواند تاریخچه آزمون خود را ببیند.'
      using errcode='42501';
  end if;

  return query
  select a.id,a.exam_id,a.attempt_no,a.status,a.score,a.max_score,
    a.evaluation,a.feedback,a.submitted_at,e.title,e.score_policy
  from public.ka_exam_attempts a
  join public.ka_exams e on e.id=a.exam_id
  where a.student_id=(select auth.uid()) and a.status in ('submitted','graded')
  order by a.submitted_at desc;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_student_exam_history_v2"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_student_exam_history_v2() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_student_leaderboard_v1()
 RETURNS TABLE(display_alias text, points bigint, rank_no bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
 if auth.uid() is null or not exists(select 1 from public.ka_profiles p where p.id=auth.uid() and p.approved is true and p.role='student') then
  raise exception 'Approved student access required.';
 end if;
 return query
 with scores as (
  select o.user_id,o.display_alias,
   (coalesce(c.n,0)*10 + coalesce(a.n,0)*15 + coalesce(k.n,0)*20)::bigint as pts
  from public.ka_leaderboard_optins o
  join public.ka_profiles p on p.id=o.user_id and p.approved is true and p.role='student'
  left join (select student_id,count(*) n from public.ka_effort_cards group by student_id) c on c.student_id=o.user_id
  left join (select student_id,count(*) n from public.ka_effort_awards group by student_id) a on a.student_id=o.user_id
  left join (select student_id,count(*) n from public.ka_certificates group by student_id) k on k.student_id=o.user_id
  where o.enabled is true
 )
 select s.display_alias,s.pts,row_number() over(order by s.pts desc,s.display_alias)::bigint
 from scores s order by s.pts desc,s.display_alias limit 50;
end; $function$

REVOKE ALL ON FUNCTION public."ka_student_leaderboard_v1"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_student_leaderboard_v1() TO authenticated;

CREATE OR REPLACE FUNCTION public.ka_tutor_consume_rate_limit()
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  current_uid uuid;
  current_count integer;
begin
  current_uid := auth.uid();

  if current_uid is null then
    return false;
  end if;

  insert into public.ka_tutor_rate_limits
    (user_id, window_started_at, request_count)
  values
    (current_uid, now(), 1)
  on conflict (user_id) do update
  set
    window_started_at = case
      when public.ka_tutor_rate_limits.window_started_at
           <= now() - interval '1 hour'
      then now()
      else public.ka_tutor_rate_limits.window_started_at
    end,
    request_count = case
      when public.ka_tutor_rate_limits.window_started_at
           <= now() - interval '1 hour'
      then 1
      else public.ka_tutor_rate_limits.request_count + 1
    end
  returning request_count into current_count;

  return current_count <= 40;
end;
$function$

REVOKE ALL ON FUNCTION public."ka_tutor_consume_rate_limit"() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ka_tutor_consume_rate_limit() TO authenticated;

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$

REVOKE ALL ON FUNCTION public."rls_auto_enable"() FROM PUBLIC, anon, authenticated, service_role;


SET check_function_bodies = on;

-- 3. Public triggers
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_chat_group_members FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_chat_groups FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_creator_announcements FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_creator_feature_flags FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_effort_certificate_trigger AFTER INSERT ON ka_effort_cards FOR EACH ROW EXECUTE FUNCTION ka_award_certificate();
CREATE TRIGGER ka_exam_autograde_mcq_before_insert BEFORE INSERT OR UPDATE OF answers, status ON ka_exam_attempts FOR EACH ROW EXECUTE FUNCTION ka_exam_autograde_mcq_v1();
CREATE TRIGGER ka_exam_validate_attempt_before_insert BEFORE INSERT ON ka_exam_attempts FOR EACH ROW EXECUTE FUNCTION ka_exam_validate_attempt_v1();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_exams FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_help_tickets_guard BEFORE INSERT OR UPDATE ON ka_help_tickets FOR EACH ROW EXECUTE FUNCTION ka_guard_help_ticket();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_lessons FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_notifications_guard_update BEFORE UPDATE ON ka_notifications FOR EACH ROW EXECUTE FUNCTION ka_guard_notification_update();
CREATE TRIGGER ka_chat_cleanup_deleted_academy_user AFTER DELETE ON ka_profiles FOR EACH ROW EXECUTE FUNCTION ka_chat_cleanup_deleted_academy_user();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_profiles FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();
CREATE TRIGGER ka_creator_audit_trigger AFTER INSERT OR DELETE OR UPDATE ON ka_subjects FOR EACH ROW EXECUTE FUNCTION ka_creator_audit_row_change();

-- 4. RLS enablement
ALTER TABLE public.ka_academy_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_chat_group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_chat_group_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_chat_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_chat_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_agenda ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_breakout_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_breakout_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_mic_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_quiz_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_quiz_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_signals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_class_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_emergency_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_feature_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_manager_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_presence ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_creator_system_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_effort_awards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_effort_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_effort_certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_exam_answer_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_exam_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_guest_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_help_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_leaderboard_optins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_student_activity ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_support_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_teacher_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_tutor_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_tutor_memory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ka_tutor_rate_limits ENABLE ROW LEVEL SECURITY;

-- 5. RLS policies in public and storage
CREATE POLICY "ka_files_delete" ON public.ka_academy_files AS permissive FOR DELETE TO authenticated USING ((ka_is_admin() OR (ka_is_staff() AND (uploaded_by = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "ka_files_insert" ON public.ka_academy_files AS permissive FOR INSERT TO authenticated WITH CHECK ((ka_is_staff() AND (uploaded_by = ( SELECT auth.uid() AS uid))));
CREATE POLICY "ka_files_read" ON public.ka_academy_files AS permissive FOR SELECT TO authenticated USING (ka_is_approved());
CREATE POLICY "ka_certificates_read" ON public.ka_certificates AS permissive FOR SELECT TO authenticated USING (((student_id = ( SELECT auth.uid() AS uid)) OR ka_is_staff()));
CREATE POLICY "group owner adds members" ON public.ka_chat_group_members AS permissive FOR INSERT TO authenticated WITH CHECK ((ka_chat_is_owner(group_id) AND ka_chat_is_approved_user(user_id)));
CREATE POLICY "group owner removes members" ON public.ka_chat_group_members AS permissive FOR DELETE TO authenticated USING ((ka_chat_is_owner(group_id) OR ((user_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(( SELECT auth.uid() AS uid)))));
CREATE POLICY "members see group membership" ON public.ka_chat_group_members AS permissive FOR SELECT TO authenticated USING (ka_chat_is_member(group_id));
CREATE POLICY "members read group messages" ON public.ka_chat_group_messages AS permissive FOR SELECT TO authenticated USING (ka_chat_is_member(group_id));
CREATE POLICY "members send group messages" ON public.ka_chat_group_messages AS permissive FOR INSERT TO authenticated WITH CHECK (((sender_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_member(group_id)));
CREATE POLICY "senders delete own group messages" ON public.ka_chat_group_messages AS permissive FOR DELETE TO authenticated USING (((sender_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_member(group_id)));
CREATE POLICY "approved users create groups" ON public.ka_chat_groups AS permissive FOR INSERT TO authenticated WITH CHECK (((created_by = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(( SELECT auth.uid() AS uid))));
CREATE POLICY "members view groups" ON public.ka_chat_groups AS permissive FOR SELECT TO authenticated USING (ka_chat_is_member(id));
CREATE POLICY "owner updates group" ON public.ka_chat_groups AS permissive FOR UPDATE TO authenticated USING (ka_chat_is_owner(id)) WITH CHECK (((created_by = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(( SELECT auth.uid() AS uid))));
CREATE POLICY "owners delete own groups" ON public.ka_chat_groups AS permissive FOR DELETE TO authenticated USING (ka_chat_is_owner(id));
CREATE POLICY "participants read direct messages" ON public.ka_chat_messages AS permissive FOR SELECT TO authenticated USING ((ka_chat_is_approved_user(( SELECT auth.uid() AS uid)) AND (((sender_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(recipient_id)) OR ((recipient_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(sender_id)))));
CREATE POLICY "send direct messages as self" ON public.ka_chat_messages AS permissive FOR INSERT TO authenticated WITH CHECK (((sender_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(recipient_id)));
CREATE POLICY "senders delete own direct messages" ON public.ka_chat_messages AS permissive FOR DELETE TO authenticated USING (((sender_id = ( SELECT auth.uid() AS uid)) AND ka_chat_is_approved_user(( SELECT auth.uid() AS uid))));
CREATE POLICY "chat profiles visible to signed users" ON public.ka_chat_profiles AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "chat_profile_own_del" ON public.ka_chat_profiles AS permissive FOR DELETE TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "chat_profile_own_ins" ON public.ka_chat_profiles AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "chat_profile_own_upd" ON public.ka_chat_profiles AS permissive FOR UPDATE TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "approved read agenda" ON public.ka_class_agenda AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "class_agenda_staff_del" ON public.ka_class_agenda AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_agenda_staff_ins" ON public.ka_class_agenda AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_agenda_staff_upd" ON public.ka_class_agenda AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "insert own attendance" ON public.ka_class_attendance AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "read own or staff attendance" ON public.ka_class_attendance AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "update own or staff attendance" ON public.ka_class_attendance AS permissive FOR UPDATE TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "breakout_members_staff_del" ON public.ka_class_breakout_members AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "breakout_members_staff_ins" ON public.ka_class_breakout_members AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "breakout_members_staff_upd" ON public.ka_class_breakout_members AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "read own or staff breakout members" ON public.ka_class_breakout_members AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "approved read assigned breakout rooms" ON public.ka_class_breakout_rooms AS permissive FOR SELECT TO authenticated USING (((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))) AND ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))) OR (EXISTS ( SELECT 1
   FROM ka_class_breakout_members m
  WHERE ((m.room_id = ka_class_breakout_rooms.id) AND (m.user_id = ( SELECT auth.uid() AS uid))))))));
CREATE POLICY "breakout_rooms_staff_del" ON public.ka_class_breakout_rooms AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "breakout_rooms_staff_ins" ON public.ka_class_breakout_rooms AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "breakout_rooms_staff_upd" ON public.ka_class_breakout_rooms AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "insert own feedback" ON public.ka_class_feedback AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "read own or staff feedback" ON public.ka_class_feedback AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "class mic permission read own or teacher" ON public.ka_class_mic_permissions AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'teacher'::text) AND (p.approved IS TRUE))))));
CREATE POLICY "teachers create class mic permissions" ON public.ka_class_mic_permissions AS permissive FOR INSERT TO authenticated WITH CHECK (((updated_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'teacher'::text) AND (p.approved = true)))) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ka_class_mic_permissions.user_id) AND (p.role = 'student'::text) AND (p.approved = true))))));
CREATE POLICY "teachers update class mic permissions" ON public.ka_class_mic_permissions AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'teacher'::text) AND (p.approved = true))))) WITH CHECK (((updated_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'teacher'::text) AND (p.approved = true)))) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ka_class_mic_permissions.user_id) AND (p.role = 'student'::text) AND (p.approved = true))))));
CREATE POLICY "approved read questions" ON public.ka_class_questions AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "insert own questions" ON public.ka_class_questions AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "staff answer questions" ON public.ka_class_questions AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "staff manage quiz keys" ON public.ka_class_quiz_keys AS permissive FOR ALL TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "insert own quiz response" ON public.ka_class_quiz_responses AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true))))));
CREATE POLICY "read own or staff quiz responses" ON public.ka_class_quiz_responses AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "approved read class quizzes" ON public.ka_class_quizzes AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "class_quizzes_staff_del" ON public.ka_class_quizzes AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_quizzes_staff_ins" ON public.ka_class_quizzes AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_quizzes_staff_upd" ON public.ka_class_quizzes AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "approved read schedules" ON public.ka_class_schedules AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "class_schedules_staff_del" ON public.ka_class_schedules AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_schedules_staff_ins" ON public.ka_class_schedules AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_schedules_staff_upd" ON public.ka_class_schedules AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "approved read class sessions" ON public.ka_class_sessions AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "class_sessions_staff_del" ON public.ka_class_sessions AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_sessions_staff_ins" ON public.ka_class_sessions AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_sessions_staff_upd" ON public.ka_class_sessions AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "approved users can read class signals" ON public.ka_class_signals AS permissive FOR SELECT TO authenticated USING (((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))) AND (room_code = 'KNIGHT-CLASS'::text)));
CREATE POLICY "approved users can send class signals" ON public.ka_class_signals AS permissive FOR INSERT TO authenticated WITH CHECK (((sender_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))) AND ((target_id IS NULL) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ka_class_signals.target_id) AND (p.approved = true)))))));
CREATE POLICY "users can delete their own class signals" ON public.ka_class_signals AS permissive FOR DELETE TO authenticated USING ((sender_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "approved read class tasks" ON public.ka_class_tasks AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "class_tasks_staff_del" ON public.ka_class_tasks AS permissive FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_tasks_staff_ins" ON public.ka_class_tasks AS permissive FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "class_tasks_staff_upd" ON public.ka_class_tasks AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "ka_creator_announcements_global_read" ON public.ka_creator_announcements AS permissive FOR SELECT TO anon USING (((active = true) AND (EXISTS ( SELECT 1
   FROM ka_creator_system_settings s
  WHERE ((s.id = true) AND (s.announcements_global_visible = true))))));
CREATE POLICY "ka_creator_announcements_read" ON public.ka_creator_announcements AS permissive FOR SELECT TO authenticated USING (((active = true) AND ((EXISTS ( SELECT 1
   FROM ka_creator_system_settings s
  WHERE ((s.id = true) AND (s.announcements_global_visible = true)))) OR (EXISTS ( SELECT 1
   FROM (ka_profiles p
     CROSS JOIN ka_creator_system_settings s)
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (s.id = true) AND ((p.role = 'creator'::text) OR ((p.role = 'admin'::text) AND (s.announcements_show_admin = true)) OR ((p.role = 'teacher'::text) AND (s.announcements_show_teacher = true)) OR ((p.role = 'student'::text) AND (s.announcements_show_student = true)))))))));
CREATE POLICY "ka_creator_feature_flags_read" ON public.ka_creator_feature_flags AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true)))));
CREATE POLICY "ka_creator_presence_self_insert" ON public.ka_creator_presence AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_creator_presence_self_read" ON public.ka_creator_presence AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_creator_presence_self_update" ON public.ka_creator_presence AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_creator_system_settings_public_read" ON public.ka_creator_system_settings AS permissive FOR SELECT TO anon USING (true);
CREATE POLICY "ka_creator_system_settings_read" ON public.ka_creator_system_settings AS permissive FOR SELECT TO authenticated USING (true);
CREATE POLICY "ka_effort_awards_read" ON public.ka_effort_awards AS permissive FOR SELECT TO authenticated USING (((student_id = ( SELECT auth.uid() AS uid)) OR (awarded_by = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text])))))));
CREATE POLICY "ka_cards_insert" ON public.ka_effort_cards AS permissive FOR INSERT TO authenticated WITH CHECK ((ka_is_staff() AND (teacher_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ka_effort_cards.student_id) AND (p.role = 'student'::text) AND (p.approved = true))))));
CREATE POLICY "ka_cards_read" ON public.ka_effort_cards AS permissive FOR SELECT TO authenticated USING (((student_id = ( SELECT auth.uid() AS uid)) OR ka_is_staff()));
CREATE POLICY "ka_effort_certificates_read" ON public.ka_effort_certificates AS permissive FOR SELECT TO authenticated USING (((student_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text])))))));
CREATE POLICY "exam owners manage answer keys" ON public.ka_exam_answer_keys AS permissive FOR ALL TO authenticated USING ((EXISTS ( SELECT 1
   FROM (ka_exams e
     JOIN ka_profiles p ON ((p.id = ( SELECT auth.uid() AS uid))))
  WHERE ((e.id = ka_exam_answer_keys.exam_id) AND (e.created_by = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM (ka_exams e
     JOIN ka_profiles p ON ((p.id = ( SELECT auth.uid() AS uid))))
  WHERE ((e.id = ka_exam_answer_keys.exam_id) AND (e.created_by = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))));
CREATE POLICY "exam attempts read own or authorized staff" ON public.ka_exam_attempts AS permissive FOR SELECT TO authenticated USING (((student_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM (ka_exams e
     JOIN ka_profiles p ON ((p.id = ( SELECT auth.uid() AS uid))))
  WHERE ((e.id = ka_exam_attempts.exam_id) AND (e.created_by = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "students submit attempts" ON public.ka_exam_attempts AS permissive FOR INSERT TO authenticated WITH CHECK (((student_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = 'student'::text)))) AND (EXISTS ( SELECT 1
   FROM ka_exams e
  WHERE ((e.id = ka_exam_attempts.exam_id) AND (e.status = 'published'::text) AND ((e.starts_at IS NULL) OR (e.starts_at <= now())) AND ((e.ends_at IS NULL) OR (e.ends_at >= now())) AND ((cardinality(e.assignment_user_ids) = 0) OR (( SELECT auth.uid() AS uid) = ANY (e.assignment_user_ids))))))));
CREATE POLICY "exams owner delete" ON public.ka_exams AS permissive FOR DELETE TO authenticated USING (((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "exams owner insert" ON public.ka_exams AS permissive FOR INSERT TO authenticated WITH CHECK (((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "exams owner update" ON public.ka_exams AS permissive FOR UPDATE TO authenticated USING (((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))))))) WITH CHECK (((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))));
CREATE POLICY "exams read own or published assigned" ON public.ka_exams AS permissive FOR SELECT TO authenticated USING ((((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])))))) OR ((status = 'published'::text) AND ((cardinality(assignment_user_ids) = 0) OR (( SELECT auth.uid() AS uid) = ANY (assignment_user_ids))) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = 'student'::text)))))));
CREATE POLICY "anyone can request guest access" ON public.ka_guest_requests AS permissive FOR INSERT TO anon, authenticated WITH CHECK (((status = 'pending'::text) AND (room_code = 'KNIGHT-CLASS'::text) AND ((char_length(btrim(display_name)) >= 2) AND (char_length(btrim(display_name)) <= 40)) AND (reviewed_by IS NULL) AND (reviewed_at IS NULL)));
CREATE POLICY "teachers can view guest requests" ON public.ka_guest_requests AS permissive FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved = true) AND (p.role = 'teacher'::text)))));
CREATE POLICY "ka_help_tickets_insert_own" ON public.ka_help_tickets AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (status = 'open'::text) AND (staff_reply IS NULL) AND (handled_by IS NULL) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE))))));
CREATE POLICY "ka_help_tickets_read" ON public.ka_help_tickets AS permissive FOR SELECT TO authenticated USING (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['admin'::text, 'creator'::text, 'teacher'::text])))))));
CREATE POLICY "ka_help_tickets_staff_update" ON public.ka_help_tickets AS permissive FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['admin'::text, 'creator'::text, 'teacher'::text])))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['admin'::text, 'creator'::text, 'teacher'::text]))))));
CREATE POLICY "ka_leaderboard_optins_insert_own" ON public.ka_leaderboard_optins AS permissive FOR INSERT TO authenticated WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = 'student'::text))))));
CREATE POLICY "ka_leaderboard_optins_own" ON public.ka_leaderboard_optins AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_leaderboard_optins_update_own" ON public.ka_leaderboard_optins AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_lessons_delete" ON public.ka_lessons AS permissive FOR DELETE TO authenticated USING ((ka_is_admin() OR (ka_is_staff() AND (created_by = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "ka_lessons_insert" ON public.ka_lessons AS permissive FOR INSERT TO authenticated WITH CHECK ((ka_is_staff() AND (created_by = ( SELECT auth.uid() AS uid))));
CREATE POLICY "ka_lessons_read" ON public.ka_lessons AS permissive FOR SELECT TO authenticated USING (ka_is_approved());
CREATE POLICY "ka_lessons_update" ON public.ka_lessons AS permissive FOR UPDATE TO authenticated USING ((ka_is_admin() OR (ka_is_staff() AND (created_by = ( SELECT auth.uid() AS uid))))) WITH CHECK ((ka_is_admin() OR (ka_is_staff() AND (created_by = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "ka_notifications_read_own" ON public.ka_notifications AS permissive FOR SELECT TO authenticated USING ((recipient_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_notifications_staff_send" ON public.ka_notifications AS permissive FOR INSERT TO authenticated WITH CHECK (((sender_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM (ka_profiles s
     JOIN ka_profiles r ON ((r.id = ka_notifications.recipient_id)))
  WHERE ((s.id = ( SELECT auth.uid() AS uid)) AND (s.approved IS TRUE) AND (s.role = ka_notifications.sender_role) AND (s.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text])) AND (r.approved IS TRUE) AND ((s.role = ANY (ARRAY['admin'::text, 'creator'::text])) OR (r.role = 'student'::text)))))));
CREATE POLICY "ka_notifications_update_own" ON public.ka_notifications AS permissive FOR UPDATE TO authenticated USING ((recipient_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((recipient_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "ka_admin_update_profiles" ON public.ka_profiles AS permissive FOR UPDATE TO authenticated USING ((ka_is_admin() AND (role <> 'creator'::text))) WITH CHECK ((ka_is_admin() AND (role <> 'creator'::text)));
CREATE POLICY "ka_profiles_read" ON public.ka_profiles AS permissive FOR SELECT TO authenticated USING (((id = ( SELECT auth.uid() AS uid)) OR ka_is_admin() OR (ka_is_staff() AND (role = 'student'::text))));
CREATE POLICY "ka_subjects_read" ON public.ka_subjects AS permissive FOR SELECT TO authenticated USING (ka_is_approved());
CREATE POLICY "subjects_admin_del" ON public.ka_subjects AS permissive FOR DELETE TO authenticated USING (ka_is_admin());
CREATE POLICY "subjects_admin_ins" ON public.ka_subjects AS permissive FOR INSERT TO authenticated WITH CHECK (ka_is_admin());
CREATE POLICY "subjects_admin_upd" ON public.ka_subjects AS permissive FOR UPDATE TO authenticated USING (ka_is_admin()) WITH CHECK (ka_is_admin());
CREATE POLICY "ka_support_sessions_creator_insert" ON public.ka_support_sessions AS permissive FOR INSERT TO authenticated WITH CHECK (((creator_id = ( SELECT auth.uid() AS uid)) AND (target_user_id <> ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'creator'::text) AND (p.approved = true))))));
CREATE POLICY "ka_support_sessions_creator_update" ON public.ka_support_sessions AS permissive FOR UPDATE TO authenticated USING (((creator_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'creator'::text) AND (p.approved = true)))))) WITH CHECK (((creator_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'creator'::text) AND (p.approved = true))))));
CREATE POLICY "ka_support_sessions_read_participants" ON public.ka_support_sessions AS permissive FOR SELECT TO authenticated USING (((target_user_id = ( SELECT auth.uid() AS uid)) OR ((creator_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM ka_profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'creator'::text) AND (p.approved = true)))))));
CREATE POLICY "students and teachers read teacher messages" ON public.ka_teacher_messages AS permissive FOR SELECT TO authenticated USING ((((student_id = ( SELECT auth.uid() AS uid)) AND ka_chat_user_has_role(( SELECT auth.uid() AS uid), 'student'::text)) OR ka_chat_user_has_role(( SELECT auth.uid() AS uid), 'teacher'::text)));
CREATE POLICY "students and teachers send teacher messages" ON public.ka_teacher_messages AS permissive FOR INSERT TO authenticated WITH CHECK (((sender_id = ( SELECT auth.uid() AS uid)) AND (((sender_role = 'student'::text) AND (student_id = ( SELECT auth.uid() AS uid)) AND ka_chat_user_has_role(( SELECT auth.uid() AS uid), 'student'::text)) OR ((sender_role = 'teacher'::text) AND ka_chat_user_has_role(( SELECT auth.uid() AS uid), 'teacher'::text) AND ka_chat_user_has_role(student_id, 'student'::text)))));
CREATE POLICY "students delete own tutor history" ON public.ka_tutor_history AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "students read own tutor history" ON public.ka_tutor_history AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "students save own tutor history" ON public.ka_tutor_history AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "students manage own tutor memory" ON public.ka_tutor_memory AS permissive FOR ALL TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "chat avatars are publicly readable" ON storage.objects AS permissive FOR SELECT TO PUBLIC USING ((bucket_id = 'ka-avatars'::text));
CREATE POLICY "exam owners and assigned students read exam files" ON storage.objects AS permissive FOR SELECT TO authenticated USING (((bucket_id = 'ka-exam-files'::text) AND (EXISTS ( SELECT 1
   FROM (ka_exams e
     JOIN ka_profiles p ON ((p.id = ( SELECT auth.uid() AS uid))))
  WHERE (((e.id)::text = (storage.foldername(objects.name))[1]) AND (((e.created_by = ( SELECT auth.uid() AS uid)) AND (p.approved IS TRUE) AND (p.role = ANY (ARRAY['teacher'::text, 'admin'::text, 'creator'::text]))) OR ((e.status = 'published'::text) AND ((cardinality(e.assignment_user_ids) = 0) OR (( SELECT auth.uid() AS uid) = ANY (e.assignment_user_ids))) AND (p.approved IS TRUE) AND (p.role = 'student'::text))))))));
CREATE POLICY "exam owners delete exam files" ON storage.objects AS permissive FOR DELETE TO authenticated USING (((bucket_id = 'ka-exam-files'::text) AND (EXISTS ( SELECT 1
   FROM ka_exams e
  WHERE (((e.id)::text = (storage.foldername(objects.name))[1]) AND (e.created_by = auth.uid()))))));
CREATE POLICY "exam owners upload exam files" ON storage.objects AS permissive FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'ka-exam-files'::text) AND (EXISTS ( SELECT 1
   FROM ka_exams e
  WHERE (((e.id)::text = (storage.foldername(objects.name))[1]) AND (e.created_by = auth.uid()))))));
CREATE POLICY "ka_storage_delete" ON storage.objects AS permissive FOR DELETE TO authenticated USING (((bucket_id = 'academy-files'::text) AND (ka_is_admin() OR (ka_is_staff() AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)))));
CREATE POLICY "ka_storage_read" ON storage.objects AS permissive FOR SELECT TO authenticated USING (((bucket_id = 'academy-files'::text) AND ka_is_approved()));
CREATE POLICY "ka_storage_upload" ON storage.objects AS permissive FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'academy-files'::text) AND ka_is_staff() AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
CREATE POLICY "users update own chat avatar" ON storage.objects AS permissive FOR UPDATE TO authenticated USING (((bucket_id = 'ka-avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))) WITH CHECK (((bucket_id = 'ka-avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "users upload own chat avatar" ON storage.objects AS permissive FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'ka-avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));

-- 6. Table privileges
REVOKE ALL ON TABLE public.ka_academy_files FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_academy_files TO anon;
GRANT REFERENCES ON TABLE public.ka_academy_files TO anon;
GRANT TRIGGER ON TABLE public.ka_academy_files TO anon;
GRANT TRUNCATE ON TABLE public.ka_academy_files TO anon;
GRANT DELETE ON TABLE public.ka_academy_files TO authenticated;
GRANT INSERT ON TABLE public.ka_academy_files TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_academy_files TO authenticated;
GRANT REFERENCES ON TABLE public.ka_academy_files TO authenticated;
GRANT SELECT ON TABLE public.ka_academy_files TO authenticated;
GRANT TRIGGER ON TABLE public.ka_academy_files TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_academy_files TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_academy_files TO service_role;
GRANT REFERENCES ON TABLE public.ka_academy_files TO service_role;
GRANT TRIGGER ON TABLE public.ka_academy_files TO service_role;
GRANT TRUNCATE ON TABLE public.ka_academy_files TO service_role;
REVOKE ALL ON TABLE public.ka_certificates FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_certificates TO anon;
GRANT REFERENCES ON TABLE public.ka_certificates TO anon;
GRANT TRIGGER ON TABLE public.ka_certificates TO anon;
GRANT TRUNCATE ON TABLE public.ka_certificates TO anon;
GRANT MAINTAIN ON TABLE public.ka_certificates TO authenticated;
GRANT REFERENCES ON TABLE public.ka_certificates TO authenticated;
GRANT TRIGGER ON TABLE public.ka_certificates TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_certificates TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_certificates TO service_role;
GRANT REFERENCES ON TABLE public.ka_certificates TO service_role;
GRANT TRIGGER ON TABLE public.ka_certificates TO service_role;
GRANT TRUNCATE ON TABLE public.ka_certificates TO service_role;
REVOKE ALL ON TABLE public.ka_chat_group_members FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_chat_group_members TO anon;
GRANT REFERENCES ON TABLE public.ka_chat_group_members TO anon;
GRANT TRIGGER ON TABLE public.ka_chat_group_members TO anon;
GRANT TRUNCATE ON TABLE public.ka_chat_group_members TO anon;
GRANT DELETE ON TABLE public.ka_chat_group_members TO authenticated;
GRANT INSERT ON TABLE public.ka_chat_group_members TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_group_members TO authenticated;
GRANT REFERENCES ON TABLE public.ka_chat_group_members TO authenticated;
GRANT SELECT ON TABLE public.ka_chat_group_members TO authenticated;
GRANT TRIGGER ON TABLE public.ka_chat_group_members TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_chat_group_members TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_group_members TO service_role;
GRANT REFERENCES ON TABLE public.ka_chat_group_members TO service_role;
GRANT TRIGGER ON TABLE public.ka_chat_group_members TO service_role;
GRANT TRUNCATE ON TABLE public.ka_chat_group_members TO service_role;
REVOKE ALL ON TABLE public.ka_chat_group_messages FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_chat_group_messages TO anon;
GRANT REFERENCES ON TABLE public.ka_chat_group_messages TO anon;
GRANT TRIGGER ON TABLE public.ka_chat_group_messages TO anon;
GRANT TRUNCATE ON TABLE public.ka_chat_group_messages TO anon;
GRANT DELETE ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT INSERT ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT REFERENCES ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT SELECT ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT TRIGGER ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_chat_group_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_group_messages TO service_role;
GRANT REFERENCES ON TABLE public.ka_chat_group_messages TO service_role;
GRANT TRIGGER ON TABLE public.ka_chat_group_messages TO service_role;
GRANT TRUNCATE ON TABLE public.ka_chat_group_messages TO service_role;
REVOKE ALL ON TABLE public.ka_chat_groups FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_chat_groups TO anon;
GRANT REFERENCES ON TABLE public.ka_chat_groups TO anon;
GRANT TRIGGER ON TABLE public.ka_chat_groups TO anon;
GRANT TRUNCATE ON TABLE public.ka_chat_groups TO anon;
GRANT DELETE ON TABLE public.ka_chat_groups TO authenticated;
GRANT INSERT ON TABLE public.ka_chat_groups TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_groups TO authenticated;
GRANT REFERENCES ON TABLE public.ka_chat_groups TO authenticated;
GRANT SELECT ON TABLE public.ka_chat_groups TO authenticated;
GRANT TRIGGER ON TABLE public.ka_chat_groups TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_chat_groups TO authenticated;
GRANT UPDATE ON TABLE public.ka_chat_groups TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_groups TO service_role;
GRANT REFERENCES ON TABLE public.ka_chat_groups TO service_role;
GRANT TRIGGER ON TABLE public.ka_chat_groups TO service_role;
GRANT TRUNCATE ON TABLE public.ka_chat_groups TO service_role;
REVOKE ALL ON TABLE public.ka_chat_messages FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_chat_messages TO anon;
GRANT REFERENCES ON TABLE public.ka_chat_messages TO anon;
GRANT TRIGGER ON TABLE public.ka_chat_messages TO anon;
GRANT TRUNCATE ON TABLE public.ka_chat_messages TO anon;
GRANT DELETE ON TABLE public.ka_chat_messages TO authenticated;
GRANT INSERT ON TABLE public.ka_chat_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_messages TO authenticated;
GRANT REFERENCES ON TABLE public.ka_chat_messages TO authenticated;
GRANT SELECT ON TABLE public.ka_chat_messages TO authenticated;
GRANT TRIGGER ON TABLE public.ka_chat_messages TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_chat_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_messages TO service_role;
GRANT REFERENCES ON TABLE public.ka_chat_messages TO service_role;
GRANT TRIGGER ON TABLE public.ka_chat_messages TO service_role;
GRANT TRUNCATE ON TABLE public.ka_chat_messages TO service_role;
REVOKE ALL ON TABLE public.ka_chat_profiles FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_chat_profiles TO anon;
GRANT REFERENCES ON TABLE public.ka_chat_profiles TO anon;
GRANT TRIGGER ON TABLE public.ka_chat_profiles TO anon;
GRANT TRUNCATE ON TABLE public.ka_chat_profiles TO anon;
GRANT INSERT ON TABLE public.ka_chat_profiles TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_profiles TO authenticated;
GRANT REFERENCES ON TABLE public.ka_chat_profiles TO authenticated;
GRANT SELECT ON TABLE public.ka_chat_profiles TO authenticated;
GRANT TRIGGER ON TABLE public.ka_chat_profiles TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_chat_profiles TO authenticated;
GRANT UPDATE ON TABLE public.ka_chat_profiles TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_chat_profiles TO service_role;
GRANT REFERENCES ON TABLE public.ka_chat_profiles TO service_role;
GRANT TRIGGER ON TABLE public.ka_chat_profiles TO service_role;
GRANT TRUNCATE ON TABLE public.ka_chat_profiles TO service_role;
REVOKE ALL ON TABLE public.ka_class_agenda FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_agenda TO anon;
GRANT REFERENCES ON TABLE public.ka_class_agenda TO anon;
GRANT TRIGGER ON TABLE public.ka_class_agenda TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_agenda TO anon;
GRANT DELETE ON TABLE public.ka_class_agenda TO authenticated;
GRANT INSERT ON TABLE public.ka_class_agenda TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_agenda TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_agenda TO authenticated;
GRANT SELECT ON TABLE public.ka_class_agenda TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_agenda TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_agenda TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_agenda TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_agenda TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_agenda TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_agenda TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_agenda TO service_role;
REVOKE ALL ON TABLE public.ka_class_attendance FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_attendance TO anon;
GRANT REFERENCES ON TABLE public.ka_class_attendance TO anon;
GRANT TRIGGER ON TABLE public.ka_class_attendance TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_attendance TO anon;
GRANT DELETE ON TABLE public.ka_class_attendance TO authenticated;
GRANT INSERT ON TABLE public.ka_class_attendance TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_attendance TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_attendance TO authenticated;
GRANT SELECT ON TABLE public.ka_class_attendance TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_attendance TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_attendance TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_attendance TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_attendance TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_attendance TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_attendance TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_attendance TO service_role;
REVOKE ALL ON TABLE public.ka_class_breakout_members FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_members TO anon;
GRANT REFERENCES ON TABLE public.ka_class_breakout_members TO anon;
GRANT TRIGGER ON TABLE public.ka_class_breakout_members TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_members TO anon;
GRANT DELETE ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT INSERT ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT SELECT ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_breakout_members TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_members TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_breakout_members TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_breakout_members TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_members TO service_role;
REVOKE ALL ON TABLE public.ka_class_breakout_rooms FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_rooms TO anon;
GRANT REFERENCES ON TABLE public.ka_class_breakout_rooms TO anon;
GRANT TRIGGER ON TABLE public.ka_class_breakout_rooms TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_rooms TO anon;
GRANT DELETE ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT INSERT ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT SELECT ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_breakout_rooms TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_breakout_rooms TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_breakout_rooms TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_breakout_rooms TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_breakout_rooms TO service_role;
REVOKE ALL ON TABLE public.ka_class_feedback FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_feedback TO anon;
GRANT REFERENCES ON TABLE public.ka_class_feedback TO anon;
GRANT TRIGGER ON TABLE public.ka_class_feedback TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_feedback TO anon;
GRANT DELETE ON TABLE public.ka_class_feedback TO authenticated;
GRANT INSERT ON TABLE public.ka_class_feedback TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_feedback TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_feedback TO authenticated;
GRANT SELECT ON TABLE public.ka_class_feedback TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_feedback TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_feedback TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_feedback TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_feedback TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_feedback TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_feedback TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_feedback TO service_role;
REVOKE ALL ON TABLE public.ka_class_mic_permissions FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_mic_permissions TO anon;
GRANT REFERENCES ON TABLE public.ka_class_mic_permissions TO anon;
GRANT TRIGGER ON TABLE public.ka_class_mic_permissions TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_mic_permissions TO anon;
GRANT INSERT ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT SELECT ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_mic_permissions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_mic_permissions TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_mic_permissions TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_mic_permissions TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_mic_permissions TO service_role;
REVOKE ALL ON TABLE public.ka_class_questions FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_questions TO anon;
GRANT REFERENCES ON TABLE public.ka_class_questions TO anon;
GRANT TRIGGER ON TABLE public.ka_class_questions TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_questions TO anon;
GRANT DELETE ON TABLE public.ka_class_questions TO authenticated;
GRANT INSERT ON TABLE public.ka_class_questions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_questions TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_questions TO authenticated;
GRANT SELECT ON TABLE public.ka_class_questions TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_questions TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_questions TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_questions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_questions TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_questions TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_questions TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_questions TO service_role;
REVOKE ALL ON TABLE public.ka_class_quiz_keys FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_keys TO anon;
GRANT REFERENCES ON TABLE public.ka_class_quiz_keys TO anon;
GRANT TRIGGER ON TABLE public.ka_class_quiz_keys TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_keys TO anon;
GRANT DELETE ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT INSERT ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT SELECT ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_quiz_keys TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_keys TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_quiz_keys TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_quiz_keys TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_keys TO service_role;
REVOKE ALL ON TABLE public.ka_class_quiz_responses FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_responses TO anon;
GRANT REFERENCES ON TABLE public.ka_class_quiz_responses TO anon;
GRANT TRIGGER ON TABLE public.ka_class_quiz_responses TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_responses TO anon;
GRANT DELETE ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT INSERT ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT SELECT ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_quiz_responses TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quiz_responses TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_quiz_responses TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_quiz_responses TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_quiz_responses TO service_role;
REVOKE ALL ON TABLE public.ka_class_quizzes FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_quizzes TO anon;
GRANT REFERENCES ON TABLE public.ka_class_quizzes TO anon;
GRANT TRIGGER ON TABLE public.ka_class_quizzes TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_quizzes TO anon;
GRANT DELETE ON TABLE public.ka_class_quizzes TO authenticated;
GRANT INSERT ON TABLE public.ka_class_quizzes TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quizzes TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_quizzes TO authenticated;
GRANT SELECT ON TABLE public.ka_class_quizzes TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_quizzes TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_quizzes TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_quizzes TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_quizzes TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_quizzes TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_quizzes TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_quizzes TO service_role;
REVOKE ALL ON TABLE public.ka_class_schedules FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_schedules TO anon;
GRANT REFERENCES ON TABLE public.ka_class_schedules TO anon;
GRANT TRIGGER ON TABLE public.ka_class_schedules TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_schedules TO anon;
GRANT DELETE ON TABLE public.ka_class_schedules TO authenticated;
GRANT INSERT ON TABLE public.ka_class_schedules TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_schedules TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_schedules TO authenticated;
GRANT SELECT ON TABLE public.ka_class_schedules TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_schedules TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_schedules TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_schedules TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_schedules TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_schedules TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_schedules TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_schedules TO service_role;
REVOKE ALL ON TABLE public.ka_class_sessions FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_sessions TO anon;
GRANT REFERENCES ON TABLE public.ka_class_sessions TO anon;
GRANT TRIGGER ON TABLE public.ka_class_sessions TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_sessions TO anon;
GRANT DELETE ON TABLE public.ka_class_sessions TO authenticated;
GRANT INSERT ON TABLE public.ka_class_sessions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_sessions TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_sessions TO authenticated;
GRANT SELECT ON TABLE public.ka_class_sessions TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_sessions TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_sessions TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_sessions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_sessions TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_sessions TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_sessions TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_sessions TO service_role;
REVOKE ALL ON TABLE public.ka_class_signals FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_signals TO anon;
GRANT REFERENCES ON TABLE public.ka_class_signals TO anon;
GRANT TRIGGER ON TABLE public.ka_class_signals TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_signals TO anon;
GRANT MAINTAIN ON TABLE public.ka_class_signals TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_signals TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_signals TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_signals TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_signals TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_signals TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_signals TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_signals TO service_role;
REVOKE ALL ON TABLE public.ka_class_tasks FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_class_tasks TO anon;
GRANT REFERENCES ON TABLE public.ka_class_tasks TO anon;
GRANT TRIGGER ON TABLE public.ka_class_tasks TO anon;
GRANT TRUNCATE ON TABLE public.ka_class_tasks TO anon;
GRANT DELETE ON TABLE public.ka_class_tasks TO authenticated;
GRANT INSERT ON TABLE public.ka_class_tasks TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_tasks TO authenticated;
GRANT REFERENCES ON TABLE public.ka_class_tasks TO authenticated;
GRANT SELECT ON TABLE public.ka_class_tasks TO authenticated;
GRANT TRIGGER ON TABLE public.ka_class_tasks TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_class_tasks TO authenticated;
GRANT UPDATE ON TABLE public.ka_class_tasks TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_class_tasks TO service_role;
GRANT REFERENCES ON TABLE public.ka_class_tasks TO service_role;
GRANT TRIGGER ON TABLE public.ka_class_tasks TO service_role;
GRANT TRUNCATE ON TABLE public.ka_class_tasks TO service_role;
REVOKE ALL ON TABLE public.ka_creator_announcements FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_announcements TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_announcements TO anon;
GRANT SELECT ON TABLE public.ka_creator_announcements TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_announcements TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_announcements TO anon;
GRANT MAINTAIN ON TABLE public.ka_creator_announcements TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_announcements TO authenticated;
GRANT SELECT ON TABLE public.ka_creator_announcements TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_announcements TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_announcements TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_announcements TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_announcements TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_announcements TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_announcements TO service_role;
REVOKE ALL ON TABLE public.ka_creator_audit_logs FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_audit_logs TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_audit_logs TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_audit_logs TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_audit_logs TO anon;
GRANT MAINTAIN ON TABLE public.ka_creator_audit_logs TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_audit_logs TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_audit_logs TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_audit_logs TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_audit_logs TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_audit_logs TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_audit_logs TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_audit_logs TO service_role;
REVOKE ALL ON TABLE public.ka_creator_emergency_history FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_emergency_history TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_emergency_history TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_emergency_history TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_emergency_history TO service_role;
REVOKE ALL ON TABLE public.ka_creator_feature_flags FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_feature_flags TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_feature_flags TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_feature_flags TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_feature_flags TO anon;
GRANT MAINTAIN ON TABLE public.ka_creator_feature_flags TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_feature_flags TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_feature_flags TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_feature_flags TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_feature_flags TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_feature_flags TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_feature_flags TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_feature_flags TO service_role;
REVOKE ALL ON TABLE public.ka_creator_manager_permissions FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_manager_permissions TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_manager_permissions TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_manager_permissions TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_manager_permissions TO anon;
GRANT MAINTAIN ON TABLE public.ka_creator_manager_permissions TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_manager_permissions TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_manager_permissions TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_manager_permissions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_manager_permissions TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_manager_permissions TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_manager_permissions TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_manager_permissions TO service_role;
REVOKE ALL ON TABLE public.ka_creator_presence FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_presence TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_presence TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_presence TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_presence TO anon;
GRANT INSERT ON TABLE public.ka_creator_presence TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_presence TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_presence TO authenticated;
GRANT SELECT ON TABLE public.ka_creator_presence TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_presence TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_presence TO authenticated;
GRANT UPDATE ON TABLE public.ka_creator_presence TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_presence TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_presence TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_presence TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_presence TO service_role;
REVOKE ALL ON TABLE public.ka_creator_system_settings FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_creator_system_settings TO anon;
GRANT REFERENCES ON TABLE public.ka_creator_system_settings TO anon;
GRANT SELECT ON TABLE public.ka_creator_system_settings TO anon;
GRANT TRIGGER ON TABLE public.ka_creator_system_settings TO anon;
GRANT TRUNCATE ON TABLE public.ka_creator_system_settings TO anon;
GRANT MAINTAIN ON TABLE public.ka_creator_system_settings TO authenticated;
GRANT REFERENCES ON TABLE public.ka_creator_system_settings TO authenticated;
GRANT SELECT ON TABLE public.ka_creator_system_settings TO authenticated;
GRANT TRIGGER ON TABLE public.ka_creator_system_settings TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_creator_system_settings TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_creator_system_settings TO service_role;
GRANT REFERENCES ON TABLE public.ka_creator_system_settings TO service_role;
GRANT TRIGGER ON TABLE public.ka_creator_system_settings TO service_role;
GRANT TRUNCATE ON TABLE public.ka_creator_system_settings TO service_role;
REVOKE ALL ON TABLE public.ka_effort_awards FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_effort_awards TO anon;
GRANT REFERENCES ON TABLE public.ka_effort_awards TO anon;
GRANT TRIGGER ON TABLE public.ka_effort_awards TO anon;
GRANT TRUNCATE ON TABLE public.ka_effort_awards TO anon;
GRANT MAINTAIN ON TABLE public.ka_effort_awards TO authenticated;
GRANT REFERENCES ON TABLE public.ka_effort_awards TO authenticated;
GRANT SELECT ON TABLE public.ka_effort_awards TO authenticated;
GRANT TRIGGER ON TABLE public.ka_effort_awards TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_effort_awards TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_effort_awards TO service_role;
GRANT REFERENCES ON TABLE public.ka_effort_awards TO service_role;
GRANT TRIGGER ON TABLE public.ka_effort_awards TO service_role;
GRANT TRUNCATE ON TABLE public.ka_effort_awards TO service_role;
REVOKE ALL ON TABLE public.ka_effort_cards FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_effort_cards TO anon;
GRANT REFERENCES ON TABLE public.ka_effort_cards TO anon;
GRANT TRIGGER ON TABLE public.ka_effort_cards TO anon;
GRANT TRUNCATE ON TABLE public.ka_effort_cards TO anon;
GRANT MAINTAIN ON TABLE public.ka_effort_cards TO authenticated;
GRANT REFERENCES ON TABLE public.ka_effort_cards TO authenticated;
GRANT TRIGGER ON TABLE public.ka_effort_cards TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_effort_cards TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_effort_cards TO service_role;
GRANT REFERENCES ON TABLE public.ka_effort_cards TO service_role;
GRANT TRIGGER ON TABLE public.ka_effort_cards TO service_role;
GRANT TRUNCATE ON TABLE public.ka_effort_cards TO service_role;
REVOKE ALL ON TABLE public.ka_effort_certificates FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_effort_certificates TO anon;
GRANT REFERENCES ON TABLE public.ka_effort_certificates TO anon;
GRANT TRIGGER ON TABLE public.ka_effort_certificates TO anon;
GRANT TRUNCATE ON TABLE public.ka_effort_certificates TO anon;
GRANT MAINTAIN ON TABLE public.ka_effort_certificates TO authenticated;
GRANT REFERENCES ON TABLE public.ka_effort_certificates TO authenticated;
GRANT SELECT ON TABLE public.ka_effort_certificates TO authenticated;
GRANT TRIGGER ON TABLE public.ka_effort_certificates TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_effort_certificates TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_effort_certificates TO service_role;
GRANT REFERENCES ON TABLE public.ka_effort_certificates TO service_role;
GRANT TRIGGER ON TABLE public.ka_effort_certificates TO service_role;
GRANT TRUNCATE ON TABLE public.ka_effort_certificates TO service_role;
REVOKE ALL ON TABLE public.ka_exam_answer_keys FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_exam_answer_keys TO anon;
GRANT REFERENCES ON TABLE public.ka_exam_answer_keys TO anon;
GRANT TRIGGER ON TABLE public.ka_exam_answer_keys TO anon;
GRANT TRUNCATE ON TABLE public.ka_exam_answer_keys TO anon;
GRANT DELETE ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT INSERT ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT REFERENCES ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT SELECT ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT TRIGGER ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT UPDATE ON TABLE public.ka_exam_answer_keys TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_exam_answer_keys TO service_role;
GRANT REFERENCES ON TABLE public.ka_exam_answer_keys TO service_role;
GRANT TRIGGER ON TABLE public.ka_exam_answer_keys TO service_role;
GRANT TRUNCATE ON TABLE public.ka_exam_answer_keys TO service_role;
REVOKE ALL ON TABLE public.ka_exam_attempts FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_exam_attempts TO anon;
GRANT REFERENCES ON TABLE public.ka_exam_attempts TO anon;
GRANT TRIGGER ON TABLE public.ka_exam_attempts TO anon;
GRANT TRUNCATE ON TABLE public.ka_exam_attempts TO anon;
GRANT MAINTAIN ON TABLE public.ka_exam_attempts TO authenticated;
GRANT REFERENCES ON TABLE public.ka_exam_attempts TO authenticated;
GRANT SELECT ON TABLE public.ka_exam_attempts TO authenticated;
GRANT TRIGGER ON TABLE public.ka_exam_attempts TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_exam_attempts TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_exam_attempts TO service_role;
GRANT REFERENCES ON TABLE public.ka_exam_attempts TO service_role;
GRANT TRIGGER ON TABLE public.ka_exam_attempts TO service_role;
GRANT TRUNCATE ON TABLE public.ka_exam_attempts TO service_role;
REVOKE ALL ON TABLE public.ka_exams FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_exams TO anon;
GRANT REFERENCES ON TABLE public.ka_exams TO anon;
GRANT TRIGGER ON TABLE public.ka_exams TO anon;
GRANT TRUNCATE ON TABLE public.ka_exams TO anon;
GRANT DELETE ON TABLE public.ka_exams TO authenticated;
GRANT INSERT ON TABLE public.ka_exams TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_exams TO authenticated;
GRANT REFERENCES ON TABLE public.ka_exams TO authenticated;
GRANT SELECT ON TABLE public.ka_exams TO authenticated;
GRANT TRIGGER ON TABLE public.ka_exams TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_exams TO authenticated;
GRANT UPDATE ON TABLE public.ka_exams TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_exams TO service_role;
GRANT REFERENCES ON TABLE public.ka_exams TO service_role;
GRANT TRIGGER ON TABLE public.ka_exams TO service_role;
GRANT TRUNCATE ON TABLE public.ka_exams TO service_role;
REVOKE ALL ON TABLE public.ka_guest_requests FROM PUBLIC, anon, authenticated, service_role;
GRANT INSERT ON TABLE public.ka_guest_requests TO anon;
GRANT MAINTAIN ON TABLE public.ka_guest_requests TO anon;
GRANT REFERENCES ON TABLE public.ka_guest_requests TO anon;
GRANT TRIGGER ON TABLE public.ka_guest_requests TO anon;
GRANT TRUNCATE ON TABLE public.ka_guest_requests TO anon;
GRANT INSERT ON TABLE public.ka_guest_requests TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_guest_requests TO authenticated;
GRANT REFERENCES ON TABLE public.ka_guest_requests TO authenticated;
GRANT SELECT ON TABLE public.ka_guest_requests TO authenticated;
GRANT TRIGGER ON TABLE public.ka_guest_requests TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_guest_requests TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_guest_requests TO service_role;
GRANT REFERENCES ON TABLE public.ka_guest_requests TO service_role;
GRANT TRIGGER ON TABLE public.ka_guest_requests TO service_role;
GRANT TRUNCATE ON TABLE public.ka_guest_requests TO service_role;
REVOKE ALL ON TABLE public.ka_help_tickets FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_help_tickets TO anon;
GRANT REFERENCES ON TABLE public.ka_help_tickets TO anon;
GRANT TRIGGER ON TABLE public.ka_help_tickets TO anon;
GRANT TRUNCATE ON TABLE public.ka_help_tickets TO anon;
GRANT INSERT ON TABLE public.ka_help_tickets TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_help_tickets TO authenticated;
GRANT REFERENCES ON TABLE public.ka_help_tickets TO authenticated;
GRANT SELECT ON TABLE public.ka_help_tickets TO authenticated;
GRANT TRIGGER ON TABLE public.ka_help_tickets TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_help_tickets TO authenticated;
GRANT UPDATE ON TABLE public.ka_help_tickets TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_help_tickets TO service_role;
GRANT REFERENCES ON TABLE public.ka_help_tickets TO service_role;
GRANT TRIGGER ON TABLE public.ka_help_tickets TO service_role;
GRANT TRUNCATE ON TABLE public.ka_help_tickets TO service_role;
REVOKE ALL ON TABLE public.ka_leaderboard_optins FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_leaderboard_optins TO anon;
GRANT REFERENCES ON TABLE public.ka_leaderboard_optins TO anon;
GRANT TRIGGER ON TABLE public.ka_leaderboard_optins TO anon;
GRANT TRUNCATE ON TABLE public.ka_leaderboard_optins TO anon;
GRANT INSERT ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT REFERENCES ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT SELECT ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT TRIGGER ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT UPDATE ON TABLE public.ka_leaderboard_optins TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_leaderboard_optins TO service_role;
GRANT REFERENCES ON TABLE public.ka_leaderboard_optins TO service_role;
GRANT TRIGGER ON TABLE public.ka_leaderboard_optins TO service_role;
GRANT TRUNCATE ON TABLE public.ka_leaderboard_optins TO service_role;
REVOKE ALL ON TABLE public.ka_lessons FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_lessons TO anon;
GRANT REFERENCES ON TABLE public.ka_lessons TO anon;
GRANT TRIGGER ON TABLE public.ka_lessons TO anon;
GRANT TRUNCATE ON TABLE public.ka_lessons TO anon;
GRANT DELETE ON TABLE public.ka_lessons TO authenticated;
GRANT INSERT ON TABLE public.ka_lessons TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_lessons TO authenticated;
GRANT REFERENCES ON TABLE public.ka_lessons TO authenticated;
GRANT SELECT ON TABLE public.ka_lessons TO authenticated;
GRANT TRIGGER ON TABLE public.ka_lessons TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_lessons TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_lessons TO service_role;
GRANT REFERENCES ON TABLE public.ka_lessons TO service_role;
GRANT TRIGGER ON TABLE public.ka_lessons TO service_role;
GRANT TRUNCATE ON TABLE public.ka_lessons TO service_role;
REVOKE ALL ON TABLE public.ka_notifications FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_notifications TO anon;
GRANT REFERENCES ON TABLE public.ka_notifications TO anon;
GRANT TRIGGER ON TABLE public.ka_notifications TO anon;
GRANT TRUNCATE ON TABLE public.ka_notifications TO anon;
GRANT INSERT ON TABLE public.ka_notifications TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_notifications TO authenticated;
GRANT REFERENCES ON TABLE public.ka_notifications TO authenticated;
GRANT SELECT ON TABLE public.ka_notifications TO authenticated;
GRANT TRIGGER ON TABLE public.ka_notifications TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_notifications TO authenticated;
GRANT UPDATE ON TABLE public.ka_notifications TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_notifications TO service_role;
GRANT REFERENCES ON TABLE public.ka_notifications TO service_role;
GRANT TRIGGER ON TABLE public.ka_notifications TO service_role;
GRANT TRUNCATE ON TABLE public.ka_notifications TO service_role;
REVOKE ALL ON TABLE public.ka_profiles FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_profiles TO anon;
GRANT REFERENCES ON TABLE public.ka_profiles TO anon;
GRANT TRIGGER ON TABLE public.ka_profiles TO anon;
GRANT TRUNCATE ON TABLE public.ka_profiles TO anon;
GRANT MAINTAIN ON TABLE public.ka_profiles TO authenticated;
GRANT REFERENCES ON TABLE public.ka_profiles TO authenticated;
GRANT SELECT ON TABLE public.ka_profiles TO authenticated;
GRANT TRIGGER ON TABLE public.ka_profiles TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_profiles TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_profiles TO service_role;
GRANT REFERENCES ON TABLE public.ka_profiles TO service_role;
GRANT SELECT ON TABLE public.ka_profiles TO service_role;
GRANT TRIGGER ON TABLE public.ka_profiles TO service_role;
GRANT TRUNCATE ON TABLE public.ka_profiles TO service_role;
REVOKE ALL ON TABLE public.ka_student_activity FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_student_activity TO service_role;
GRANT REFERENCES ON TABLE public.ka_student_activity TO service_role;
GRANT TRIGGER ON TABLE public.ka_student_activity TO service_role;
GRANT TRUNCATE ON TABLE public.ka_student_activity TO service_role;
REVOKE ALL ON TABLE public.ka_subjects FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_subjects TO anon;
GRANT REFERENCES ON TABLE public.ka_subjects TO anon;
GRANT TRIGGER ON TABLE public.ka_subjects TO anon;
GRANT TRUNCATE ON TABLE public.ka_subjects TO anon;
GRANT MAINTAIN ON TABLE public.ka_subjects TO authenticated;
GRANT REFERENCES ON TABLE public.ka_subjects TO authenticated;
GRANT TRIGGER ON TABLE public.ka_subjects TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_subjects TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_subjects TO service_role;
GRANT REFERENCES ON TABLE public.ka_subjects TO service_role;
GRANT TRIGGER ON TABLE public.ka_subjects TO service_role;
GRANT TRUNCATE ON TABLE public.ka_subjects TO service_role;
REVOKE ALL ON TABLE public.ka_support_sessions FROM PUBLIC, anon, authenticated, service_role;
GRANT INSERT ON TABLE public.ka_support_sessions TO authenticated;
GRANT SELECT ON TABLE public.ka_support_sessions TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_support_sessions TO service_role;
GRANT REFERENCES ON TABLE public.ka_support_sessions TO service_role;
GRANT TRIGGER ON TABLE public.ka_support_sessions TO service_role;
GRANT TRUNCATE ON TABLE public.ka_support_sessions TO service_role;
REVOKE ALL ON TABLE public.ka_teacher_messages FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_teacher_messages TO anon;
GRANT REFERENCES ON TABLE public.ka_teacher_messages TO anon;
GRANT TRIGGER ON TABLE public.ka_teacher_messages TO anon;
GRANT TRUNCATE ON TABLE public.ka_teacher_messages TO anon;
GRANT INSERT ON TABLE public.ka_teacher_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_teacher_messages TO authenticated;
GRANT REFERENCES ON TABLE public.ka_teacher_messages TO authenticated;
GRANT SELECT ON TABLE public.ka_teacher_messages TO authenticated;
GRANT TRIGGER ON TABLE public.ka_teacher_messages TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_teacher_messages TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_teacher_messages TO service_role;
GRANT REFERENCES ON TABLE public.ka_teacher_messages TO service_role;
GRANT TRIGGER ON TABLE public.ka_teacher_messages TO service_role;
GRANT TRUNCATE ON TABLE public.ka_teacher_messages TO service_role;
REVOKE ALL ON TABLE public.ka_tutor_history FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_tutor_history TO anon;
GRANT REFERENCES ON TABLE public.ka_tutor_history TO anon;
GRANT TRIGGER ON TABLE public.ka_tutor_history TO anon;
GRANT TRUNCATE ON TABLE public.ka_tutor_history TO anon;
GRANT DELETE ON TABLE public.ka_tutor_history TO authenticated;
GRANT INSERT ON TABLE public.ka_tutor_history TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_tutor_history TO authenticated;
GRANT REFERENCES ON TABLE public.ka_tutor_history TO authenticated;
GRANT SELECT ON TABLE public.ka_tutor_history TO authenticated;
GRANT TRIGGER ON TABLE public.ka_tutor_history TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_tutor_history TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_tutor_history TO service_role;
GRANT REFERENCES ON TABLE public.ka_tutor_history TO service_role;
GRANT TRIGGER ON TABLE public.ka_tutor_history TO service_role;
GRANT TRUNCATE ON TABLE public.ka_tutor_history TO service_role;
REVOKE ALL ON TABLE public.ka_tutor_memory FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_tutor_memory TO anon;
GRANT REFERENCES ON TABLE public.ka_tutor_memory TO anon;
GRANT TRIGGER ON TABLE public.ka_tutor_memory TO anon;
GRANT TRUNCATE ON TABLE public.ka_tutor_memory TO anon;
GRANT DELETE ON TABLE public.ka_tutor_memory TO authenticated;
GRANT INSERT ON TABLE public.ka_tutor_memory TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_tutor_memory TO authenticated;
GRANT REFERENCES ON TABLE public.ka_tutor_memory TO authenticated;
GRANT SELECT ON TABLE public.ka_tutor_memory TO authenticated;
GRANT TRIGGER ON TABLE public.ka_tutor_memory TO authenticated;
GRANT TRUNCATE ON TABLE public.ka_tutor_memory TO authenticated;
GRANT UPDATE ON TABLE public.ka_tutor_memory TO authenticated;
GRANT MAINTAIN ON TABLE public.ka_tutor_memory TO service_role;
GRANT REFERENCES ON TABLE public.ka_tutor_memory TO service_role;
GRANT TRIGGER ON TABLE public.ka_tutor_memory TO service_role;
GRANT TRUNCATE ON TABLE public.ka_tutor_memory TO service_role;
REVOKE ALL ON TABLE public.ka_tutor_rate_limits FROM PUBLIC, anon, authenticated, service_role;
GRANT MAINTAIN ON TABLE public.ka_tutor_rate_limits TO service_role;
GRANT REFERENCES ON TABLE public.ka_tutor_rate_limits TO service_role;
GRANT TRIGGER ON TABLE public.ka_tutor_rate_limits TO service_role;
GRANT TRUNCATE ON TABLE public.ka_tutor_rate_limits TO service_role;

-- 7. Storage bucket definitions (does not copy objects/files)
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types) VALUES ('academy-files','academy-files','f',104857600,NULL) ON CONFLICT (id) DO UPDATE SET name=EXCLUDED.name,public=EXCLUDED.public,file_size_limit=EXCLUDED.file_size_limit,allowed_mime_types=EXCLUDED.allowed_mime_types;
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types) VALUES ('ka-avatars','ka-avatars','t',6291456,ARRAY['image/jpeg','image/png','image/webp','image/gif']::text[]) ON CONFLICT (id) DO UPDATE SET name=EXCLUDED.name,public=EXCLUDED.public,file_size_limit=EXCLUDED.file_size_limit,allowed_mime_types=EXCLUDED.allowed_mime_types;
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types) VALUES ('ka-exam-files','ka-exam-files','f',31457280,NULL) ON CONFLICT (id) DO UPDATE SET name=EXCLUDED.name,public=EXCLUDED.public,file_size_limit=EXCLUDED.file_size_limit,allowed_mime_types=EXCLUDED.allowed_mime_types;

-- 8. Realtime publication membership
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='ka_class_mic_permissions') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.ka_class_mic_permissions;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='ka_class_signals') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.ka_class_signals;
  END IF;
END;
$$;
