import { useEffect, useState } from 'react'
import { supabase } from '../../lib/supabase'
import { 
  Search, 
  User as UserIcon, 
  Mail, 
  Shield, 
  ShieldAlert,
  Loader2,
  Check
} from 'lucide-react'
import { toast } from 'react-hot-toast'
import { clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

function cn(...inputs) {
  return twMerge(clsx(inputs))
}

const Users = () => {
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState('')
  const [updatingId, setUpdatingId] = useState(null)

  useEffect(() => {
    fetchUsers()
  }, [])

  const fetchUsers = async () => {
    try {
      setLoading(true)
      const { data, error } = await supabase
        .from('users')
        .select('*')
        .order('name')

      if (error) throw error
      setUsers(data || [])
    } catch (error) {
      toast.error('Failed to load users')
      console.error(error)
    } finally {
      setLoading(false)
    }
  }

  const toggleAdminStatus = async (userId, currentStatus) => {
    const newStatus = !currentStatus
    
    if (!confirm(`Are you sure you want to ${newStatus ? 'grant' : 'revoke'} administrator privileges for this user?`)) return

    try {
      setUpdatingId(userId)
      const { error } = await supabase
        .from('users')
        .update({ is_admin: newStatus })
        .eq('id', userId)

      if (error) throw error
      toast.success(`User admin status updated successfully`)
      fetchUsers()
    } catch (error) {
      toast.error('Failed to update user admin status')
    } finally {
      setUpdatingId(null)
    }
  }

  const filteredUsers = users.filter(user => 
    user.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    user.email?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Users Management</h1>
        <p className="text-sm text-gray-500">Manage system users and their access levels.</p>
      </div>

      {/* Search */}
      <div className="flex items-center gap-4 rounded-xl bg-white p-4 shadow-sm border border-gray-100">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
          <input
            type="text"
            placeholder="Search users by name or email..."
            className="w-full rounded-lg border border-gray-200 bg-gray-50 pl-10 pr-4 py-2 text-sm focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
      </div>

      {/* Users Table */}
      <div className="rounded-xl bg-white shadow-sm border border-gray-100 overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left">
            <thead>
              <tr className="bg-gray-50 text-xs font-semibold uppercase tracking-wider text-gray-500">
                <th className="px-6 py-4">User</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4">Admin Status</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {loading ? (
                <tr>
                  <td colSpan="4" className="px-6 py-10 text-center">
                    <Loader2 className="mx-auto h-8 w-8 animate-spin text-primary-500" />
                  </td>
                </tr>
              ) : filteredUsers.length > 0 ? (
                filteredUsers.map((user) => (
                  <tr key={user.id} className="hover:bg-gray-50 transition-colors">
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 flex-shrink-0 rounded-full bg-primary-100 flex items-center justify-center text-primary-600 overflow-hidden">
                          {user.profile_url ? (
                            <img src={user.profile_url} alt={user.name} className="h-full w-full object-cover" />
                          ) : (
                            <UserIcon size={20} />
                          )}
                        </div>
                        <div>
                          <div className="text-sm font-medium text-gray-900">{user.name || 'N/A'}</div>
                          <div className="flex items-center gap-1 text-xs text-gray-500">
                            <Mail size={12} />
                            {user.email}
                          </div>
                        </div>
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      <span className={cn(
                        "inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium",
                        user.status?.toLowerCase() === 'active' ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"
                      )}>
                        {user.status || 'inactive'}
                      </span>
                    </td>
                    <td className="px-6 py-4">
                      {user.is_admin === true ? (
                        <span className="inline-flex items-center gap-1 rounded-full bg-purple-100 px-2.5 py-0.5 text-xs font-medium text-purple-800">
                          <ShieldAlert size={12} />
                          Administrator
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 rounded-full bg-gray-100 px-2.5 py-0.5 text-xs font-medium text-gray-800">
                          <Shield size={12} />
                          Standard User
                        </span>
                      )}
                    </td>
                    <td className="px-6 py-4 text-right">
                      <button
                        onClick={() => toggleAdminStatus(user.id, user.is_admin)}
                        disabled={updatingId === user.id}
                        className={cn(
                          "inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-medium transition-colors",
                          user.is_admin === true 
                            ? "text-red-600 hover:bg-red-50" 
                            : "text-primary-600 hover:bg-primary-50"
                        )}
                      >
                        {updatingId === user.id ? (
                          <Loader2 size={14} className="animate-spin" />
                        ) : user.is_admin === true ? (
                          'Revoke Admin'
                        ) : (
                          'Make Admin'
                        )}
                      </button>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="4" className="px-6 py-10 text-center text-gray-500">
                    No users found.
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

export default Users
