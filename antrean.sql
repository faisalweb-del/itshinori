create sequence if not exists public.order_no;

create or replace function public.next_order_no() returns bigint
language sql security definer set search_path = '' as
$$ select nextval('public.order_no') $$;

create or replace function public.queue_position(n bigint) returns bigint
language sql stable security definer set search_path = '' as $$
  select count(*) from public.docs
  where path like 'chats/%/m/%'
    and coalesce(data->>'s','') <> 'Selesai'
    and case when data->>'no' ~ '^[0-9]{1,15}$' then (data->>'no')::bigint <= n else false end
$$;

create or replace function public.order_stats() returns json
language sql stable security definer set search_path = '' as $$
  select json_build_object(
    'total', count(*),
    'queue', count(*) filter (where coalesce(data->>'s','') <> 'Selesai'))
  from public.docs
  where path like 'chats/%/m/%' and data ? 'no' and public.is_admin()
$$;

grant execute on function public.next_order_no(), public.queue_position(bigint), public.order_stats() to authenticated;
