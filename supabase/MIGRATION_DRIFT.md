# وضعیت همگام‌سازی مهاجرت‌های Supabase

آخرین تطبیق: ۳۱ دسامبر ۲۰۲۶

## وضعیت واقعی

پروژهٔ Supabase با شناسهٔ `rdsermutogewhcdsyoon` در وضعیت `ACTIVE_HEALTHY` قرار دارد. دفتر مهاجرت دیتابیس در زمان بررسی، ۲۹ نسخه را ثبت کرده است.

## مهاجرت‌های ثبت‌شده در دیتابیس

| نسخه | نام ثبت‌شده در Supabase |
|---|---|
| 20261215095450 | restrict_guest_approval_to_teachers |
| 20261215095658 | enable_classroom_realtime_signaling |
| 20261216102559 | classroom_management_features |
| 20261216102805 | classroom_quiz_tools |
| 20261216102841 | secure_class_staff_check |
| 20261216102913 | classroom_breakout_rooms |
| 20261230103701 | creator_control_center_expansion |
| 20261230103710 | creator_controls_features_groups |
| 20261230103742 | creator_account_listing_and_feature_reads |
| 20261230103943 | keep_suspended_accounts_out_of_signup_queue |
| 20261230103947 | exclude_pending_signups_from_access_controls |
| 20261230104156 | creator_emergency_presence_permissions_audit |
| 20261230104210 | creator_admin_permissions_rpc_and_audit_coverage |
| 20261230104311 | creator_granular_admin_panel_permissions |
| 20261230104342 | creator_audit_log_actor_display |
| 20261230104453 | allow_public_emergency_status_read |
| 20261230183350 | complete_exam_attempt_workflow |
| 20261230183504 | exam_assignments_and_feedback_history |
| 20261230183712 | lock_exam_attempt_writes_to_rpc |
| 20261230183727 | enforce_exam_server_deadline_on_submit |
| 20261230183744 | finalize_expired_attempts_on_resume |
| 20261230185709 | academy_notifications_and_helpdesk |
| 20261230185851 | academy_hub_privacy_and_student_league |
| 20261231122513 | add_safe_public_health_check |
| 20261231165126 | optimize_rls_policies (historical no-op marker) |
| 20261231165135 | optimize_rls_policies_fix |
| 20261231165248 | harden_chat_role_helpers |
| 20261231165551 | fix_exam_attachment_visibility |
| 20261231165713 | harden_guest_status_function |
| 20261231165713 | harden_guest_status_function |

## فایل‌های مهاجرتی قدیمی موجود در مخزن

فایل‌های زیر در GitHub وجود دارند، اما نسخه‌هایشان در دفتر مهاجرت فعلی Supabase ثبت نشده است:

- `202611030001_secure_academy_workflows.sql`
- `202611300001_exam_grading_rpc.sql`
- `202611300002_student_exam_history.sql`
- `202612030001_student_activity.sql`
- `202612040001_secure_chat_approval.sql`
- `202612040002_exam_visibility.sql`
- `202612040003_creator_effort_overview.sql`
- `202612040004_fix_creator_effort_names.sql`

این فایل‌ها عمداً دوباره روی دیتابیس زنده اجرا نشده‌اند؛ وضعیت فعلی دیتابیس می‌تواند حاصل ایجاد دستی، مهاجرت‌های بعدی یا تغییرات مستقیم باشد. اجرای کورکورانهٔ آن‌ها ممکن است با اشیای فعلی تعارض ایجاد کند.

## چهار نسخهٔ اخیر و فایل منبع متناظر

- `20261231165126_optimize_rls_policies.sql`: فقط نشانگر تاریخی است. فراخوانی اولیهٔ این نسخه هیچ DDL اجرا نکرد؛ فایل عمداً بی‌اثر است تا سابقهٔ دیتابیس قابل ردیابی بماند.
- `20261231165135_optimize_rls_policies_fix.sql`: SQL واقعی بهینه‌سازی و ادغام سیاست‌های RLS.
- `20261231165248_harden_chat_role_helpers.sql`: محدودکردن بررسی نقش/تأیید اعضای پیام‌رسان به فراخوانندهٔ تأییدشده.
- `20261231165551_fix_exam_attachment_visibility.sql`: هماهنگ‌کردن خواندن فایل‌های پیوست آزمون با نمایش آزمون‌های منتشرشده؛ مهلت شرکت همچنان توسط منطق شروع/ارسال آزمون کنترل می‌شود.
- `20261231165713_harden_guest_status_function.sql`: خالی‌کردن `search_path` تابع وضعیت مهمان، بدون حذف امکان بررسی با توکن.
- `20261231165713_harden_guest_status_function.sql`: محدودکردن `search_path` تابع بررسی وضعیت مهمان، بدون حذف قابلیت بررسی با توکن.

## Snapshot ساختاری

فایل `supabase/recovery/current_schema_snapshot_2026-12-31.sql` از کاتالوگ زندهٔ دیتابیس ساخته شده و تعریف ۴۷ جدول، ۸۳ تابع، ۱۴ تریگر، سیاست‌های RLS، مجوزهای جدول، ۳ bucket و عضویت جدول‌های کلاس در Realtime را ثبت می‌کند.

این snapshot **پشتیبان ساختاری** است، نه نسخهٔ پشتیبان کامل:

- شامل رکوردهای کاربران، پاسخ آزمون‌ها، پیام‌ها یا داده‌های شخصی نیست.
- فایل‌های ذخیره‌شده در Storage را کپی نمی‌کند.
- کلیدها، رمزها و secrets توابع Edge را شامل نمی‌شود.
- برای بازسازی، به یک پروژهٔ سازگار Supabase با schemaهای مدیریت‌شدهٔ `auth` و `storage` نیاز دارد.
- قبل از اجرا روی پروژهٔ جدید باید نسخهٔ Postgres، bucketها، extensionها و وابستگی‌های بیرونی بازبینی شوند.

## هشدار امنیتی باقی‌مانده

قابلیت Supabase Auth برای جلوگیری از انتخاب رمزهای افشاشده در این پروژه خاموش است. طبق مستندات Supabase، این قابلیت در طرح Free ارائه نمی‌شود. هیچ تغییری در طرح یا صورت‌حساب پروژه انجام نشده است.

هشدارهای مربوط به توابع `SECURITY DEFINER` نیز به‌صورت موردی بررسی شده‌اند. توابع داخلیِ مورد استفادهٔ پنل‌ها و RLS حفظ شده‌اند و مجوزها به‌طور کورکورانه حذف نشده‌اند. تابع عمومی وضعیت مهمان فقط یک وضعیت را بر اساس توکن UUID درخواست برمی‌گرداند و برای گردش کار مهمان حفظ شده است.
