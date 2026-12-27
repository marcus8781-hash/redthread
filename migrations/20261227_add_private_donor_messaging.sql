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
create policy "message participants can read" on public.redthread_messages for select to authenticated using (sender_id = auth.uid() or receiver_id = auth.uid());
create policy "available verified donors can message" on public.redthread_messages for insert to authenticated with check (sender_id = auth.uid() and exists (select 1 from public.redthread_donors d where d.user_id = sender_id and d.verification_status = 'verified' and d.is_available = true) and exists (select 1 from public.redthread_donors d where d.user_id = receiver_id and d.verification_status = 'verified' and d.is_available = true));
create policy "recipients can mark messages read" on public.redthread_messages for update to authenticated using (receiver_id = auth.uid()) with check (receiver_id = auth.uid());
create index redthread_messages_sender_idx on public.redthread_messages (sender_id, created_at desc);
create index redthread_messages_receiver_idx on public.redthread_messages (receiver_id, created_at desc);

