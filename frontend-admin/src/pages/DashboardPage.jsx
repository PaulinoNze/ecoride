import { useState, useEffect } from 'react'
import { adminApi } from '../api'
import { KpiCard, Spinner, StatusBadge } from '../components/common'
import {
  Bike, Users, DollarSign, AlertTriangle,
  Leaf, TrendingUp, Battery, MapPin, Download
} from 'lucide-react'
import {
  LineChart, Line, XAxis, YAxis, CartesianGrid,
  Tooltip, ResponsiveContainer, Legend, AreaChart, Area
} from 'recharts'

const rentalData = [
  { hour: '06:00', standard: 4, premium: 1 },
  { hour: '08:00', standard: 18, premium: 5 },
  { hour: '10:00', standard: 12, premium: 3 },
  { hour: '12:00', standard: 22, premium: 8 },
  { hour: '14:00', standard: 16, premium: 6 },
  { hour: '16:00', standard: 28, premium: 10 },
  { hour: '18:00', standard: 35, premium: 14 },
  { hour: '20:00', standard: 20, premium: 7 },
  { hour: '22:00', standard: 10, premium: 3 },
  { hour: '00:00', standard: 4, premium: 1 },
  { hour: '02:00', standard: 2, premium: 0 },
]

const revenueByDistrict = [
  { name: 'Downtown Central', revenue: 124500, pct: 100 },
  { name: 'Riverside Tech Park', revenue: 98200, pct: 79 },
  { name: 'East Green Suburbs', revenue: 76400, pct: 61 },
  { name: 'North Campus District', revenue: 52100, pct: 42 },
]

const recentActivity = [
  { id: '#ECO-8821', action: 'Rental Started', time: '2 mins ago', status: 'ACTIVE', location: 'Mission District' },
  { id: '#ECO-9014', action: 'Low Battery Alert', time: '15 mins ago', status: 'CRITICAL', location: 'SoMa Area' },
  { id: '#ECO-1129', action: 'Maintenance Flag', time: '42 mins ago', status: 'PENDING', location: 'Embarcadero' },
  { id: '#ECO-7742', action: 'Rental Completed', time: '1 hr ago', status: 'DOCKED', location: 'Union Square' },
]

