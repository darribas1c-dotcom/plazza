import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi } from '@/api/auth'

interface User {
  id: number
  email: string
  role: number
}

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem('token'))
  const user = ref<User | null>(JSON.parse(localStorage.getItem('user') || 'null'))

  const isLoggedIn = computed(() => !!token.value)
  const isAdmin = computed(() => user.value?.role === 2)
  const isVendor = computed(() => user.value?.role === 1)
  const isBuyer = computed(() => user.value?.role === 0)

  async function login(email: string, password: string) {
    const res = await authApi.login(email, password)
    const jwt = res.headers['authorization']?.replace('Bearer ', '')
    if (jwt) {
      token.value = jwt
      localStorage.setItem('token', jwt)
    }
    user.value = res.data.user ?? res.data.data?.attributes ?? res.data
    localStorage.setItem('user', JSON.stringify(user.value))
  }

  async function register(email: string, password: string, role: number = 0) {
    await authApi.register(email, password, role)
  }

  async function logout() {
    try { await authApi.logout() } catch { /* token already invalid */ }
    token.value = null
    user.value = null
    localStorage.removeItem('token')
    localStorage.removeItem('user')
  }

  return { token, user, isLoggedIn, isAdmin, isVendor, isBuyer, login, register, logout }
})
