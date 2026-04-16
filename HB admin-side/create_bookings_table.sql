create table public.bookings (
  id uuid not null default gen_random_uuid (),
  created_at timestamp with time zone not null default timezone ('utc'::text, now()),
  room_id uuid not null,
  user_id uuid not null,
  check_in date not null,
  check_out date not null,
  total_price numeric not null,
  status text null default 'pending'::text,
  constraint bookings_pkey primary key (id),
  constraint bookings_room_id_fkey foreign KEY (room_id) references rooms (id),
  constraint bookings_user_id_fkey foreign KEY (user_id) references users (id)
) TABLESPACE pg_default;