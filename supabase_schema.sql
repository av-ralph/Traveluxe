-- 1. Create Categories Table
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL UNIQUE,
  description TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 1.5. Create Profiles Table
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT,
  email TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create Rooms Table
CREATE TABLE rooms (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC NOT NULL,
  capacity INTEGER NOT NULL,
  category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
  image_url TEXT,
  amenities TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create Bookings Table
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
  constraint bookings_user_id_fkey foreign KEY (user_id) references auth.users (id)
) TABLESPACE pg_default;

-- 3. Row Level Security (RLS)
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- 4. Categories Policies
-- Everyone can view categories
CREATE POLICY "Public categories are viewable by everyone" 
ON categories FOR SELECT USING (true);

-- 4.5. Profiles Policies
-- Users can view their own profile
CREATE POLICY "Users can view their own profile" 
ON profiles FOR SELECT USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update their own profile" 
ON profiles FOR UPDATE USING (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert their own profile" 
ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- 5. Rooms Policies
-- Everyone can view rooms
CREATE POLICY "Public rooms are viewable by everyone" 
ON rooms FOR SELECT USING (true);

-- 6. Bookings Policies
-- Users can only view their own bookings
CREATE POLICY "Users can view their own bookings" 
ON bookings FOR SELECT 
USING (auth.uid() = user_id);

-- Users can only insert their own bookings
CREATE POLICY "Users can insert their own bookings" 
ON bookings FOR INSERT 
WITH CHECK (auth.uid() = user_id);

-- Users can only update their own bookings
CREATE POLICY "Users can update their own bookings" 
ON bookings FOR UPDATE 
USING (auth.uid() = user_id);

-- 8. Insert some dummy data for categories
INSERT INTO categories (name, description) VALUES
('Suite', 'Luxury suites with premium amenities'),
('Room', 'Standard hotel rooms'),
('Penthouse', 'Exclusive top-floor accommodations'),
('Classic', 'Traditional hotel rooms');

-- 9. Insert some dummy data for rooms
INSERT INTO rooms (name, description, price, capacity, category_id, image_url, amenities) VALUES
('Deluxe Ocean Suite', 'Experience breathtaking ocean views from this spacious suite featuring a king-sized bed and private balcony.', 250, 2, (SELECT id FROM categories WHERE name = 'Suite'), 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?q=80&w=1000', '{"Free WiFi", "Minibar", "Ocean View", "Air Conditioning"}'),
('Executive Garden Room', 'A tranquil retreat with modern amenities, perfect for business travelers. Overlooks our lush gardens.', 180, 2, (SELECT id FROM categories WHERE name = 'Room'), 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=1000', '{"Free WiFi", "Work Desk", "Garden View", "Safe"}'),
('Family Penthouse', 'Luxury living for the whole family. Two bedrooms, a full kitchen, and a large living area.', 450, 4, (SELECT id FROM categories WHERE name = 'Penthouse'), 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=1000', '{"Free WiFi", "Kitchen", "City View", "Private Terrace"}'),
('Classic Twin Room', 'Elegant and comfortable, featuring two single beds and all essential amenities.', 150, 2, (SELECT id FROM categories WHERE name = 'Classic'), 'https://images.unsplash.com/photo-1590490360182-c33d57733427?q=80&w=1000', '{"Free WiFi", "TV", "Air Conditioning"}');
