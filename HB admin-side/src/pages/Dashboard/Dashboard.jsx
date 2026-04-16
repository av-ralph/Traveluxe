import { useEffect, useState } from 'react'
import { supabase } from '../../lib/supabase'
import { 
  Hotel, 
  BedDouble, 
  CalendarCheck, 
  Users,
  TrendingUp,
  ArrowUpRight,
  ArrowDownRight
} from 'lucide-react'
import { 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  ResponsiveContainer,
  LineChart,
  Line,
  AreaChart,
  Area
} from 'recharts'
import { toast } from 'react-hot-toast'

const StatCard = ({ title, value, icon: Icon, trend, trendValue }) => (
  <div className="rounded-xl bg-white p-6 shadow-sm border border-gray-100 transition-all hover:shadow-md">
    <div className="flex items-center justify-between">
      <div>
        <p className="text-sm font-medium text-gray-500 uppercase tracking-wider">{title}</p>
        <p className="mt-2 text-3xl font-bold text-gray-900">{value}</p>
      </div>
      <div className="rounded-lg bg-primary-50 p-3 text-primary-600">
        <Icon size={24} />
      </div>
    </div>
    {trend && (
      <div className="mt-4 flex items-center gap-1 text-sm">
        {trend === 'up' ? (
          <span className="flex items-center text-green-600">
            <ArrowUpRight size={16} className="mr-1" />
            {trendValue}%
          </span>
        ) : (
          <span className="flex items-center text-red-600">
            <ArrowDownRight size={16} className="mr-1" />
            {trendValue}%
          </span>
        )}
        <span className="text-gray-500 ml-1 text-xs font-normal">from last month</span>
      </div>
    )}
  </div>
)

