import { useEffect, useState } from 'react'
import { supabase } from '../../lib/supabase'
import { 
  Search, 
  Calendar, 
  User, 
  CheckCircle2,
  Clock, 
  XCircle,
  Loader2,
  Filter
} from 'lucide-react'
import { toast } from 'react-hot-toast'

const Bookings = () => {
  const [bookings, setBookings] = useState([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState('')
  const [statusFilter, setStatusFilter] = useState('all')

  useEffect(() => {
    fetchBookings()
  }, [])

  const fetchBookings = async () => {
    try {
      setLoading(true)
      console.log('Fetching bookings...')

      // Fetch bookings with rooms join
      const { data: bookingsData, error: bookingsError } = await supabase
        .from('bookings')
        .select(`
          *,
          rooms (
            name,
            location,
            categories:category_id (name)
          )
        `)
        .order('created_at', { ascending: false })

      if (bookingsError) throw bookingsError

      // Get unique user_ids
      const userIds = [...new Set(bookingsData.map(b => b.user_id).filter(id => id))]

      // Fetch users
      const { data: usersData, error: usersError } = await supabase
        .from('users')
        .select('auth_id, name, email')
        .in('auth_id', userIds)

      if (usersError) throw usersError

      // Map users to bookings
      const usersMap = usersData.reduce((map, user) => {
        map[user.auth_id] = user
        return map
      }, {})

      const bookingsWithUsers = bookingsData.map(booking => ({
        ...booking,
        users: usersMap[booking.user_id] || { name: 'Unknown', email: '' }
      }))

      setBookings(bookingsWithUsers)
    } catch (_error) {
      toast.error('Failed to load bookings')
      console.error('Failed to load bookings:', _error)
    } finally {
      setLoading(false)
    }
  }

  const updateBookingStatus = async (id, status) => {
    try {
      const { error } = await supabase
        .from('bookings')
        .update({ status })
        .eq('id', id)

      if (error) throw error
      toast.success(`Booking ${status} successfully`)
      fetchBookings()
    } catch (_error) {
      toast.error('Failed to update status')
      console.error('Failed to update booking status:', _error)
    }
  }

  const filteredBookings = bookings.filter(booking => {
    const guestName = booking.users?.name?.toLowerCase() || ''
    const guestEmail = booking.users?.email?.toLowerCase() || ''
    const roomName = booking.rooms?.name?.toLowerCase() || ''
    const search = searchTerm.toLowerCase()

    const matchesSearch =
      guestName.includes(search) ||
      guestEmail.includes(search) ||
      roomName.includes(search)
    
    const matchesStatus = statusFilter === 'all' || booking.status === statusFilter

    return matchesSearch && matchesStatus
  })

  const getStatusBadge = (status) => {
    switch (status) {
      case 'confirmed':
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-green-100 px-2.5 py-0.5 text-xs font-medium text-green-800">
            <CheckCircle2 size={12} />
            Confirmed
          </span>
        )
      case 'pending':
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-yellow-100 px-2.5 py-0.5 text-xs font-medium text-yellow-800">
            <Clock size={12} />
            Pending
          </span>
        )
      case 'cancelled':
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-red-100 px-2.5 py-0.5 text-xs font-medium text-red-800">
            <XCircle size={12} />
            Cancelled
          </span>
        )
      default:
        return (
          <span className="inline-flex items-center rounded-full bg-gray-100 px-2.5 py-0.5 text-xs font-medium text-gray-800">
            {status}
          </span>
        )
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-end">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Bookings Management</h1>
          <p className="text-sm text-gray-500">Monitor and manage all guest reservations.</p>
        </div>
        <button
          onClick={fetchBookings}
          className="text-sm text-primary-600 hover:text-primary-700 font-medium"
        >
          Refresh Data
        </button>
      </div>

      {/* Filters */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center rounded-xl bg-white p-4 shadow-sm border border-gray-100">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
          <input
            type="text"
            placeholder="Search by guest or room..."
            className="w-full rounded-lg border border-gray-200 bg-gray-50 pl-10 pr-4 py-2 text-sm focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        <div className="flex items-center gap-2">
          <Filter size={16} className="text-gray-400" />
          <select
            className="rounded-lg border border-gray-200 bg-gray-50 px-3 py-2 text-sm focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="all">All Statuses</option>
            <option value="pending">Pending</option>
            <option value="confirmed">Confirmed</option>
            <option value="cancelled">Cancelled</option>
          </select>
        </div>
      </div>

      {/* Bookings Table */}
      <div className="rounded-xl bg-white shadow-sm border border-gray-100 overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left">
            <thead>
              <tr className="bg-gray-50 text-xs font-semibold uppercase tracking-wider text-gray-500">
                <th className="px-6 py-4">Guest</th>
                <th className="px-6 py-4">Room & Location</th>
                <th className="px-6 py-4">Check In - Out</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4">Amount</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {loading ? (
                <tr>
                  <td colSpan="6" className="px-6 py-10 text-center">
                    <Loader2 className="mx-auto h-8 w-8 animate-spin text-primary-500" />
                  </td>
                </tr>
              ) : filteredBookings.length > 0 ? (
                filteredBookings.map((booking) => (
                  <tr key={booking.id} className="hover:bg-gray-50 transition-colors">
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-8 w-8 flex-shrink-0 rounded-full bg-primary-100 flex items-center justify-center text-primary-600">
                          <User size={16} />
                        </div>
                        <div>
                          <div className="text-sm font-medium text-gray-900">{booking.users?.name || 'Guest'}</div>
                          <div className="text-xs text-gray-500">{booking.users?.email}</div>
                        </div>
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      <div className="text-sm font-medium text-gray-900">{booking.rooms?.name}</div>
                      <div className="text-xs text-gray-500">{booking.rooms?.location} • {booking.rooms?.categories?.name}</div>
                    </td>
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-1.5 text-xs text-gray-600">
                        <Calendar size={14} className="text-gray-400" />
                        {new Date(booking.check_in).toLocaleDateString()} - {new Date(booking.check_out).toLocaleDateString()}
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      {getStatusBadge(booking.status)}
                    </td>
                    <td className="px-6 py-4">
                      <div className="text-sm font-bold text-gray-900">₱{booking.total_price}</div>
                    </td>
                    <td className="px-6 py-4 text-right">
                      <div className="flex justify-end gap-2">
                        {booking.status === 'pending' && (
                          <>
                            <button 
                              onClick={() => updateBookingStatus(booking.id, 'confirmed')}
                              className="rounded-lg bg-green-50 px-2 py-1 text-xs font-semibold text-green-700 hover:bg-green-100 transition-colors"
                            >
                              Confirm
                            </button>
                            <button 
                              onClick={() => updateBookingStatus(booking.id, 'cancelled')}
                              className="rounded-lg bg-red-50 px-2 py-1 text-xs font-semibold text-red-700 hover:bg-red-100 transition-colors"
                            >
                              Cancel
                            </button>
                          </>
                        )}
                        {booking.status === 'confirmed' && (
                          <button 
                            onClick={() => updateBookingStatus(booking.id, 'cancelled')}
                            className="rounded-lg bg-red-50 px-2 py-1 text-xs font-semibold text-red-700 hover:bg-red-100 transition-colors"
                          >
                            Cancel
                          </button>
                        )}
                        {booking.status === 'cancelled' && (
                          <button 
                            onClick={() => updateBookingStatus(booking.id, 'pending')}
                            className="rounded-lg bg-gray-50 px-2 py-1 text-xs font-semibold text-gray-700 hover:bg-gray-100 transition-colors"
                          >
                            Set to Pending
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="6" className="px-6 py-10 text-center text-gray-500">
                    No bookings found matching your criteria.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  )
}

export default Bookings
