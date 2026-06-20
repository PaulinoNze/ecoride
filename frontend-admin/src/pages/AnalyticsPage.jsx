import { useState } from 'react'
import { Download, TrendingUp, Leaf, Wrench } from 'lucide-react'
import { PageHeader, KpiCard } from '../components/common'
import {
  LineChart, Line, AreaChart, Area, BarChart, Bar,
  XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend
} from 'recharts'

const rentalVolume = [
  { hour:'06:00', standard:4,  premium:1  },
  { hour:'08:00', standard:18, premium:5  },
  { hour:'10:00', standard:12, premium:3  },
  { hour:'12:00', standard:22, premium:8  },
  { hour:'14:00', standard:16, premium:6  },
  { hour:'16:00', standard:28, premium:10 },
  { hour:'18:00', standard:35, premium:14 },
  { hour:'20:00', standard:20, premium:7  },
  { hour:'22:00', standard:10, premium:3  },
  { hour:'00:00', standard:4,  premium:1  },
  { hour:'02:00', standard:2,  premium:0  },
]

const revenueDistrict = [
  { name:'Downtown Central',     value:124500 },
  { name:'Riverside Tech Park',  value:98200  },
  { name:'East Green Suburbs',   value:76400  },
  { name:'North Campus District',value:52100  },
]

const weeklyData = [
  { day:'Mon', trips:120, revenue:1800, co2:96  },
  { day:'Tue', trips:145, revenue:2175, co2:116 },
  { day:'Wed', trips:98,  revenue:1470, co2:78  },
  { day:'Thu', trips:167, revenue:2505, co2:134 },
  { day:'Fri', trips:210, revenue:3150, co2:168 },
  { day:'Sat', trips:185, revenue:2775, co2:148 },
  { day:'Sun', trips:142, revenue:2130, co2:114 },
]

const PERIODS = ['Last 7 days','Last 30 days','Last Year','Custom']

const maintenance = [
  { label:'Scheduled', count:24, pct:12, color:'text-primary' },
  { label:'Critical Battery', count:8, pct:4, color:'text-danger' },
  { label:'Operational', count:542, pct:84, color:'text-gray-600' },
]