const Dashboard = () => {
  const [stats, setStats] = useState({
    hotels: 0,
    rooms: 0,
    bookings: 0,
    users: 0
  })
  const [recentBookings, setRecentBookings] = useState([])
  const [chartData, setChartData] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchDashboardData()
  }, [])

  const fetchDashboardData = async () => {
    try {
      setLoading(true)
      
      console.log('Fetching dashboard counts...')
      // Fetch counts individually to identify which one fails
      const categoryRes = await supabase.from('categories').select('*', { count: 'exact', head: true })
      if (categoryRes.error) console.error('Categories count error:', categoryRes.error)
      
      const roomRes = await supabase.from('rooms').select('*', { count: 'exact', head: true })
      if (roomRes.error) console.error('Rooms count error:', roomRes.error)
      
      const bookingRes = await supabase.from('bookings').select('*', { count: 'exact', head: true })
      if (bookingRes.error) console.error('Bookings count error:', bookingRes.error)
      
      const userRes = await supabase.from('users').select('*', { count: 'exact', head: true })
      if (userRes.error) console.error('Users count error:', userRes.error)

      setStats({
        hotels: categoryRes.count || 0, // Using categories as "hotels" context
        rooms: roomRes.count || 0,
        bookings: bookingRes.count || 0,
        users: userRes.count || 0
      })

      console.log('Fetching recent bookings...')
      const { data: bookingsData, error: bookingsError } = await supabase
        .from('bookings')
        .select(`
          id,
          check_in,
          check_out,
          status,
          total_price,
          rooms:room_id (name, categories:category_id (name))
        `)
        .order('created_at', { ascending: false })
        .limit(5)

      if (bookingsError) {
        console.error('Recent bookings fetch error details:', bookingsError)
        // Try a simpler query if the relational one fails
        const { data: simpleBookings, error: simpleError } = await supabase
          .from('bookings')
          .select('*')
          .order('created_at', { ascending: false })
          .limit(5)
        
        if (simpleError) throw simpleError
        setRecentBookings(simpleBookings || [])
      } else {
        // Get unique user_ids
        const userIds = [...new Set(bookingsData.map(b => b.user_id).filter(id => id))]

        // Fetch users
        const { data: usersData, error: usersError } = await supabase
          .from('users')
          .select('auth_id, name, email')
          .in('auth_id', userIds)

        if (usersError) {
          console.error('Users fetch error:', usersError)
          setRecentBookings(bookingsData)
        } else {
          // Map users to bookings
          const usersMap = usersData.reduce((map, user) => {
            map[user.auth_id] = user
            return map
          }, {})

          const bookingsWithUsers = bookingsData.map(booking => ({
            ...booking,
            users: usersMap[booking.user_id] || { name: 'Unknown', email: '' }
          }))

          setRecentBookings(bookingsWithUsers)
        }
      }

      // Dummy chart data for visualization
      setChartData([
        { name: 'Mon', bookings: 40 },
        { name: 'Tue', bookings: 30 },
        { name: 'Wed', bookings: 60 },
        { name: 'Thu', bookings: 45 },
        { name: 'Fri', bookings: 75 },
        { name: 'Sat', bookings: 90 },
        { name: 'Sun', bookings: 85 },
      ])

    } catch (error) {
      console.error('Error fetching dashboard data:', error)
      toast.error('Failed to load dashboard data')
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="flex h-[calc(100vh-200px)] items-center justify-center">
        <div className="h-12 w-12 animate-spin rounded-full border-4 border-primary-500 border-t-transparent"></div>
      </div>
    )
  }

  return (
    <div className="space-y-8 animate-in fade-in duration-500">
      <div className="flex flex-col gap-2">
        <h1 className="text-3xl font-bold tracking-tight text-gray-900">Dashboard Overview</h1>
        <p className="text-gray-500">Real-time performance metrics for your hotel network.</p>
      </div>
      
      {/* Summary Cards */}
      <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard 
          title="Total Hotels" 
          value={stats.hotels} 
          icon={Hotel} 
          trend="up" 
          trendValue="12"
        />
        <StatCard 
          title="Total Rooms" 
          value={stats.rooms} 
          icon={BedDouble} 
          trend="up" 
          trendValue="8"
        />
        <StatCard 
          title="Total Bookings" 
          value={stats.bookings} 
          icon={CalendarCheck} 
          trend="down" 
          trendValue="3"
        />
        <StatCard 
          title="Total Users" 
          value={stats.users} 
          icon={Users} 
          trend="up" 
          trendValue="24"
        />
      </div>

      <div className="grid grid-cols-1 gap-8 lg:grid-cols-3">
        {/* Analytics Chart */}
        <div className="lg:col-span-2 rounded-xl bg-white p-6 shadow-sm border border-gray-100">
          <div className="flex items-center justify-between mb-6">
            <h3 className="text-lg font-bold text-gray-900">Bookings Analytics</h3>
            <div className="flex items-center gap-2 text-sm text-gray-500">
              <span className="h-3 w-3 rounded-full bg-primary-500"></span>
              Daily Bookings
            </div>
          </div>
          <div className="h-[300px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={chartData}>
                <defs>
                  <linearGradient id="colorBookings" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#536d94" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#536d94" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#f3f4f6" />
                <XAxis 
                  dataKey="name" 
                  axisLine={false} 
                  tickLine={false} 
                  tick={{ fill: '#9ca3af', fontSize: 12 }}
                  dy={10}
                />
                <YAxis 
                  axisLine={false} 
                  tickLine={false} 
                  tick={{ fill: '#9ca3af', fontSize: 12 }}
                />
                <Tooltip 
                  contentStyle={{ 
                    backgroundColor: '#fff', 
                    borderRadius: '8px', 
                    border: 'none', 
                    boxShadow: '0 4px 6px -1px rgb(0 0 0 / 0.1)' 
                  }} 
                />
                <Area 
                  type="monotone" 
                  dataKey="bookings" 
                  stroke="#536d94" 
                  strokeWidth={3}
                  fillOpacity={1} 
                  fill="url(#colorBookings)" 
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Recent Activity / Mini Sidebar info */}
        <div className="rounded-xl bg-white p-6 shadow-sm border border-gray-100">
          <h3 className="text-lg font-bold text-gray-900 mb-6">System Status</h3>
          <div className="space-y-6">
            <div className="flex items-start gap-4">
              <div className="mt-1 h-2 w-2 rounded-full bg-green-500"></div>
              <div>
                <p className="text-sm font-semibold text-gray-900">Database Connection</p>
                <p className="text-xs text-gray-500">Connected and operational</p>
              </div>
            </div>
            <div className="flex items-start gap-4">
              <div className="mt-1 h-2 w-2 rounded-full bg-green-500"></div>
              <div>
                <p className="text-sm font-semibold text-gray-900">Auth Service</p>
                <p className="text-xs text-gray-500">Service is online</p>
              </div>
            </div>
            <div className="flex items-start gap-4">
              <div className="mt-1 h-2 w-2 rounded-full bg-blue-500"></div>
              <div>
                <p className="text-sm font-semibold text-gray-900">Storage Service</p>
                <p className="text-xs text-gray-500">Ready for uploads</p>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Recent Bookings Table */}
      <div className="rounded-xl bg-white shadow-sm border border-gray-100 overflow-hidden">
        <div className="flex items-center justify-between px-6 py-4 border-b border-gray-100">
          <h3 className="text-lg font-bold text-gray-900">Recent Bookings</h3>
          <button className="text-sm font-medium text-primary-600 hover:text-primary-700">View All</button>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left">
            <thead>
              <tr className="bg-gray-50 text-xs font-semibold uppercase tracking-wider text-gray-500">
                <th className="px-6 py-4">Guest</th>
                <th className="px-6 py-4">Hotel / Room</th>
                <th className="px-6 py-4">Check In - Out</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4">Price</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {recentBookings.length > 0 ? (
                recentBookings.map((booking) => (
                  <tr key={booking.id} className="hover:bg-gray-50 transition-colors">
                    <td className="px-6 py-4">
                      <div className="font-medium text-gray-900">{booking.users?.name}</div>
                      <div className="text-xs text-gray-500">{booking.users?.email}</div>
                    </td>
                    <td className="px-6 py-4">
                      <div className="text-sm text-gray-900 font-medium">{booking.rooms?.categories?.name}</div>
                      <div className="text-xs text-gray-500">{booking.rooms?.name}</div>
                    </td>
                    <td className="px-6 py-4 text-sm text-gray-500">
                      {new Date(booking.check_in).toLocaleDateString()} - {new Date(booking.check_out).toLocaleDateString()}
                    </td>
                    <td className="px-6 py-4">
                      <span className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${
                        booking.status === 'confirmed' ? "bg-green-100 text-green-800" :
                        booking.status === 'pending' ? "bg-yellow-100 text-yellow-800" :
                        "bg-red-100 text-red-800"
                      }`}>
                        {booking.status}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-sm font-semibold text-gray-900">
                      ₱{booking.total_price}
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="5" className="px-6 py-10 text-center text-gray-500 italic">
                    No recent bookings found.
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

export default Dashboard
