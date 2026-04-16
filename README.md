# 🏨 Traveluxe - Modern Classic Hotel Booking App

A complete Hotel Booking Mobile Application built with **Flutter** and **Supabase**.

## 🚀 Features

- **Authentication**: Email/Password Sign Up & Login, Persistent Session, Logout.
- **Home Screen**: Searchable list of luxury rooms with price and capacity filters.
- **Room Details**: High-quality images, full description, amenities list.
- **Booking Flow**: Date selection with validation (no past dates, check-out after check-in).
- **Double Booking Prevention**: Logic ensures no overlapping bookings for the same room.
- **Checkout**: Summary with total price calculation (nights x price).
- **My Bookings**: View booking status (pending, confirmed, cancelled) and cancel pending bookings.
- **UI/UX**: Modern Classic Hotel aesthetic with Navy, Gold, and Cream tones, elegant cards, and smooth animations.

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL, Auth, RLS)
- **State Management**: Provider
- **UI**: Material 3, Google Fonts (Playfair Display & Lato)

## ⚙️ Setup Instructions

### 1. Supabase Backend
Create a new Supabase project and run the following SQL in the SQL Editor (or use the provided `supabase_schema.sql` file):

```sql
-- 1. Create Tables
CREATE TABLE rooms (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC NOT NULL,
  capacity INTEGER NOT NULL,
  image_url TEXT,
  amenities TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  room_id UUID REFERENCES rooms(id) ON DELETE CASCADE,
  check_in DATE NOT NULL,
  check_out DATE NOT NULL,
  total_price NUMERIC NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Enable RLS
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- 3. Policies
CREATE POLICY "Public rooms are viewable by everyone" ON rooms FOR SELECT USING (true);
CREATE POLICY "Users can view their own bookings" ON bookings FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own bookings" ON bookings FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own bookings" ON bookings FOR UPDATE USING (auth.uid() = user_id);
```

### 2. Flutter Configuration
Update `lib/main.dart` with your Supabase URL and Anon Key:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

### 3. Dependencies
Run `flutter pub get` to install all dependencies.

## 📁 Folder Structure

- `models/`: Data classes (Room, Booking)
- `services/`: Supabase interaction logic
- `providers/`: State management (Auth, Room, Booking)
- `screens/`: Application pages
- `widgets/`: Reusable UI components
- `theme/`: Global styling and colors

## 🎨 UI Aesthetics

- **Primary**: Deep Navy (`#001F3F`)
- **Accent**: Gold (`#D4AF37`)
- **Background**: Light Cream (`#FDF5E6`)
- **Fonts**: Playfair Display (Headlines), Lato (Body)