export default function DashboardPage() {
  const [stats, setStats] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    adminApi.dashboard()
      .then(r => setStats(r.data.data))
      .catch(() => setStats({
        totalScooters: 1284, activeScooters: 1048,
        maintenanceRequired: 32, activeAlerts: 7,
        rentalsToday: 452, revenueToday: 2400,
        totalCo2Saved: 842.5, avgBattery: 78,
        totalUsers: 12842, activeRiders: 8910,
      }))
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <Spinner />

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Dashboard</h1>
          <p className="text-sm text-gray-500">Real-time fleet overview</p>
        </div>
        <div className="flex gap-2">
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm border border-gray-200 rounded-xl hover:bg-gray-50">
            <Download size={14}/> Export CSV
          </button>
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm bg-primary text-white rounded-xl hover:bg-primary-dark">
            <Download size={14}/> Export PDF
          </button>
        </div>
      </div>

      {/* KPI Grid */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <KpiCard title="Total Active Scooters" value={stats.activeScooters.toLocaleString()}
          sub="↑ 4.2% from last hour" icon={Bike} />
        <KpiCard title="Revenue Today" value={`$${(stats.revenueToday/1000).toFixed(1)}k`}
          sub="↑ 12% vs yesterday" icon={DollarSign} />
        <KpiCard title="Active Alerts" value={stats.activeAlerts}
          sub="3 critical issues" icon={AlertTriangle} danger={stats.activeAlerts > 5} />
        <KpiCard title="CO₂ Offset" value={`${stats.totalCo2Saved?.toFixed(1)} t`}
          sub="Equivalent to 182 trees" icon={Leaf} />
      </div>

      {/* Charts row */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        {/* Rental Volume chart */}
        <div className="lg:col-span-2 bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="font-semibold text-gray-900">Rental Volume</h2>
              <p className="text-xs text-gray-400">Active trips per hour (Last 24h)</p>
            </div>
            <div className="flex gap-3 text-xs">
              <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-primary inline-block"/>Standard</span>
              <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-primary-light inline-block"/>Premium</span>
            </div>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <AreaChart data={rentalData}>
              <defs>
                <linearGradient id="gStandard" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#3B6D11" stopOpacity={0.2}/>
                  <stop offset="95%" stopColor="#3B6D11" stopOpacity={0}/>
                </linearGradient>
                <linearGradient id="gPremium" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#97C459" stopOpacity={0.2}/>
                  <stop offset="95%" stopColor="#97C459" stopOpacity={0}/>
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
              <XAxis dataKey="hour" tick={{ fontSize: 10 }} />
              <YAxis tick={{ fontSize: 10 }} />
              <Tooltip />
              <Area type="monotone" dataKey="standard" stroke="#3B6D11" strokeWidth={2} fill="url(#gStandard)" />
              <Area type="monotone" dataKey="premium" stroke="#97C459" strokeWidth={2} fill="url(#gPremium)" />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Battery health donut-like */}
        <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <h2 className="font-semibold text-gray-900 mb-1">Battery Health</h2>
          <div className="flex items-center justify-center my-4">
            <div className="relative w-28 h-28">
              <svg viewBox="0 0 36 36" className="w-28 h-28 -rotate-90">
                <circle cx="18" cy="18" r="15.9" fill="none" stroke="#EAF3DE" strokeWidth="3"/>
                <circle cx="18" cy="18" r="15.9" fill="none" stroke="#3B6D11" strokeWidth="3"
                  strokeDasharray="72 100" strokeLinecap="round"/>
              </svg>
              <div className="absolute inset-0 flex flex-col items-center justify-center">
                <span className="text-2xl font-bold text-gray-900">{stats.activeScooters}</span>
                <span className="text-xs text-gray-400">Devices</span>
              </div>
            </div>
          </div>
          {[
            { label: 'High (80%+)', pct: 72, color: 'bg-primary' },
            { label: 'Med (30-80%)', pct: 22, color: 'bg-primary-light' },
            { label: 'Low (<30%)', pct: 4, color: 'bg-amber-400' },
            { label: 'Critical', pct: 2, color: 'bg-danger' },
          ].map(({ label, pct, color }) => (
            <div key={label} className="flex items-center justify-between py-1">
              <div className="flex items-center gap-2">
                <div className={`w-2.5 h-2.5 rounded-full ${color}`}/>
                <span className="text-xs text-gray-600">{label}</span>
              </div>
              <span className="text-xs font-semibold">{pct}%</span>
            </div>
          ))}
        </div>
      </div>

      {/* Revenue by district + Recent activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        {/* Revenue by district */}
        <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <h2 className="font-semibold text-gray-900 mb-4">Revenue by District</h2>
          <div className="space-y-3">
            {revenueByDistrict.map(({ name, revenue, pct }) => (
              <div key={name}>
                <div className="flex justify-between mb-1">
                  <span className="text-sm text-gray-700">{name}</span>
                  <span className="text-sm font-semibold">${revenue.toLocaleString()}</span>
                </div>
                <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
                  <div className="h-full bg-primary rounded-full" style={{ width: `${pct}%` }} />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Recent activity */}
        <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="font-semibold text-gray-900">Recent Activity</h2>
              <p className="text-xs text-gray-400">Live updates from the fleet</p>
            </div>
            <button className="text-xs text-primary hover:underline">Export Report</button>
          </div>
          <div className="space-y-3">
            {recentActivity.map(item => (
              <div key={item.id} className="flex items-center gap-3 py-2 border-b border-gray-50 last:border-0">
                <div className="w-8 h-8 rounded-full bg-primary-surface flex items-center justify-center shrink-0">
                  <Bike size={14} className="text-primary" />
                </div>
                <div className="flex-1 min-w-0">
                  <p className="text-xs font-semibold text-gray-800">{item.id} — {item.action}</p>
                  <p className="text-xs text-gray-400">{item.time} · {item.location}</p>
                </div>
                <StatusBadge status={item.status} />
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Sustainability impact */}
      <div className="bg-primary rounded-2xl p-5 text-white">
        <div className="flex items-start gap-4">
          <Leaf size={24} className="text-primary-light shrink-0 mt-0.5" />
          <div>
            <h3 className="font-semibold text-primary-light text-sm mb-1">Sustainability Impact</h3>
            <p className="text-sm text-green-100">
              Your current fleet deployment has prevented approximately{' '}
              <strong>{stats.totalCo2Saved?.toFixed(1)} tons</strong> of CO₂ emissions this month.
              Optimizing your high-demand zones could increase this by <strong>12%</strong>.
            </p>
            <button className="mt-3 text-sm text-primary-light hover:text-white flex items-center gap-1">
              View Environmental Report →
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
