import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { createHmac } from "https://deno.land/std@0.168.0/node/crypto.ts";

serve(async (req) => {
  if (req.method !== 'POST') return new Response('Method Not Allowed', { status: 405 });

  const rawBody = await req.text();
  const payload = JSON.parse(rawBody);

  const signature = req.headers.get('paymongo-signature') || '';
  const PAYMONGO_SECRET = Deno.env.get('PAYMONGO_WEBHOOK_SECRET') ?? '';

  // Verify HMAC signature
  const hmac = createHmac("sha256", PAYMONGO_SECRET);
  hmac.update(rawBody);
  const expectedSignature = hmac.digest("hex");

  if (signature !== expectedSignature) {
    return new Response('Unauthorized', { status: 401 });
  }

  try {
    const eventType = payload.data.attributes.type;
    const resource = payload.data.attributes.data;
    const metadata = resource.attributes.metadata;

    if (!metadata?.booking_ids) return new Response('No metadata', { status: 200 });

    const bookingIds = metadata.booking_ids.split(',');

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    );

    if (eventType === 'checkout_session.payment.paid') {
      await supabase
        .from('bookings')
        .update({ status: 'confirmed', is_pending: false })
        .in('id', bookingIds);
    } else if (eventType === 'checkout_session.payment.failed') {
      await supabase
        .from('bookings')
        .update({ status: 'cancelled', is_pending: false })
        .in('id', bookingIds);
    }

    return new Response(JSON.stringify({ status: 'success' }), { status: 200, headers: { 'Content-Type': 'application/json' } });

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 400, headers: { 'Content-Type': 'application/json' } });
  }
});