export default function AnalyticsPage() {
  const [period, setPeriod] = useState('Last 7 days')

  return (
    <div className="space-y-6">
      <PageHeader title="Analytics & Reports" subtitle="Fleet performance and sustainability metrics">
        <div className="flex gap-2">
          {PERIODS.map(p => (
            <button key={p} onClick={() => setPeriod(p)}
              className={`px-3 py-1.5 text-xs rounded-xl font-medium border transition-colors ${
                period===p ? 'bg-primary text-white border-primary' : 'bg-white border-gray-200 hover:border-primary text-gray-600'
              }`}
            >{p}</button>
          ))}
        </div>
        <div className="flex gap-2">
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm border border-gray-200 rounded-xl hover:bg-gray-50 bg-white">
            <Download size={13}/> Export CSV
          </button>
          <button className="flex items-center gap-1.5 px-3 py-2 text-sm bg-primary text-white rounded-xl hover:bg-primary-dark">
            <Download size={13}/> Export PDF
          </button>
        </div>
      </PageHeader>

      {/* Top row: sustainability index + rental volume */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        {/* Sustainability Index */}
        <div className="bg-primary rounded-2xl p-5 text-white">
          <div className="flex items-center justify-between mb-3">
            <span className="text-xs font-semibold text-primary-light uppercase tracking-wide">
              Sustainability Index
            </span>
            <Leaf size={16} className="text-primary-light opacity-60" />
          </div>
          <p className="text-4xl font-bold">842.5</p>
          <p className="text-sm text-green-200 mb-4">tonnes Carbon Footprint Reduced</p>
          <div className="flex items-center gap-2 bg-white/10 rounded-xl px-3 py-2 mb-4">
            <Leaf size={14} className="text-primary-light" />
            <span className="text-sm font-semibold">12,450</span>
            <span className="text-xs text-green-200">Trees Saved Equivalence</span>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <p className="text-xs text-green-300">Fleet Efficiency</p>
              <p className="text-xl font-bold">98.2%</p>
            </div>
            <div>
              <p className="text-xs text-green-300">User Growth</p>
              <p className="text-xl font-bold text-primary-light">+24%</p>
            </div>
          </div>
        </div>

        {/* Rental Volume chart */}
        <div className="lg:col-span-2 bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <div className="flex items-center justify-between mb-3">
            <div>
              <h2 className="font-semibold text-gray-900">Rental Volume</h2>
              <p className="text-xs text-gray-400">Active trips per hour (Last 24h)</p>
            </div>
            <div className="flex gap-3 text-xs">
              <span className="flex items-center gap-1">
                <span className="w-2 h-2 bg-primary rounded-full inline-block"/>Standard
              </span>
              <span className="flex items-center gap-1">
                <span className="w-2 h-2 bg-primary-light rounded-full inline-block"/>Premium
              </span>
            </div>
          </div>
          <ResponsiveContainer width="100%" height={180}>
            <AreaChart data={rentalVolume}>
              <defs>
                <linearGradient id="gS" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#3B6D11" stopOpacity={0.15}/>
                  <stop offset="95%" stopColor="#3B6D11" stopOpacity={0}/>
                </linearGradient>
                <linearGradient id="gP" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#97C459" stopOpacity={0.15}/>
                  <stop offset="95%" stopColor="#97C459" stopOpacity={0}/>
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#f5f5f5" />
              <XAxis dataKey="hour" tick={{fontSize:10}} />
              <YAxis tick={{fontSize:10}} />
              <Tooltip />
              <Area type="monotone" dataKey="standard" stroke="#3B6D11" strokeWidth={2} fill="url(#gS)" />
              <Area type="monotone" dataKey="premium" stroke="#97C459" strokeWidth={2} fill="url(#gP)" />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Weekly trips + revenue */}
      <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
        <h2 className="font-semibold text-gray-900 mb-4">Weekly Performance — {period}</h2>
        <ResponsiveContainer width="100%" height={220}>
          <BarChart data={weeklyData} barGap={4}>
            <CartesianGrid strokeDasharray="3 3" stroke="#f5f5f5" />
            <XAxis dataKey="day" tick={{fontSize:11}} />
            <YAxis yAxisId="left" tick={{fontSize:10}} />
            <YAxis yAxisId="right" orientation="right" tick={{fontSize:10}} />
            <Tooltip />
            <Legend />
            <Bar yAxisId="left" dataKey="trips" fill="#3B6D11" radius={[4,4,0,0]} name="Trips" />
            <Bar yAxisId="right" dataKey="revenue" fill="#97C459" radius={[4,4,0,0]} name="Revenue ($)" />
          </BarChart>
        </ResponsiveContainer>
      </div>

      {/* Revenue by district + Maintenance report */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        {/* Revenue by district */}
        <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <h2 className="font-semibold text-gray-900">Revenue by District</h2>
            <button className="text-gray-400 hover:text-gray-600">···</button>
          </div>
          <div className="space-y-4">
            {revenueDistrict.map(({ name, value }, i) => {
              const max = revenueDistrict[0].value
              const pct = Math.round((value/max)*100)
              return (
                <div key={name}>
                  <div className="flex justify-between mb-1.5">
                    <span className="text-sm text-gray-700">{name}</span>
                    <span className="text-sm font-semibold">${value.toLocaleString()}</span>
                  </div>
                  <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
                    <div className="h-full bg-primary rounded-full transition-all" style={{width:`${pct}%`}} />
                  </div>
                </div>
              )
            })}
          </div>
        </div>

        {/* Maintenance report */}
        <div className="bg-white rounded-2xl p-5 border border-gray-100 shadow-sm">
          <h2 className="font-semibold text-gray-900 mb-4">Maintenance Report</h2>
          <div className="space-y-3">
            {maintenance.map(({ label, count, pct, color }) => (
              <div key={label} className="flex items-center gap-3 p-3 bg-gray-50 rounded-xl">
                <div className="w-9 h-9 bg-white rounded-xl flex items-center justify-center border border-gray-100">
                  <Wrench size={16} className={color} />
                </div>
                <div className="flex-1">
                  <p className="text-sm font-medium text-gray-800">{label}</p>
                  <p className="text-xs text-gray-400">{count} Vehicles</p>
                </div>
                <span className={`text-sm font-bold ${color}`}>{pct}%</span>
              </div>
            ))}
          </div>

          <div className="mt-4 p-4 bg-gray-50 rounded-xl">
            <p className="text-xs text-gray-500">
              Geospatial Distribution — Visualizing fleet density across urban clusters
            </p>
            <button className="mt-2 text-xs text-primary font-medium hover:underline">
              Expand Full Map →
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
