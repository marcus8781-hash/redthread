create table public.redthread_donors (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  blood_type text not null check (blood_type in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  city text not null check (char_length(city) between 1 and 100),
  pincode text check (pincode is null or pincode ~ '^[0-9]{6}$'),
  area text not null check (char_length(area) between 1 and 140),
  is_available boolean not null default true,
  verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
  consent_at timestamptz not null default now(),
  terms_version text,
  accepted_terms_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.redthread_donor_private (
  user_id uuid primary key references public.redthread_donors(user_id) on delete cascade,
  phone text not null check (char_length(phone) between 7 and 20),
  created_at timestamptz not null default now()
);
create table public.redthread_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  blood_type text not null check (blood_type in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  units smallint not null check (units between 1 and 10),
  city text not null check (char_length(city) between 1 and 100),
  area text not null check (char_length(area) between 1 and 140),
  urgency text not null check (urgency in ('urgent','today','within_48_hours')),
  terms_version text,
  accepted_terms_at timestamptz,
  status text not null default 'open' check (status in ('open','fulfilled','cancelled')),
  created_at timestamptz not null default now()
);
create table public.redthread_request_private (
  request_id uuid primary key references public.redthread_requests(id) on delete cascade,
  requester_name text not null check (char_length(requester_name) between 1 and 80),
  phone text not null check (char_length(phone) between 7 and 20),
  hospital text not null check (char_length(hospital) between 1 and 200),
  created_at timestamptz not null default now()
);

alter table public.redthread_donors enable row level security;
alter table public.redthread_donor_private enable row level security;
alter table public.redthread_requests enable row level security;
alter table public.redthread_request_private enable row level security;

revoke all on public.redthread_donors, public.redthread_donor_private, public.redthread_requests, public.redthread_request_private from anon, authenticated;
grant select (user_id, display_name, blood_type, city, area, pincode, is_available, verification_status, created_at) on public.redthread_donors to anon, authenticated;
grant insert (user_id, display_name, blood_type, city, area, pincode, is_available, consent_at, terms_version, accepted_terms_at) on public.redthread_donors to authenticated;
grant update (user_id, display_name, blood_type, city, area, pincode, is_available, consent_at, terms_version, accepted_terms_at, updated_at) on public.redthread_donors to authenticated;
grant select, insert, update, delete on public.redthread_donor_private to authenticated;
grant select (id, blood_type, units, city, area, urgency, status, created_at) on public.redthread_requests to anon, authenticated;
grant insert (user_id, blood_type, units, city, area, urgency, terms_version, accepted_terms_at) on public.redthread_requests to authenticated;
grant update (status) on public.redthread_requests to authenticated;
grant select, insert, update, delete on public.redthread_request_private to authenticated;

create policy "donors visible when verified or to owner" on public.redthread_donors for select to anon, authenticated using ((verification_status = 'verified' and is_available = true) or auth.uid() = user_id);
create policy "users create own pending donor profile" on public.redthread_donors for insert to authenticated with check (auth.uid() = user_id and verification_status = 'pending');
create policy "users update own donor profile" on public.redthread_donors for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "donor private data owner access" on public.redthread_donor_private for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "open request summaries are public" on public.redthread_requests for select to anon, authenticated using (status = 'open' or auth.uid() = user_id);
create policy "users create own requests" on public.redthread_requests for insert to authenticated with check (auth.uid() = user_id);
create policy "users update own requests" on public.redthread_requests for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "request private data owner access" on public.redthread_request_private for all to authenticated using (exists (select 1 from public.redthread_requests r where r.id = request_id and r.user_id = auth.uid())) with check (exists (select 1 from public.redthread_requests r where r.id = request_id and r.user_id = auth.uid()));

create index redthread_donors_search_idx on public.redthread_donors (blood_type, city, is_available) where verification_status = 'verified';
create index redthread_requests_search_idx on public.redthread_requests (blood_type, city, created_at desc) where status = 'open';

create table public.redthread_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  receiver_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),
  read_at timestamptz,
  check (sender_id <> receiver_id)
);
alter table public.redthread_messages enable row level security;
revoke all on public.redthread_messages from anon, authenticated;
grant select on public.redthread_messages to authenticated;
grant insert (sender_id, receiver_id, body) on public.redthread_messages to authenticated;
grant update (read_at) on public.redthread_messages to authenticated;
create policy "message participants can read" on public.redthread_messages for select to authenticated
  using (sender_id = auth.uid() or receiver_id = auth.uid());
create policy "available verified donors can message" on public.redthread_messages for insert to authenticated
  with check (
    sender_id = auth.uid()
    and exists (select 1 from public.redthread_donors d where d.user_id = sender_id and d.verification_status = 'verified' and d.is_available = true)
    and exists (select 1 from public.redthread_donors d where d.user_id = receiver_id and d.verification_status = 'verified' and d.is_available = true)
  );
create policy "recipients can mark messages read" on public.redthread_messages for update to authenticated
  using (receiver_id = auth.uid()) with check (receiver_id = auth.uid());
create index redthread_messages_sender_idx on public.redthread_messages (sender_id, created_at desc);
create index redthread_messages_receiver_idx on public.redthread_messages (receiver_id, created_at desc);

