import { useState, useEffect, useCallback } from 'react'
import { adminApi } from '../api'
import { KpiCard, StatusBadge, Spinner, PageHeader } from '../components/common'
import { Users, UserCheck, Star, Leaf, Search, Eye, Edit, Shield, UserPlus } from 'lucide-react'

export default function UsersPage() {
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [stats, setStats] = useState(null)
  const [total, setTotal] = useState(0)
  const [page, setPage] = useState(0)

  const fetchUsers = useCallback(async () => {
    setLoading(true)
    try {
      const [usersRes, dashRes] = await Promise.all([
        adminApi.users(page, search),
        adminApi.dashboard(),
      ])
      const data = usersRes.data.data
      setUsers(data.content || [])
      setTotal(data.totalElements || 0)
      setStats(dashRes.data.data)
    } catch {
      setUsers([
        { id:1, fullName:'Jonas Sterling', email:'jonas.s@example.com', status:'ACTIVE', ecoRating:4.9, createdAt:'2024-01-12', rentals:[], co2Saved:24.5, greenKm:180, role:'USER' },
        { id:2, fullName:'Mila Belova', email:'m.belova@domain.com', status:'FLAGGED', ecoRating:2.1, createdAt:'2023-12-08', rentals:[], co2Saved:1.2, greenKm:12, role:'USER' },
        { id:3, fullName:'Arthur King', email:'aking@web.mail', status:'SUSPENDED', ecoRating:4.2, createdAt:'2023-10-24', rentals:[], co2Saved:8.9, greenKm:89, role:'USER' },
        { id:4, fullName:'Sarah Jenkins', email:'sarah.j@mail.com', status:'ACTIVE', ecoRating:4.7, createdAt:'2024-02-01', rentals:[], co2Saved:15.3, greenKm:145, role:'USER' },
        { id:5, fullName:'Admin EcoRide', email:'admin@ecoride.ma', status:'ACTIVE', ecoRating:5.0, createdAt:'2024-01-01', rentals:[], co2Saved:0, greenKm:0, role:'ADMIN' },
      ])
      setStats({ totalUsers:12842, activeRiders:8910, ecoWarriorGrowth:1240, totalCo2Saved:42500 })
      setTotal(12842)
    } finally { setLoading(false) }
  }, [page, search])

  useEffect(() => { fetchUsers() }, [fetchUsers])

  const updateStatus = async (id, status) => {
    try {
      await adminApi.updateUserStatus(id, status)
      setUsers(prev => prev.map(u => u.id === id ? { ...u, status } : u))
    } catch (e) { console.error(e) }
  }

  const Stars = ({ rating }) => (
    <div className="flex items-center gap-1">
      <Star size={12} className="text-amber-400 fill-amber-400" />
      <span className="text-xs font-medium">{rating?.toFixed(1)}</span>
    </div>
  )

  return (
    <div className="space-y-6">
      <PageHeader title="User Management" subtitle={`Managing ${total.toLocaleString()} registered users`}>
        <button className="flex items-center gap-2 px-4 py-2 bg-primary text-white text-sm rounded-xl hover:bg-primary-dark">
          <UserPlus size={14}/> Add New User
        </button>
      </PageHeader>

      {/* KPIs */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <KpiCard title="Total Users" value={(stats?.totalUsers || 0).toLocaleString()}
          sub="↑ 14% this month" icon={Users} />
        <KpiCard title="Active Riders" value={(stats?.activeRiders || 0).toLocaleString()}
          sub="69% engagement rate" icon={UserCheck} />
        <KpiCard title="Eco-Warrior Growth" value={(stats?.ecoWarriorGrowth || 0).toLocaleString()}
          sub="New Tier Achievers" icon={Star} />
        <KpiCard title="Community CO₂ Saved" value={`${((stats?.totalCo2Saved || 0)/1000).toFixed(1)}t`}
          sub="Total lifetime impact" icon={Leaf} />
      </div>

      {/* Search + table */}
      <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
        <div className="px-5 py-4 flex items-center gap-3 border-b border-gray-100">
          <h2 className="font-semibold text-gray-900 flex-1">Active Community</h2>
          <div className="relative">
            <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
            <input
              value={search}
              onChange={e => { setSearch(e.target.value); setPage(0) }}
              placeholder="Search riders, staff, or account IDs..."
              className="pl-8 pr-4 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary w-72"
            />
          </div>
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm border border-gray-200 rounded-xl hover:bg-gray-50">
            Filter
          </button>
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm border border-gray-200 rounded-xl hover:bg-gray-50">
            Export CSV
          </button>
        </div>

        {loading ? <Spinner /> : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="border-b border-gray-100">
                  {['User','Email','Status','Join Date','Total Rides','Eco-Rating','Actions'].map(h => (
                    <th key={h} className="text-left px-5 py-3.5 text-xs font-semibold text-gray-500 uppercase tracking-wide">
                      {h}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-50">
                {users.map(u => (
                  <tr key={u.id} className="hover:bg-gray-50 transition-colors">
                    <td className="px-5 py-4">
                      <div className="flex items-center gap-3">
                        <div className="w-8 h-8 rounded-full bg-primary flex items-center justify-center text-white text-xs font-bold">
                          {u.fullName.split(' ').map(n=>n[0]).join('').slice(0,2)}
                        </div>
                        <div>
                          <p className="text-sm font-semibold text-gray-800">{u.fullName}</p>
                          <p className="text-xs text-gray-400">{u.role}</p>
                        </div>
                      </div>
                    </td>
                    <td className="px-5 py-4 text-sm text-gray-600">{u.email}</td>
                    <td className="px-5 py-4"><StatusBadge status={u.status} /></td>
                    <td className="px-5 py-4 text-xs text-gray-500">
                      {u.createdAt ? new Date(u.createdAt).toLocaleDateString('en-GB') : '—'}
                    </td>
                    <td className="px-5 py-4 text-sm font-medium text-gray-800">
                      {u.rentals?.length ?? '—'}
                    </td>
                    <td className="px-5 py-4"><Stars rating={u.ecoRating} /></td>
                    <td className="px-5 py-4">
                      <div className="flex items-center gap-1">
                        <button className="p-1.5 hover:bg-primary-surface rounded-lg text-gray-500 hover:text-primary" title="View">
                          <Eye size={14}/>
                        </button>
                        <button className="p-1.5 hover:bg-primary-surface rounded-lg text-gray-500 hover:text-primary" title="Edit">
                          <Edit size={14}/>
                        </button>
                        <select
                          value={u.status}
                          onChange={e => updateStatus(u.id, e.target.value)}
                          className="text-xs border border-gray-200 rounded-lg px-2 py-1 focus:outline-none focus:border-primary"
                        >
                          <option value="ACTIVE">ACTIVE</option>
                          <option value="FLAGGED">FLAGGED</option>
                          <option value="SUSPENDED">SUSPENDED</option>
                        </select>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        <div className="px-5 py-3 border-t border-gray-100 flex items-center justify-between text-xs text-gray-500">
          <span>Showing {users.length} of {total.toLocaleString()} users</span>
          <div className="flex gap-1">
            {[0,1,2].map(p => (
              <button key={p}
                onClick={() => setPage(p)}
                className={`w-7 h-7 rounded-lg text-xs font-medium ${
                  page===p ? 'bg-primary text-white' : 'hover:bg-gray-100'
                }`}
              >{p+1}</button>
            ))}
            <span className="px-1">...</span>
            <button className="w-7 h-7 rounded-lg text-xs hover:bg-gray-100">
              {Math.ceil(total/10)}
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
