revoke insert on public.redthread_messages from authenticated;
grant insert (sender_id, receiver_id, body) on public.redthread_messages to authenticated;

