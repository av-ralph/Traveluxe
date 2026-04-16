import { NavLink } from 'react-router-dom'
import { 
  LayoutDashboard, 
  Hotel, 
  BedDouble, 
  CalendarCheck, 
  Users, 
  ChevronLeft,
  ChevronRight,
  LogOut
} from 'lucide-react'
import { useAuth } from '../hooks/useAuth'
import { clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

function cn(...inputs) {
  return twMerge(clsx(inputs))
}

const Sidebar = ({ isCollapsed, setIsCollapsed }) => {
  const { signOut } = useAuth()

  const navItems = [
    { name: 'Dashboard', icon: LayoutDashboard, path: '/' },
    { name: 'Categories', icon: Hotel, path: '/hotels' },
    { name: 'Rooms', icon: BedDouble, path: '/rooms' },
    { name: 'Bookings', icon: CalendarCheck, path: '/bookings' },
    { name: 'Users', icon: Users, path: '/users' },
  ]

  return (
    <aside 
      className={cn(
        "fixed left-0 top-0 z-40 h-screen bg-white border-r border-gray-200 transition-all duration-300 ease-in-out",
        isCollapsed ? "w-20" : "w-64"
      )}
    >
      <div className="flex h-16 items-center justify-between px-6 py-4">
        {!isCollapsed && (
          <span className="text-xl font-bold tracking-tight text-primary-900">
            HB Admin
          </span>
        )}
        <button 
          onClick={() => setIsCollapsed(!isCollapsed)}
          className="rounded-lg p-1.5 text-gray-500 hover:bg-gray-100 focus:outline-none"
        >
          {isCollapsed ? <ChevronRight size={20} /> : <ChevronLeft size={20} />}
        </button>
      </div>

      <nav className="mt-6 flex flex-col gap-2 px-3">
        {navItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) => cn(
              "flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
              isActive 
                ? "bg-primary-50 text-primary-600" 
                : "text-gray-600 hover:bg-gray-50 hover:text-gray-900",
              isCollapsed && "justify-center"
            )}
          >
            <item.icon size={20} className={cn(isCollapsed ? "" : "min-w-[20px]")} />
            {!isCollapsed && <span>{item.name}</span>}
          </NavLink>
        ))}
      </nav>

      <div className="absolute bottom-4 w-full px-3">
        <button
          onClick={signOut}
          className={cn(
            "flex w-full items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium text-red-600 transition-colors hover:bg-red-50",
            isCollapsed && "justify-center"
          )}
        >
          <LogOut size={20} className={cn(isCollapsed ? "" : "min-w-[20px]")} />
          {!isCollapsed && <span>Sign Out</span>}
        </button>
      </div>
    </aside>
  )
}

export default Sidebar
