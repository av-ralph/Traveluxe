-- Insert the booking data from the CSV
INSERT INTO public.bookings (id, created_at, room_id, user_id, check_in, check_out, total_price, status)
VALUES 
('4461968b-5feb-4d91-b639-78df003e6d95', '2026-03-29 09:31:55.311924+00', '3d9039f6-720a-499e-8501-b532e4027b9b', '0236b163-1fe8-4f92-871d-bec99e596ec0', '2026-03-30', '2026-04-04', 2500.0, 'pending');