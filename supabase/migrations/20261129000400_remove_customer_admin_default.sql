-- An admin ID from the source database may not exist on another project.
ALTER TABLE public.customers ALTER COLUMN assigned_admin_id DROP DEFAULT;
