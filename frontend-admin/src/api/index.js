import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  headers: { 'Content-Type': 'application/json' },
})

api.interceptors.request.use(config => {
  const token = localStorage.getItem('ecoride_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(
  r => r,
  err => {
    if (err.response?.status === 401) {
      localStorage.removeItem('ecoride_token')
      window.location.href = '/login'
    }
    return Promise.reject(err)
  }
)

export const authApi = {
  login: (data) => api.post('/auth/login', data),
}

export const adminApi = {
  dashboard: () => api.get('/admin/dashboard'),
  fleet: (page = 0) => api.get(`/admin/fleet?page=${page}`),
  users: (page = 0, search = '') => api.get(`/admin/users?page=${page}&search=${search}`),
  updateUserStatus: (id, status) => api.patch(`/admin/users/${id}/status?status=${status}`),
  alerts: () => api.get('/admin/alerts'),
  updateScooterStatus: (id, status) => api.patch(`/admin/scooters/${id}/status?status=${status}`),
  addScooter: (scooter) => api.post('/admin/scooters', scooter),
}

export const scooterApi = {
  all: () => api.get('/scooters'),
  nearby: (lat, lng) => api.get(`/scooters/nearby?lat=${lat}&lng=${lng}`),
}

export default api
