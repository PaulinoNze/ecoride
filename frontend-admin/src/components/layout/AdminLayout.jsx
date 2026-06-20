import { Outlet, NavLink, useNavigate } from 'react-router-dom'
import { useAuth } from '../../context/AuthContext'
import {
  LayoutDashboard, Bike, Users, BarChart3, Bell,
  LogOut, Menu, X, Leaf
} from 'lucide-react'
import { useState } from 'react'

const navItems = [
  { to: '/dashboard', icon: LayoutDashboard, label: 'Dashboard' },
  { to: '/fleet',     icon: Bike,            label: 'Fleet' },
  { to: '/users',     icon: Users,           label: 'Users' },
  { to: '/analytics', icon: BarChart3,       label: 'Analytics' },
  { to: '/alerts',    icon: Bell,            label: 'Alerts' },
]

export default function AdminLayout() {
  const { user, logout } = useAuth()
  const navigate = useNavigate()
  const [open, setOpen] = useState(false)

  const handleLogout = () => { logout(); navigate('/login') }

  const SidebarContent = () => (
    <div className="flex flex-col h-full">
      {/* Logo */}
      <div className="flex items-center gap-2 px-6 py-5 border-b border-primary-dark/30">
        <div className="w-8 h-8 bg-primary-light rounded-lg flex items-center justify-center">
          <Leaf size={18} className="text-primary-dark" />
        </div>
        <div>
          <p className="font-bold text-white text-sm leading-tight">EcoRide Fleet</p>
          <p className="text-xs text-green-300">Urban Mobility Mgmt</p>
        </div>
      </div>

      {/* Nav */}
      <nav className="flex-1 px-3 py-4 space-y-1">
        {navItems.map(({ to, icon: Icon, label }) => (
          <NavLink key={to} to={to}
            className={({ isActive }) =>
              `flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition-colors ${
                isActive
                  ? 'bg-primary-light/20 text-white'
                  : 'text-green-200 hover:bg-white/10 hover:text-white'
              }`
            }
            onClick={() => setOpen(false)}
          >
            <Icon size={18} />
            {label}
          </NavLink>
        ))}
      </nav>

      {/* Live Map View button */}
      <div className="px-3 pb-3">
        <button className="w-full flex items-center gap-2 px-3 py-2.5 bg-primary-light/20 hover:bg-primary-light/30 text-white rounded-xl text-sm font-medium transition-colors">
          <LayoutDashboard size={16} />
          Live Map View
        </button>
      </div>

      {/* Bottom links */}
      <div className="px-3 pb-4 space-y-1 border-t border-primary-dark/30 pt-3">
        <button
          onClick={handleLogout}
          className="w-full flex items-center gap-3 px-3 py-2.5 text-green-300 hover:text-white hover:bg-white/10 rounded-xl text-sm transition-colors"
        >
          <LogOut size={16} />
          Logout
        </button>
      </div>
    </div>
  )

  return (
    <div className="flex h-screen bg-[#f0f4ec] overflow-hidden">
      {/* Desktop sidebar */}
      <aside className="hidden lg:flex flex-col w-52 bg-primary shrink-0">
        <SidebarContent />
      </aside>

      {/* Mobile sidebar overlay */}
      {open && (
        <div className="lg:hidden fixed inset-0 z-50 flex">
          <div className="w-52 bg-primary flex flex-col">
            <SidebarContent />
          </div>
          <div className="flex-1 bg-black/40" onClick={() => setOpen(false)} />
        </div>
      )}

      {/* Main */}
      <div className="flex-1 flex flex-col overflow-hidden">
        {/* Top bar */}
        <header className="bg-white border-b border-gray-200 px-6 py-3 flex items-center justify-between shrink-0">
          <button onClick={() => setOpen(true)} className="lg:hidden p-1 text-gray-500">
            <Menu size={20} />
          </button>
          <div className="flex-1 lg:block hidden">
            <input
              placeholder="Search fleet, users, or alerts..."
              className="w-72 px-3 py-1.5 text-sm border border-gray-200 rounded-lg bg-gray-50 focus:outline-none focus:border-primary"
            />
          </div>
          <div className="flex items-center gap-3 ml-auto">
            <button className="relative p-2 text-gray-500 hover:text-primary">
              <Bell size={18} />
              <span className="absolute top-1 right-1 w-2 h-2 bg-danger rounded-full" />
            </button>
            <div className="flex items-center gap-2">
              <div className="w-8 h-8 bg-primary rounded-full flex items-center justify-center">
                <span className="text-white text-xs font-bold">
                  {user?.fullName?.[0] || 'A'}
                </span>
              </div>
              <div className="hidden md:block">
                <p className="text-xs font-semibold text-gray-800">{user?.fullName}</p>
                <p className="text-xs text-gray-500">Fleet Manager</p>
              </div>
            </div>
          </div>
        </header>

        {/* Page content */}
        <main className="flex-1 overflow-y-auto p-6">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
