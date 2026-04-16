import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import { AuthProvider } from './hooks/useAuth'
import ProtectedRoute from './components/ProtectedRoute'
import AdminLayout from './layouts/AdminLayout'
import ConnectionValidator from './components/ConnectionValidator'

// Pages
import Dashboard from './pages/Dashboard/Dashboard'
import Hotels from './pages/Hotels/Hotels'
import Rooms from './pages/Rooms/Rooms'
import Bookings from './pages/Bookings/Bookings'
import Users from './pages/Users/Users'
import Login from './pages/Login'
import Unauthorized from './pages/Unauthorized'

function App() {
  return (
    <ConnectionValidator>
      <AuthProvider>
        <BrowserRouter>
          <Toaster position="top-right" />
          <Routes>
            {/* Public Routes */}
            <Route path="/login" element={<Login />} />
            <Route path="/unauthorized" element={<Unauthorized />} />

            {/* Protected Admin Routes */}
            <Route element={<ProtectedRoute allowedRoles={['admin']} />}>
              <Route element={<AdminLayout />}>
                <Route path="/" element={<Dashboard />} />
                <Route path="/hotels" element={<Hotels />} />
                <Route path="/rooms" element={<Rooms />} />
                <Route path="/bookings" element={<Bookings />} />
                <Route path="/users" element={<Users />} />
              </Route>
            </Route>

            {/* Catch-all */}
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </BrowserRouter>
      </AuthProvider>
    </ConnectionValidator>
  )
}

export default App
