import { useState, useEffect } from 'react'
import { adminApi } from '../api'
import { KpiCard, StatusBadge, BatteryBar, Spinner, PageHeader } from '../components/common'
import { Bike, AlertTriangle, Battery, MapPin, Plus, Bell, Wrench, History } from 'lucide-react'

export default function FleetPage() {
  const [scooters, setScooters] = useState([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState('ALL')
  const [stats, setStats] = useState(null)
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [error, setError] = useState('')
  const [form, setForm] = useState({
    assetId: '',
    model: '',
    status: 'AVAILABLE',
    batteryLevel: 100,
    latitude: 33.5731,
    longitude: -7.5898,
    lastLocation: '',
    pricePerMinute: 0.15,
    unlockFee: 1.00
  })

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')
    try {
      const res = await adminApi.addScooter(form)
      setScooters(prev => [res.data.data, ...prev])
      setIsModalOpen(false)
      setForm({
        assetId: '',
        model: '',
        status: 'AVAILABLE',
        batteryLevel: 100,
        latitude: 33.5731,
        longitude: -7.5898,
        lastLocation: '',
        pricePerMinute: 0.15,
        unlockFee: 1.00
      })
    } catch (err) {
      setError(err.response?.data?.message || 'Error adding scooter. Make sure the Asset ID is unique.')
    }
  }

  useEffect(() => {
    Promise.all([adminApi.fleet(), adminApi.dashboard()])
      .then(([fleet, dash]) => {
        setScooters(fleet.data.data)
        setStats(dash.data.data)
      })
      .catch(() => {
        // Fallback mock
        setScooters([
          { id:1, assetId:'ER-4402', model:'EcoPulse Pro V2', status:'AVAILABLE', batteryLevel:92, lastLocation:'Alexanderplatz', updatedAt:'2 mins ago' },
          { id:2, assetId:'ER-9912', model:'Urban Sprint Pro', status:'LOW_BATTERY', batteryLevel:12, lastLocation:'Kreuzberg Park', updatedAt:'14 mins ago' },
          { id:3, assetId:'ER-7752', model:'CityRider S3', status:'IN_USE', batteryLevel:64, lastLocation:'Potsdamer Platz', updatedAt:'Active Ride' },
          { id:4, assetId:'ER-2201', model:'EcoFlash X1', status:'MAINTENANCE', batteryLevel:45, lastLocation:'Service Hub B', updatedAt:'Scheduled Rep.' },
          { id:5, assetId:'ER-5514', model:'GreenWave V1', status:'AVAILABLE', batteryLevel:88, lastLocation:'Mitte Center', updatedAt:'5 mins ago' },
          { id:6, assetId:'ER-3301', model:'EcoPulse Pro V2', status:'AVAILABLE', batteryLevel:76, lastLocation:'Prenzlauer Berg', updatedAt:'8 mins ago' },
        ])
        setStats({ activeScooters:1048, maintenanceRequired:32, avgBattery:78 })
      })
      .finally(() => setLoading(false))
  }, [])

  const updateStatus = async (id, status) => {
    try {
      await adminApi.updateScooterStatus(id, status)
      setScooters(prev => prev.map(s => s.id === id ? { ...s, status } : s))
    } catch (e) { console.error(e) }
  }

  const filtered = filter === 'ALL' ? scooters
    : scooters.filter(s => s.status === filter)

  const FILTERS = ['ALL','AVAILABLE','IN_USE','LOW_BATTERY','MAINTENANCE','OFFLINE']

  if (loading) return <Spinner />

  return (
    <div className="space-y-6">
      <PageHeader title="Fleet Management"
        subtitle={`Real-time status and control of ${scooters.length} urban mobility assets`}>
        <button 
          onClick={() => setIsModalOpen(true)}
          className="flex items-center gap-2 px-4 py-2 bg-primary text-white text-sm rounded-xl hover:bg-primary-dark"
        >
          <Plus size={14}/> Add New Scooter
        </button>
      </PageHeader>

      {/* KPIs */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <KpiCard title="Active Assets" value={stats?.activeScooters?.toLocaleString() || '—'}
          sub="↑ 4.2% from last week" icon={Bike} />
        <KpiCard title="Maintenance Required" value={stats?.maintenanceRequired || '—'}
          sub="High priority tickets" icon={Wrench} danger={(stats?.maintenanceRequired || 0) > 20} />
        <KpiCard title="Avg. Battery" value={`${Math.round(stats?.avgBattery || 0)}%`}
          sub="" icon={Battery} />
        <KpiCard title="Primary Hub" value="Casablanca" sub="Fleet HQ" icon={MapPin} />
      </div>

      {/* Filter chips */}
      <div className="flex gap-2 flex-wrap">
        {FILTERS.map(f => (
          <button key={f}
            onClick={() => setFilter(f)}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold border transition-colors ${
              filter === f
                ? 'bg-primary text-white border-primary'
                : 'bg-white text-gray-600 border-gray-200 hover:border-primary'
            }`}
          >
            {f.replace('_',' ')}
          </button>
        ))}
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-gray-100">
                {['Asset ID','Status','Battery','Last Location','Updated','Actions'].map(h => (
                  <th key={h} className="text-left px-5 py-3.5 text-xs font-semibold text-gray-500 uppercase tracking-wide">
                    {h}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-50">
              {filtered.map(s => (
                <tr key={s.id} className="hover:bg-gray-50 transition-colors">
                  <td className="px-5 py-4">
                    <div className="flex items-center gap-2">
                      <div className="w-7 h-7 bg-primary-surface rounded-lg flex items-center justify-center">
                        <Bike size={14} className="text-primary" />
                      </div>
                      <div>
                        <p className="text-sm font-semibold text-gray-800">{s.assetId}</p>
                        <p className="text-xs text-gray-400">{s.model}</p>
                      </div>
                    </div>
                  </td>
                  <td className="px-5 py-4"><StatusBadge status={s.status} /></td>
                  <td className="px-5 py-4"><BatteryBar level={s.batteryLevel} /></td>
                  <td className="px-5 py-4 text-sm text-gray-600">{s.lastLocation}</td>
                  <td className="px-5 py-4 text-xs text-gray-400">{s.updatedAt}</td>
                  <td className="px-5 py-4">
                    <div className="flex items-center gap-1">
                      <button title="Alert" className="p-1.5 hover:bg-primary-surface rounded-lg text-gray-500 hover:text-primary">
                        <Bell size={14}/>
                      </button>
                      <button
                        title="Set Maintenance"
                        onClick={() => updateStatus(s.id, 'MAINTENANCE')}
                        className="p-1.5 hover:bg-primary-surface rounded-lg text-gray-500 hover:text-primary"
                      >
                        <Wrench size={14}/>
                      </button>
                      <button title="History" className="p-1.5 hover:bg-primary-surface rounded-lg text-gray-500 hover:text-primary">
                        <History size={14}/>
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="px-5 py-3 border-t border-gray-100 flex items-center justify-between text-xs text-gray-500">
          <span>Showing {filtered.length} of {scooters.length} scooters</span>
          <div className="flex gap-1">
            {[1,2,3,'...',124].map((p,i) => (
              <button key={i}
                className={`w-7 h-7 rounded-lg text-xs font-medium ${p===1 ? 'bg-primary text-white' : 'hover:bg-gray-100'}`}
              >{p}</button>
            ))}
          </div>
        </div>
      </div>

      {/* Sustainability block */}
      <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
        <div className="flex items-center gap-2 mb-2">
          <Bike size={18} className="text-primary" />
          <h3 className="font-semibold text-primary">Sustainability Impact</h3>
        </div>
        <p className="text-sm text-gray-600">
          Your current fleet deployment has prevented approximately <strong>4.2 tons of CO₂</strong> emissions
          this month. Optimizing your high-demand zones could increase this by <strong>12%</strong>.
        </p>
        <button className="mt-2 text-sm text-primary hover:underline">View Environmental Report →</button>
      </div>

      {isModalOpen && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-gray-100 max-h-[90vh] overflow-y-auto">
            <h2 className="text-xl font-bold text-gray-800 mb-4">Add New Scooter</h2>
            {error && (
              <div className="p-3 mb-4 text-sm bg-red-50 text-red-600 rounded-xl border border-red-100">
                {error}
              </div>
            )}
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Asset ID *</label>
                <input 
                  type="text" 
                  required
                  placeholder="e.g. ER-4402"
                  value={form.assetId}
                  onChange={e => setForm({...form, assetId: e.target.value})}
                  className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Model *</label>
                <input 
                  type="text" 
                  required
                  placeholder="e.g. EcoPulse Pro V2"
                  value={form.model}
                  onChange={e => setForm({...form, model: e.target.value})}
                  className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Status</label>
                  <select 
                    value={form.status}
                    onChange={e => setForm({...form, status: e.target.value})}
                    className="w-full px-3 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary bg-white"
                  >
                    <option value="AVAILABLE">Available</option>
                    <option value="LOW_BATTERY">Low Battery</option>
                    <option value="IN_USE">In Use</option>
                    <option value="MAINTENANCE">Maintenance</option>
                    <option value="OFFLINE">Offline</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Battery Level (%)</label>
                  <input 
                    type="number" 
                    min="0"
                    max="100"
                    required
                    value={form.batteryLevel}
                    onChange={e => setForm({...form, batteryLevel: parseInt(e.target.value) || 0})}
                    className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                  />
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Last Location / Address</label>
                <input 
                  type="text" 
                  placeholder="e.g. Alexanderplatz"
                  value={form.lastLocation}
                  onChange={e => setForm({...form, lastLocation: e.target.value})}
                  className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Latitude</label>
                  <input 
                    type="number" 
                    step="any"
                    value={form.latitude}
                    onChange={e => setForm({...form, latitude: parseFloat(e.target.value) || 0})}
                    className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Longitude</label>
                  <input 
                    type="number" 
                    step="any"
                    value={form.longitude}
                    onChange={e => setForm({...form, longitude: parseFloat(e.target.value) || 0})}
                    className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                  />
                </div>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Price / Min (€)</label>
                  <input 
                    type="number" 
                    step="0.01"
                    required
                    value={form.pricePerMinute}
                    onChange={e => setForm({...form, pricePerMinute: parseFloat(e.target.value) || 0})}
                    className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-gray-500 uppercase mb-1">Unlock Fee (€)</label>
                  <input 
                    type="number" 
                    step="0.01"
                    required
                    value={form.unlockFee}
                    onChange={e => setForm({...form, unlockFee: parseFloat(e.target.value) || 0})}
                    className="w-full px-3.5 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:border-primary"
                  />
                </div>
              </div>
              <div className="flex gap-3 justify-end pt-4 border-t border-gray-100">
                <button 
                  type="button"
                  onClick={() => setIsModalOpen(false)}
                  className="px-4 py-2 border border-gray-200 text-sm font-semibold rounded-xl text-gray-600 hover:bg-gray-50 transition-colors"
                >
                  Cancel
                </button>
                <button 
                  type="submit"
                  className="px-4 py-2 bg-primary hover:bg-primary-dark text-sm font-semibold rounded-xl text-white transition-colors"
                >
                  Add Scooter
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
