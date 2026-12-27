alter table public.redthread_donors
  add column if not exists terms_version text,
  add column if not exists accepted_terms_at timestamptz;

alter table public.redthread_requests
  add column if not exists terms_version text,
  add column if not exists accepted_terms_at timestamptz;

grant insert (terms_version, accepted_terms_at) on public.redthread_donors to authenticated;
grant update (terms_version, accepted_terms_at) on public.redthread_donors to authenticated;
grant insert (terms_version, accepted_terms_at) on public.redthread_requests to authenticated;

