// Follow this setup guide to integrate the Deno language server with your editor:
// https://deno.land/manual/getting_started/setup_your_environment
// This enables autocomplete, go to definition, etc.

// Setup type definitions for built-in Supabase Runtime APIs
import "@supabase/functions-js/edge-runtime.d.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

console.log("Payment function loaded!")

Deno.serve(async (req) => {
  try {
    // Only allow POST requests
    if (req.method !== 'POST') {
      return new Response(JSON.stringify({ error: 'Method not allowed' }), {
        status: 405,
        headers: { 'Content-Type': 'application/json' }
      })
    }

    // TEMPORARILY DISABLE JWT VALIDATION FOR TESTING
    // Get the authorization header (optional for now)
    // const authHeader = req.headers.get('Authorization')

    // Create Supabase client
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      // authHeader ? {
      //   global: {
      //     headers: {
      //       Authorization: authHeader
      //     }
      //   }
      // } : {}
    )

    // Skip JWT validation for now - we'll add it back after testing
    // let user = null
    // if (authHeader) {
    //   try {
    //     const { data: { user: authUser }, error: authError } = await supabaseClient.auth.getUser()
    //     if (!authError && authUser) {
    //       user = authUser
    //     }
    //   } catch (e) {
    //     console.log('JWT validation failed, continuing without auth:', e.message)
    //   }
    // }

    // Create admin client for database operations
    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Parse request body
    const { booking_ids } = await req.json()
    if (!booking_ids || !Array.isArray(booking_ids) || booking_ids.length === 0) {
      return new Response(JSON.stringify({ error: 'booking_ids array is required' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      })
    }

    // Fetch bookings and calculate total
    let totalAmount = 0
    for (const bookingId of booking_ids) {
      const { data: booking, error } = await adminClient
        .from('bookings')
        .select('total_price')
        .eq('id', bookingId)
        .single()

      if (error || !booking) {
        return new Response(JSON.stringify({ error: `Invalid booking ID: ${bookingId}` }), {
          status: 400,
          headers: { 'Content-Type': 'application/json' }
        })
      }

      totalAmount += parseFloat(booking.total_price)
    }

    // Convert to centavos for PayMongo (PHP currency)
    const amountInCentavos = Math.round(totalAmount * 100)

    // Create PayMongo checkout session
    const PAYMONGO_SECRET = Deno.env.get('PAYMONGO_SECRET_KEY') ?? ''
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? ''

    const checkoutResponse = await fetch('https://api.paymongo.com/v1/checkout_sessions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Basic ${btoa(PAYMONGO_SECRET + ':')}`
      },
      body: JSON.stringify({
        data: {
          attributes: {
            line_items: [
              {
                amount: amountInCentavos,
                currency: 'PHP',
                description: 'Hotel booking payment',
                name: 'Hotel Booking',
                quantity: 1
              }
            ],
            payment_method_types: ['card', 'gcash', 'paymaya'],
            success_url: `${SUPABASE_URL}/payment-success?booking_ids=${booking_ids.join(',')}`,
            cancel_url: `${SUPABASE_URL}/payment-cancelled?booking_ids=${booking_ids.join(',')}`,
            metadata: {
              booking_ids: booking_ids.join(',')
            }
          }
        }
      })
    })

    if (!checkoutResponse.ok) {
      const errorData = await checkoutResponse.json()
      return new Response(JSON.stringify({ error: 'Failed to create checkout session', details: errorData }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' }
      })
    }

    const checkoutData = await checkoutResponse.json()
    const checkoutUrl = checkoutData.data.attributes.checkout_url

    // Update bookings to pending status
    await adminClient
      .from('bookings')
      .update({ status: 'pending', is_pending: true })
      .in('id', booking_ids)

    return new Response(
      JSON.stringify({ checkout_url: checkoutUrl }),
      { headers: { "Content-Type": "application/json" } }
    )

  } catch (error) {
    console.error('Payment function error:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error' }),
      { 
        status: 500,
        headers: { "Content-Type": "application/json" }
      }
    )
  }
})
