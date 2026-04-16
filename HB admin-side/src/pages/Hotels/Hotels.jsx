import { useEffect, useState } from 'react'
import { supabase } from '../../lib/supabase'
import { 
  Plus, 
  Search, 
  Edit2,
  Trash2, 
  MapPin, 
  Building2,
  Loader2,
  X,
  Calendar,
  CheckCircle2,
  XCircle,
  AlertCircle,
  ToggleLeft,
  ToggleRight
} from 'lucide-react'
import { toast } from 'react-hot-toast'

const Hotels = () => {
  const [categories, setCategories] = useState([])
  const [rooms, setRooms] = useState([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState('')
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [currentCategory, setCurrentCategory] = useState(null)
  const [submitting, setSubmitting] = useState(false)

  // Availability modal state
  const [isAvailModalOpen, setIsAvailModalOpen] = useState(false)
  const [selectedRoom, setSelectedRoom] = useState(null)
  const [bookings, setBookings] = useState([])
  const [loadingAvail, setLoadingAvail] = useState(false)

  // Form state
  const [formData, setFormData] = useState({
    name: '',
    description: ''
  })

  useEffect(() => {
    fetchData()
  }, [])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [catRes, roomsRes] = await Promise.all([
        supabase.from('categories').select('*').order('name'),
        supabase.from('rooms').select('*, categories:category_id(name)').order('name')
      ])

      if (catRes.error) throw catRes.error
      if (roomsRes.error) throw roomsRes.error

      setCategories(catRes.data || [])
      setRooms(roomsRes.data || [])
    } catch (error) {
      toast.error('Failed to load data')
      console.error(error)
    } finally {
      setLoading(false)
    }
  }

  const toggleRoomAvailability = async (roomId, currentStatus) => {
    try {
      const { error } = await supabase
        .from('rooms')
        .update({ is_available: !currentStatus })
        .eq('id', roomId)

      if (error) throw error

      setRooms(rooms.map(r => r.id === roomId ? { ...r, is_available: !currentStatus } : r))
      toast.success(`Room marked as ${!currentStatus ? 'Available' : 'Fully Booked'}`)
    } catch (error) {
      toast.error('Failed to update availability')
    }
  }

  const fetchRoomAvailability = async (room) => {
    try {
      setLoadingAvail(true)
      setSelectedRoom(room)
      setIsAvailModalOpen(true)

      const { data, error } = await supabase
        .from('bookings')
        .select('*, users:user_id(name, email)')
        .eq('room_id', room.id)
        .neq('status', 'cancelled')
        .order('check_in', { ascending: true })

      if (error) throw error
      setBookings(data || [])
    } catch (error) {
      toast.error('Failed to load availability')
      console.error(error)
    } finally {
      setLoadingAvail(false)
    }
  }

  const handleOpenModal = (category = null) => {
    if (category) {
      setCurrentCategory(category)
      setFormData({
        name: category.name,
        description: category.description || ''
      })
    } else {
      setCurrentCategory(null)
      setFormData({
        name: '',
        description: ''
      })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setCurrentCategory(null)
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setSubmitting(true)

    try {
      if (currentCategory) {
        const { error } = await supabase
          .from('categories')
          .update(formData)
          .eq('id', currentCategory.id)

        if (error) throw error
        toast.success('Category updated successfully')
      } else {
        const { error } = await supabase
          .from('categories')
          .insert([formData])

        if (error) throw error
        toast.success('Category added successfully')
      }

      handleCloseModal()
      fetchData()
    } catch (error) {
      toast.error(error.message || 'An error occurred')
    } finally {
      setSubmitting(false)
    }
  }

  const handleDelete = async (id) => {
    if (!confirm('Are you sure you want to delete this category?')) return

    try {
      const { error } = await supabase
        .from('categories')
        .delete()
        .eq('id', id)

      if (error) throw error
      toast.success('Category deleted successfully')
      fetchData()
    } catch (error) {
      toast.error('Failed to delete category. Ensure no rooms are linked to it.')
    }
  }

  const getStatusColor = (checkIn, checkOut) => {
    const now = new Date()
    const start = new Date(checkIn)
    const end = new Date(checkOut)

    if (now >= start && now <= end) return 'text-orange-600 bg-orange-50 border-orange-100'
    if (now > end) return 'text-gray-500 bg-gray-50 border-gray-100'
    return 'text-green-600 bg-green-50 border-green-100'
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Hotel Inventory & Categories</h1>
          <p className="text-sm text-gray-500">Manage room categories and monitor live room availability.</p>
        </div>
        <button 
          onClick={() => handleOpenModal()}
          className="flex items-center justify-center gap-2 rounded-lg bg-primary-600 px-4 py-2 text-sm font-medium text-white hover:bg-primary-700 transition-colors"
        >
          <Plus size={18} />
          Add Category
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        {/* Categories Section */}
        <div className="lg:col-span-1 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-lg font-semibold text-gray-900">Room Categories</h2>
            <span className="text-xs font-medium text-gray-500 bg-gray-100 px-2 py-1 rounded-full">
              {categories.length} Total
            </span>
          </div>

          <div className="space-y-3">
            {loading ? (
              <div className="flex justify-center py-8"><Loader2 className="animate-spin text-primary-500" /></div>
            ) : categories.map(cat => (
              <div key={cat.id} className="bg-white p-4 rounded-xl border border-gray-100 shadow-sm flex items-center justify-between group hover:border-primary-200 transition-all">
                <div>
                  <h3 className="font-medium text-gray-900">{cat.name}</h3>
                  <p className="text-xs text-gray-500 line-clamp-1">{cat.description || 'No description'}</p>
                </div>
                <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                  <button onClick={() => handleOpenModal(cat)} className="p-1.5 text-gray-400 hover:text-primary-600"><Edit2 size={14} /></button>
                  <button onClick={() => handleDelete(cat.id)} className="p-1.5 text-gray-400 hover:text-red-600"><Trash2 size={14} /></button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Availability Monitor Section */}
        <div className="lg:col-span-2 space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <h2 className="text-lg font-semibold text-gray-900">Room Availability Monitor</h2>
            <div className="relative w-full sm:w-64">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" size={16} />
              <input
                type="text"
                placeholder="Filter rooms..."
                className="w-full pl-10 pr-4 py-2 text-sm border border-gray-200 rounded-lg focus:outline-none focus:ring-1 focus:ring-primary-500"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
          </div>

          <div className="bg-white rounded-xl border border-gray-100 shadow-sm overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead>
                  <tr className="bg-gray-50 text-xs font-semibold uppercase text-gray-500 border-b border-gray-100">
                    <th className="px-6 py-4">Room Name</th>
                    <th className="px-6 py-4 text-center">Status</th>
                    <th className="px-6 py-4 text-center">Admin Toggle</th>
                    <th className="px-6 py-4 text-right">Details</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {rooms.filter(r => r.name.toLowerCase().includes(searchTerm.toLowerCase())).map(room => (
                    <tr key={room.id} className="hover:bg-gray-50/50 transition-colors">
                      <td className="px-6 py-4 font-medium text-gray-900">{room.name}</td>
                      <td className="px-6 py-4 text-center">
                        {room.is_available ? (
                          <span className="bg-green-100 text-green-700 px-2.5 py-1 rounded-full text-[11px] font-bold border border-green-200">AVAILABLE</span>
                        ) : (
                          <span className="bg-red-100 text-red-700 px-2.5 py-1 rounded-full text-[11px] font-bold border border-red-200">FULLY BOOKED</span>
                        )}
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex justify-center">
                          <button
                            onClick={() => toggleRoomAvailability(room.id, room.is_available)}
                            className={`flex items-center gap-2 transition-all ${room.is_available ? 'text-primary-600' : 'text-gray-400'}`}
                          >
                            {room.is_available ? <ToggleRight size={32} /> : <ToggleLeft size={32} />}
                          </button>
                        </div>
                      </td>
                      <td className="px-6 py-4 text-right">
                        <button
                          onClick={() => fetchRoomAvailability(room)}
                          className="text-primary-600 hover:text-primary-700 font-semibold inline-flex items-center gap-1"
                        >
                          <Calendar size={14} />
                          Monitor
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>

      {/* Category Modal */}
      {isModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
          <div className="w-full max-w-md rounded-2xl bg-white shadow-2xl animate-in zoom-in duration-200">
            <div className="flex items-center justify-between border-b border-gray-100 px-6 py-4">
              <h2 className="text-xl font-bold text-gray-900">
                {currentCategory ? 'Edit Category' : 'Add New Category'}
              </h2>
              <button onClick={handleCloseModal} className="p-2 text-gray-400 hover:text-gray-600"><X size={20} /></button>
            </div>
            <form onSubmit={handleSubmit} className="p-6 space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Name</label>
                <input
                  type="text"
                  required
                  className="w-full rounded-lg border border-gray-300 px-4 py-2 text-sm focus:ring-1 focus:ring-primary-500 outline-none"
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Description</label>
                <textarea
                  className="w-full rounded-lg border border-gray-300 px-4 py-2 text-sm focus:ring-1 focus:ring-primary-500 outline-none"
                  rows={3}
                  value={formData.description}
                  onChange={(e) => setFormData({...formData, description: e.target.value})}
                />
              </div>
              <div className="flex justify-end gap-3 pt-4">
                <button type="button" onClick={handleCloseModal} className="px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 rounded-lg">Cancel</button>
                <button type="submit" disabled={submitting} className="bg-primary-600 text-white px-6 py-2 text-sm font-medium rounded-lg hover:bg-primary-700 disabled:opacity-50">
                  {submitting ? <Loader2 className="animate-spin" size={18} /> : (currentCategory ? 'Update' : 'Create')}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Availability Modal */}
      {isAvailModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
          <div className="w-full max-w-2xl rounded-2xl bg-white shadow-2xl animate-in zoom-in duration-200">
            <div className="flex items-center justify-between border-b border-gray-100 px-6 py-4">
              <div>
                <h2 className="text-xl font-bold text-gray-900">Availability: {selectedRoom?.name}</h2>
                <p className="text-xs text-gray-500">Upcoming and current reservations</p>
              </div>
              <button onClick={() => setIsAvailModalOpen(false)} className="p-2 text-gray-400 hover:text-gray-600"><X size={20} /></button>
            </div>
            <div className="p-6 max-h-[60vh] overflow-y-auto">
              {loadingAvail ? (
                <div className="flex justify-center py-12"><Loader2 className="animate-spin text-primary-500" size={32} /></div>
              ) : bookings.length > 0 ? (
                <div className="space-y-4">
                  {bookings.map(booking => (
                    <div key={booking.id} className="flex items-center justify-between p-4 rounded-xl border border-gray-100 bg-gray-50/50">
                      <div className="flex items-center gap-4">
                        <div className="h-10 w-10 rounded-full bg-white border border-gray-200 flex items-center justify-center text-primary-600 font-bold">
                          {booking.users?.name?.charAt(0).toUpperCase()}
                        </div>
                        <div>
                          <p className="font-semibold text-gray-900">{booking.users?.name}</p>
                          <div className="flex items-center gap-2 text-xs text-gray-500">
                            <Calendar size={12} />
                            {new Date(booking.check_in).toLocaleDateString()} - {new Date(booking.check_out).toLocaleDateString()}
                          </div>
                        </div>
                      </div>
                      <span className={`px-3 py-1 rounded-full text-xs font-bold border ${getStatusColor(booking.check_in, booking.check_out)}`}>
                        {new Date() >= new Date(booking.check_in) && new Date() <= new Date(booking.check_out) ? 'OCCUPIED' : 'UPCOMING'}
                      </span>
                    </div>
                  ))}
                </div>
              ) : (
                <div className="flex flex-col items-center justify-center py-12 text-gray-500">
                  <CheckCircle2 size={48} className="text-green-500 mb-4 opacity-20" />
                  <p className="text-lg font-medium">Room is currently free</p>
                  <p className="text-sm">No active or future bookings found.</p>
                </div>
              )}
            </div>
            <div className="p-6 border-t border-gray-100 bg-gray-50 rounded-b-2xl">
              <div className="flex items-start gap-3">
                <AlertCircle size={18} className="text-primary-600 mt-0.5" />
                <p className="text-xs text-gray-600 leading-relaxed">
                  Availability is calculated based on confirmed reservations. Cancelled bookings are not shown here.
                  Dates shown are inclusive of check-in and check-out days.
                </p>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

export default Hotels
