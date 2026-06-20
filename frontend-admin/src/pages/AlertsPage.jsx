import { useState, useEffect } from 'react'
import { adminApi } from '../api'
import { PageHeader, Spinner, StatusBadge } from '../components/common'
import { Bell, CheckCircle, AlertTriangle, Zap, ShieldAlert } from 'lucide-react'

const typeIcon = {
  LOW_BATTERY: Battery => <Zap size={14} className="text-amber-500" />,
  UNAUTHORIZED_MOVEMENT: () => <ShieldAlert size={14} className="text-danger" />,
  MAINTENANCE_DUE: () => <AlertTriangle size={14} className="text-orange-500" />,
  ACCIDENT: () => <AlertTriangle size={14} className="text-danger" />,
  THEFT: () => <ShieldAlert size={14} className="text-danger" />,
}

const severityColor = {
  LOW: 'bg-gray-100 text-gray-600',
  MEDIUM: 'bg-amber-100 text-amber-700',
  HIGH: 'bg-orange-100 text-orange-700',
  CRITICAL: 'bg-red-100 text-red-700',
}

const mockAlerts = [
  { id:1, type:'LOW_BATTERY', message:'Scooter ER-9912 battery at 12% in Zone 7', severity:'HIGH', resolved:false, createdAt:'2025-06-13T09:45:00', scooter:{assetId:'ER-9912'} },
  { id:2, type:'UNAUTHORIZED_MOVEMENT', message:'Scooter ER-0033 moved outside geofence zone', severity:'CRITICAL', resolved:false, createdAt:'2025-06-13T09:32:00', scooter:{assetId:'ER-0033'} },
  { id:3, type:'MAINTENANCE_DUE', message:'Scooter ER-2201 scheduled maintenance overdue by 3 days', severity:'MEDIUM', resolved:false, createdAt:'2025-06-13T08:10:00', scooter:{assetId:'ER-2201'} },
  { id:4, type:'LOW_BATTERY', message:'Scooter ER-4402 battery at 18% in Zone 3', severity:'HIGH', resolved:false, createdAt:'2025-06-13T07:58:00', scooter:{assetId:'ER-4402'} },
]

export default function AlertsPage() {
  const [alerts, setAlerts] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    adminApi.alerts()
      .then(r => setAlerts(r.data.data))
      .catch(() => setAlerts(mockAlerts))
      .finally(() => setLoading(false))
  }, [])

  const resolve = (id) => {
    setAlerts(prev => prev.filter(a => a.id !== id))
  }

  const unresolved = alerts.filter(a => !a.resolved)

  return (
    <div className="space-y-6">
      <PageHeader title="Active Alerts"
        subtitle={`${unresolved.length} unresolved alert${unresolved.length !== 1 ? 's' : ''}`}>
        <button className="flex items-center gap-2 px-4 py-2 bg-primary text-white text-sm rounded-xl hover:bg-primary-dark">
          <Bell size={14}/> Send Alert
        </button>
      </PageHeader>

      {/* Summary */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          { label:'Total Alerts', value: alerts.length, color:'text-gray-900' },
          { label:'Critical', value: alerts.filter(a=>a.severity==='CRITICAL').length, color:'text-danger' },
          { label:'High', value: alerts.filter(a=>a.severity==='HIGH').length, color:'text-orange-600' },
          { label:'Medium / Low', value: alerts.filter(a=>['MEDIUM','LOW'].includes(a.severity)).length, color:'text-amber-600' },
        ].map(({ label, value, color }) => (
          <div key={label} className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm text-center">
            <p className={`text-3xl font-bold ${color}`}>{value}</p>
            <p className="text-xs text-gray-500 mt-1">{label}</p>
          </div>
        ))}
      </div>

      {loading ? <Spinner /> : (
        <div className="space-y-3">
          {unresolved.length === 0 ? (
            <div className="bg-white rounded-2xl p-12 text-center border border-gray-100 shadow-sm">
              <CheckCircle size={40} className="text-primary mx-auto mb-3" />
              <p className="text-gray-600 font-medium">All alerts resolved!</p>
              <p className="text-sm text-gray-400 mt-1">Fleet is operating normally.</p>
            </div>
          ) : unresolved.map(alert => (
            <div key={alert.id}
              className="bg-white rounded-2xl p-4 border border-gray-100 shadow-sm flex items-center gap-4">
              <div className="w-10 h-10 bg-primary-surface rounded-xl flex items-center justify-center shrink-0">
                {(typeIcon[alert.type] || (() => <Bell size={14}/>))()}
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2 mb-0.5">
                  <span className="text-sm font-semibold text-gray-800">{alert.scooter?.assetId}</span>
                  <span className={`text-xs px-2 py-0.5 rounded-full font-medium ${severityColor[alert.severity]}`}>
                    {alert.severity}
                  </span>
                  <span className="text-xs text-gray-400 bg-gray-100 px-2 py-0.5 rounded-full">
                    {alert.type?.replace(/_/g,' ')}
                  </span>
                </div>
                <p className="text-sm text-gray-600 truncate">{alert.message}</p>
                <p className="text-xs text-gray-400 mt-0.5">
                  {new Date(alert.createdAt).toLocaleTimeString('en-GB', { hour:'2-digit', minute:'2-digit' })}
                </p>
              </div>
              <button
                onClick={() => resolve(alert.id)}
                className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-medium text-primary border border-primary rounded-xl hover:bg-primary-surface shrink-0"
              >
                <CheckCircle size={12}/> Resolve
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
