import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseKey) {
  console.error('Supabase URL and Anon Key are required. Please check your .env file.')
}

export const supabase = createClient(supabaseUrl, supabaseKey)

/**
 * Checks if the Supabase connection is active and reachable.
 * @returns {Promise<boolean>}
 */
export const checkConnection = async () => {
  try {
    // We use 'categories' table for the connection check
    const { error } = await supabase.from('categories').select('count', { count: 'exact', head: true }).limit(1)
    if (error) throw error
    return true
  } catch (err) {
    console.error('Supabase connection check failed:', err)
    return false
  }
}
