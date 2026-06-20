// ── KPI Card ────────────────────────────────────────────────────────────────
export function KpiCard({ title, value, sub, icon: Icon, iconColor = 'text-primary', danger }) {
  return (
    <div className={`bg-white rounded-2xl p-5 border shadow-sm ${danger ? 'border-red-200 bg-red-50' : 'border-gray-100'}`}>
      <div className="flex items-start justify-between">
        <div>
          <p className="text-xs text-gray-500 font-medium uppercase tracking-wide">{title}</p>
          <p className={`text-3xl font-bold mt-1 ${danger ? 'text-danger' : 'text-gray-900'}`}>{value}</p>
          {sub && <p className={`text-xs mt-1 ${danger ? 'text-danger' : 'text-primary'}`}>{sub}</p>}
        </div>
        {Icon && (
          <div className={`p-2 rounded-xl bg-primary-surface`}>
            <Icon size={20} className={iconColor} />
          </div>
        )}
      </div>
    </div>
  )
}

// ── Status Badge ─────────────────────────────────────────────────────────────
export function StatusBadge({ status }) {
  const map = {
    AVAILABLE:  'bg-green-100 text-green-800',
    IN_USE:     'bg-blue-100 text-blue-800',
    LOW_BATTERY:'bg-amber-100 text-amber-800',
    MAINTENANCE:'bg-gray-200 text-gray-700',
    OFFLINE:    'bg-red-100 text-red-800',
    ACTIVE:     'bg-green-100 text-green-800',
    FLAGGED:    'bg-orange-100 text-orange-800',
    SUSPENDED:  'bg-gray-200 text-gray-700',
    IN_PROGRESS:'bg-blue-100 text-blue-800',
    COMPLETED:  'bg-green-100 text-green-800',
    CANCELLED:  'bg-red-100 text-red-800',
  }
  return (
    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold ${map[status] || 'bg-gray-100 text-gray-600'}`}>
      {status?.replace('_', ' ')}
    </span>
  )
}

// ── Battery Bar ───────────────────────────────────────────────────────────────
export function BatteryBar({ level }) {
  const color = level > 50 ? 'bg-primary' : level > 20 ? 'bg-amber-400' : 'bg-danger'
  return (
    <div className="flex items-center gap-2">
      <div className="w-20 h-2 bg-gray-200 rounded-full overflow-hidden">
        <div className={`h-full rounded-full ${color}`} style={{ width: `${level}%` }} />
      </div>
      <span className="text-xs text-gray-600">{level}%</span>
    </div>
  )
}

// ── Spinner ────────────────────────────────────────────────────────────────────
export function Spinner() {
  return (
    <div className="flex items-center justify-center py-16">
      <div className="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
    </div>
  )
}

// ── Page Header ───────────────────────────────────────────────────────────────
export function PageHeader({ title, subtitle, children }) {
  return (
    <div className="flex items-start justify-between mb-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">{title}</h1>
        {subtitle && <p className="text-sm text-gray-500 mt-0.5">{subtitle}</p>}
      </div>
      {children && <div className="flex gap-2">{children}</div>}
    </div>
  )
}

// ── Empty State ────────────────────────────────────────────────────────────────
export function EmptyState({ message = 'No data found' }) {
  return (
    <div className="text-center py-16 text-gray-400">
      <p className="text-4xl mb-2">🛴</p>
      <p className="text-sm">{message}</p>
    </div>
  )
}
