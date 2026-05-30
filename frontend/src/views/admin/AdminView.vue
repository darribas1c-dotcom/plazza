<template>
  <div class="admin-page">
    <!-- Sidebar -->
    <aside class="admin-sidebar">
      <div class="sidebar-header">
        <span class="sidebar-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="20" height="20"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
        </span>
        <span class="sidebar-brand">{{ t('admin.panel') }}</span>
      </div>
      <nav class="sidebar-nav">
        <button class="nav-item" :class="{ active: activeSection === 'overview' }" @click="switchSection('overview')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" width="16" height="16"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/><line x1="2" y1="20" x2="22" y2="20"/></svg>
          {{ t('admin.overview') }}
        </button>
        <button class="nav-item" :class="{ active: activeSection === 'products' }" @click="switchSection('products')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
          {{ t('admin.products') }}
        </button>
        <button class="nav-item" :class="{ active: activeSection === 'categories' }" @click="switchSection('categories')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
          {{ t('admin.categories') }}
        </button>
        <button class="nav-item" :class="{ active: activeSection === 'users' }" @click="switchSection('users')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
          {{ t('admin.users') }}
        </button>
      </nav>
    </aside>

    <!-- Main content -->
    <main class="admin-content">
      <!-- ─── OVERVIEW ─────────────────────── -->
      <template v-if="activeSection === 'overview'">
        <div class="section-header">
          <h2>{{ t('admin.overview') }}</h2>
          <p class="section-sub">{{ t('admin.overviewSub') }}</p>
        </div>

        <div v-if="loading" class="loading-state">
          <div class="spinner"></div>
          <p>{{ t('admin.loading') }}</p>
        </div>

        <template v-else>
          <!-- Stats cards -->
          <div class="stats-row">
            <div class="stat-card stat-purple">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ products.length }}</span>
                <span class="stat-label">{{ t('admin.totalProducts') }}</span>
              </div>
            </div>
            <div class="stat-card stat-blue">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ categories.length }}</span>
                <span class="stat-label">{{ t('admin.totalCategories') }}</span>
              </div>
            </div>
            <div class="stat-card stat-orange">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ formatPrice(avgPrice) }}</span>
                <span class="stat-label">{{ t('admin.avgPrice') }}</span>
              </div>
            </div>
          </div>

          <!-- Quick mini table -->
          <div class="overview-panel">
            <h3 class="panel-title">{{ t('admin.recentProducts') }}</h3>
            <table class="data-table">
              <thead>
                <tr>
                  <th>ID</th>
                  <th>{{ t('admin.col.name') }}</th>
                  <th>{{ t('admin.col.price') }}</th>
                  <th>{{ t('admin.col.stock') }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="p in recentProducts" :key="p.id">
                  <td class="cell-id">#{{ p.id }}</td>
                  <td class="cell-name">{{ p.name }}</td>
                  <td class="cell-price">{{ formatPrice(p.price) }}</td>
                  <td>
                    <span class="stock-badge" :class="stockClass(p.stock)">
                      {{ p.stock ?? '—' }}
                    </span>
                  </td>
                </tr>
              </tbody>
            </table>
            <button class="view-all-btn" @click="activeSection = 'products'">
              {{ t('admin.viewAll') }} →
            </button>
          </div>
        </template>
      </template>

      <!-- ─── PRODUCTS TABLE ───────────────── -->
      <template v-if="activeSection === 'products'">
        <div class="section-header">
          <h2>{{ t('admin.products') }}</h2>
          <p class="section-sub">{{ t('admin.productsSub') }}</p>
        </div>

        <div v-if="loading" class="loading-state">
          <div class="spinner"></div>
          <p>{{ t('admin.loading') }}</p>
        </div>

        <template v-else>
          <!-- Toolbar -->
          <div class="table-toolbar">
            <div class="search-wrap">
              <span class="search-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="15" height="15"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
              </span>
              <input
                v-model="productSearch"
                type="text"
                :placeholder="t('admin.searchProducts')"
                class="search-input"
              />
            </div>
            <div class="toolbar-right">
              <span class="results-count">{{ filteredProducts.length }} {{ t('admin.results') }}</span>
            </div>
          </div>

          <div class="table-wrap">
            <table class="data-table sortable-table">
              <thead>
                <tr>
                  <th class="sortable" @click="toggleSort('id')" :class="sortClass('id')">
                    ID <span class="sort-arrow">{{ sortArrow('id') }}</span>
                  </th>
                  <th class="sortable" @click="toggleSort('name')" :class="sortClass('name')">
                    {{ t('admin.col.name') }} <span class="sort-arrow">{{ sortArrow('name') }}</span>
                  </th>
                  <th class="sortable" @click="toggleSort('price')" :class="sortClass('price')">
                    {{ t('admin.col.price') }} <span class="sort-arrow">{{ sortArrow('price') }}</span>
                  </th>
                  <th class="sortable" @click="toggleSort('stock')" :class="sortClass('stock')">
                    {{ t('admin.col.stock') }} <span class="sort-arrow">{{ sortArrow('stock') }}</span>
                  </th>
                  <th>{{ t('admin.col.category') }}</th>
                  <th>{{ t('admin.col.email') }}</th>
                  <th>{{ t('admin.col.status') }}</th>
                  <th>{{ t('admin.col.actions') }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-if="!filteredProducts.length">
                  <td colspan="8" class="no-data">{{ t('admin.noProducts') }}</td>
                </tr>
                <tr
                  v-for="(product, idx) in sortedProducts"
                  :key="product.id"
                  :class="{ 'row-alt': idx % 2 === 1 }"
                >
                  <td class="cell-id">#{{ product.id }}</td>
                  <td class="cell-name">{{ product.name }}</td>
                  <td class="cell-price">{{ formatPrice(product.price) }}</td>
                  <td>
                    <span class="stock-badge" :class="stockClass(product.stock)">{{ product.stock ?? '—' }}</span>
                  </td>
                  <td>
                    <span class="cat-chip">{{ product.category_name ?? getCategoryName(product.category_id) }}</span>
                  </td>
                  <td class="cell-vendor">{{ product.vendor_email ?? '—' }}</td>
                  <td>
                    <span class="status-badge" :class="product.active ? 'status-active' : 'status-inactive'">
                      {{ product.active ? t('admin.statusActive') : t('admin.statusInactive') }}
                    </span>
                  </td>
                  <td class="cell-actions">
                    <button
                      class="toggle-btn"
                      :class="product.active ? 'toggle-deactivate' : 'toggle-activate'"
                      :disabled="togglingId === product.id"
                      @click="toggleActive(product)"
                    >
                      <span v-if="togglingId === product.id" class="spinner-xs"></span>
                      <span v-else>{{ product.active ? t('admin.deactivate') : t('admin.activate') }}</span>
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </template>
      </template>

      <!-- ─── CATEGORIES ───────────────────── -->
      <template v-if="activeSection === 'categories'">
        <div class="section-header">
          <h2>{{ t('admin.categories') }}</h2>
          <p class="section-sub">{{ t('admin.categoriesSub') }}</p>
        </div>

        <div v-if="loading" class="loading-state">
          <div class="spinner"></div>
          <p>{{ t('admin.loading') }}</p>
        </div>

        <template v-else>
          <div class="create-category-card">
            <h3 class="panel-title">{{ t('admin.createCategory') }}</h3>
            <form @submit.prevent="submitCategory" class="create-form">
              <input
                v-model="newCategoryName"
                type="text"
                class="form-input"
                :placeholder="t('admin.categoryNamePlaceholder')"
                :disabled="creatingCategory"
              />
              <button type="submit" class="btn-primary" :disabled="creatingCategory || !newCategoryName.trim()">
                <span v-if="creatingCategory" class="spinner-xs"></span>
                <span v-else>{{ t('admin.categoryCreateBtn') }}</span>
              </button>
            </form>
            <Transition name="fade">
              <div v-if="categoryFlash" class="flash-msg" :class="'flash-' + categoryFlash.type">
                {{ categoryFlash.text }}
              </div>
            </Transition>
          </div>

          <div class="categories-grid">
            <div
              v-for="(cat, idx) in categories"
              :key="cat.id"
              class="cat-card"
              :style="{ '--accent': catColors[idx % catColors.length] }"
            >
              <div class="cat-stripe"></div>
              <div class="cat-body">
                <span class="cat-id">#{{ cat.id }}</span>
                <h4 class="cat-name">{{ cat.name }}</h4>
                <span class="cat-count">
                  {{ productCountByCategory(cat.id) }} {{ t('admin.products') }}
                </span>
              </div>
            </div>

            <div v-if="!categories.length" class="empty-state">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" width="48" height="48"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
              <p>{{ t('admin.noCategories') }}</p>
            </div>
          </div>
        </template>
      </template>

      <!-- ─── USERS ────────────────────────── -->
      <template v-if="activeSection === 'users'">
        <div class="section-header">
          <h2>{{ t('admin.users') }}</h2>
          <p class="section-sub">{{ t('admin.usersSub') }}</p>
        </div>

        <div v-if="loadingUsers" class="loading-state">
          <div class="spinner"></div>
          <p>{{ t('admin.loading') }}</p>
        </div>

        <template v-else>
          <!-- Stats -->
          <div class="stats-row" style="margin-bottom:24px">
            <div class="stat-card stat-purple">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ users.length }}</span>
                <span class="stat-label">{{ t('admin.totalUsers') }}</span>
              </div>
            </div>
            <div class="stat-card stat-blue">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ users.filter(u => u.role === 1).length }}</span>
                <span class="stat-label">{{ t('admin.roleVendor') }}</span>
              </div>
            </div>
            <div class="stat-card stat-orange">
              <div class="stat-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="40" height="40"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>
              </div>
              <div class="stat-info">
                <span class="stat-number">{{ users.filter(u => u.role === 0).length }}</span>
                <span class="stat-label">{{ t('admin.roleBuyer') }}</span>
              </div>
            </div>
          </div>

          <!-- Flash -->
          <transition name="slide-down">
            <div v-if="userFlash" :class="['alert-banner', userFlash.type === 'success' ? 'alert-success' : 'alert-error']">
              {{ userFlash.text }}
            </div>
          </transition>

          <!-- Table -->
          <div class="table-wrap">
            <table class="data-table">
              <thead>
                <tr>
                  <th>ID</th>
                  <th>{{ t('admin.col.email') }}</th>
                  <th>{{ t('admin.col.role') }}</th>
                  <th>{{ t('admin.col.created') }}</th>
                  <th>{{ t('admin.col.actions') }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-if="!users.length">
                  <td colspan="5" class="no-data">{{ t('admin.noUsers') }}</td>
                </tr>
                <tr
                  v-for="(user, idx) in users"
                  :key="user.id"
                  :class="{ 'row-alt': idx % 2 === 1 }"
                >
                  <td class="cell-id">#{{ user.id }}</td>
                  <td class="cell-name">{{ user.email }}</td>
                  <td>
                    <span class="role-badge" :class="roleBadgeClass(user.role)">
                      {{ roleLabel(user.role) }}
                    </span>
                  </td>
                  <td class="cell-date">{{ formatDate(user.created_at) }}</td>
                  <td>
                    <button
                      v-if="user.role !== 2"
                      class="delete-user-btn"
                      :disabled="deletingUserId === user.id"
                      @click="deleteUser(user)"
                    >
                      <span v-if="deletingUserId === user.id" class="spinner-sm"></span>
                      <template v-else>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="13" height="13"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/></svg>
                        {{ t('admin.deleteUser') }}
                      </template>
                    </button>
                    <span v-else class="admin-self-tag">—</span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </template>
      </template>
    </main>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { productsApi } from '@/api/products'
import { adminApi } from '@/api/admin'

const { t } = useI18n()

interface Product {
  id: number
  name: string
  price: number | string
  stock?: number
  active?: boolean
  category_id?: number
  category_name?: string
  vendor_email?: string
}

interface Category {
  id: number
  name: string
}

interface AdminUser {
  id: number
  email: string
  role: number
  created_at: string
}

type SortKey = 'id' | 'name' | 'price' | 'stock'

const activeSection = ref<'overview' | 'products' | 'categories' | 'users'>('overview')
const loading     = ref(false)
const products    = ref<Product[]>([])
const categories  = ref<Category[]>([])
const productSearch = ref('')
const sortKey     = ref<SortKey>('id')
const sortDir     = ref<'asc' | 'desc'>('asc')
const togglingId  = ref<number | null>(null)

const newCategoryName = ref('')
const creatingCategory = ref(false)
const categoryFlash = ref<{ type: 'success' | 'error', text: string } | null>(null)

const catColors = ['#e47911', '#6366f1', '#10b981', '#f43f5e', '#3b82f6', '#8b5cf6', '#f59e0b']

// Computed
const avgPrice = computed(() => {
  if (!products.value.length) return 0
  const sum = products.value.reduce((acc, p) => {
    const n = typeof p.price === 'string' ? parseFloat(p.price) : p.price
    return acc + (isNaN(n) ? 0 : n)
  }, 0)
  return sum / products.value.length
})

const recentProducts = computed(() => {
  return [...products.value]
    .sort((a, b) => b.id - a.id)
    .slice(0, 6)
})

const filteredProducts = computed(() => {
  const q = productSearch.value.toLowerCase().trim()
  if (!q) return products.value
  return products.value.filter(p =>
    p.name.toLowerCase().includes(q) ||
    String(p.id).includes(q) ||
    getCategoryName(p.category_id).toLowerCase().includes(q)
  )
})

const sortedProducts = computed(() => {
  return [...filteredProducts.value].sort((a, b) => {
    let va: number | string = a[sortKey.value] ?? ''
    let vb: number | string = b[sortKey.value] ?? ''
    if (sortKey.value === 'price') {
      va = typeof va === 'string' ? parseFloat(va) : va
      vb = typeof vb === 'string' ? parseFloat(vb) : vb
    }
    if (typeof va === 'number' && typeof vb === 'number') {
      return sortDir.value === 'asc' ? va - vb : vb - va
    }
    const sa = String(va).toLowerCase()
    const sb = String(vb).toLowerCase()
    return sortDir.value === 'asc' ? sa.localeCompare(sb) : sb.localeCompare(sa)
  })
})

// Helpers
function formatPrice(price: number | string | undefined): string {
  const n = typeof price === 'string' ? parseFloat(price) : (price ?? 0)
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(isNaN(n) ? 0 : n)
}

function getCategoryName(catId?: number): string {
  if (!catId) return '—'
  return categories.value.find(c => c.id === catId)?.name || String(catId)
}

function productCountByCategory(catId: number): number {
  return products.value.filter(p => p.category_id === catId).length
}

function stockClass(stock?: number): string {
  if (stock == null) return 'badge-grey'
  if (stock === 0) return 'badge-red'
  if (stock < 5) return 'badge-orange'
  return 'badge-green'
}

// Sort
function toggleSort(key: SortKey) {
  if (sortKey.value === key) {
    sortDir.value = sortDir.value === 'asc' ? 'desc' : 'asc'
  } else {
    sortKey.value = key
    sortDir.value = 'asc'
  }
}

function sortClass(key: SortKey): string {
  return sortKey.value === key ? 'sort-active' : ''
}

function sortArrow(key: SortKey): string {
  if (sortKey.value !== key) return '↕'
  return sortDir.value === 'asc' ? '↑' : '↓'
}

// Data loading
async function loadAll() {
  loading.value = true
  try {
    const [prodRes, catRes] = await Promise.all([
      adminApi.getProducts(),
      productsApi.getCategories(),
    ])
    products.value = Array.isArray(prodRes.data) ? prodRes.data : []

    const catRaw = catRes.data
    if (Array.isArray(catRaw)) categories.value = catRaw
    else if (Array.isArray(catRaw?.data)) categories.value = catRaw.data
    else categories.value = []
  } catch {
    products.value = []
    categories.value = []
  } finally {
    loading.value = false
  }
}

// ── Users ────────────────────────────────────────────────────────────────────
const users         = ref<AdminUser[]>([])
const loadingUsers  = ref(false)
const deletingUserId = ref<number | null>(null)
const userFlash     = ref<{ type: 'success' | 'error'; text: string } | null>(null)

function roleLabel(role: number): string {
  if (role === 2) return t('admin.roleAdmin')
  if (role === 1) return t('admin.roleVendor')
  return t('admin.roleBuyer')
}

function roleBadgeClass(role: number): string {
  if (role === 2) return 'role-admin'
  if (role === 1) return 'role-vendor'
  return 'role-buyer'
}

function formatDate(iso: string): string {
  return new Date(iso).toLocaleDateString('es-ES', { day: '2-digit', month: 'short', year: 'numeric' })
}

async function loadUsers() {
  loadingUsers.value = true
  try {
    const res = await adminApi.getUsers()
    users.value = Array.isArray(res.data) ? res.data : []
  } catch {
    users.value = []
  } finally {
    loadingUsers.value = false
  }
}

async function deleteUser(user: AdminUser) {
  if (!window.confirm(`${t('admin.confirmDelete')} ${user.email}?`)) return
  deletingUserId.value = user.id
  try {
    await adminApi.deleteUser(user.id)
    users.value = users.value.filter(u => u.id !== user.id)
    userFlash.value = { type: 'success', text: t('admin.deleteSuccess') }
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string } } }
    userFlash.value = { type: 'error', text: err?.response?.data?.error ?? t('common.error') }
  } finally {
    deletingUserId.value = null
    setTimeout(() => { userFlash.value = null }, 3000)
  }
}

function switchSection(section: 'overview' | 'products' | 'categories' | 'users') {
  activeSection.value = section
  if (section === 'users' && users.value.length === 0) loadUsers()
}

onMounted(loadAll)

async function toggleActive(product: Product) {
  togglingId.value = product.id
  try {
    await adminApi.toggleProduct(product.id, !product.active)
    const found = products.value.find(p => p.id === product.id)
    if (found) found.active = !product.active
  } catch {
    // silently fail — state stays unchanged
  } finally {
    togglingId.value = null
  }
}

async function submitCategory() {
  const name = newCategoryName.value.trim()
  if (!name) return
  creatingCategory.value = true
  categoryFlash.value = null
  try {
    const res = await productsApi.createCategory({ category: { name } })
    const createdCat = res.data.data ? res.data.data : res.data
    categories.value.unshift(createdCat)
    newCategoryName.value = ''
    categoryFlash.value = { type: 'success', text: t('admin.categoryCreateSuccess') }
  } catch (e) {
    categoryFlash.value = { type: 'error', text: t('admin.categoryCreateError') }
  } finally {
    creatingCategory.value = false
    setTimeout(() => { categoryFlash.value = null }, 3000)
  }
}
</script>

<style scoped>
.admin-page {
  display: flex;
  min-height: calc(100vh - 64px);
  background: var(--bg);
}

/* ─── Sidebar ─────────────────────────── */
.admin-sidebar {
  width: 220px;
  flex-shrink: 0;
  background: var(--nav-bg);
  border-right: 1px solid rgba(255,255,255,0.06);
  display: flex;
  flex-direction: column;
  padding: 1.5rem 0 2rem;
  position: sticky;
  top: 0;
  height: calc(100vh - 64px);
  overflow-y: auto;
}
.sidebar-header {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0 1.2rem 1.5rem;
  border-bottom: 1px solid rgba(255,255,255,0.08);
  margin-bottom: 0.5rem;
}
.sidebar-icon { display: flex; align-items: center; color: var(--primary); }
.sidebar-brand { font-size: 1rem; font-weight: 700; color: #e2e8f0; }

.sidebar-nav { display: flex; flex-direction: column; gap: 0.2rem; padding: 0 0.7rem; }
.nav-item {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.65rem 0.9rem;
  border: none;
  border-radius: 8px;
  background: transparent;
  color: #a0aec0;
  font-size: 0.88rem;
  cursor: pointer;
  transition: all 0.2s;
  text-align: left;
}
.nav-item:hover { background: rgba(255,255,255,0.06); color: #e2e8f0; }
.nav-item.active { background: var(--primary); color: #fff; font-weight: 600; }

/* ─── Content ─────────────────────────── */
.admin-content {
  flex: 1;
  padding: 2rem 2.5rem 4rem;
  overflow-y: auto;
}
.section-header { margin-bottom: 1.8rem; }
.section-header h2 { font-size: 1.6rem; font-weight: 700; color: var(--text); margin: 0 0 0.3rem; }
.section-sub { color: var(--text-muted); font-size: 0.9rem; margin: 0; }

/* ─── Stats Row ───────────────────────── */
.stats-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1.2rem;
  margin-bottom: 2rem;
}
@media (max-width: 800px) {
  .stats-row { grid-template-columns: 1fr; }
}
.stat-card {
  border-radius: var(--r-xl);
  padding: 1.5rem 1.8rem;
  display: flex;
  align-items: center;
  gap: 1.2rem;
  border: 1px solid transparent;
  transition: transform 0.2s, box-shadow 0.2s;
}
.stat-card:hover { transform: translateY(-3px); box-shadow: var(--shadow-md); }
.stat-purple { background: linear-gradient(135deg, #6366f122, #8b5cf622); border-color: #6366f133; }
.stat-blue   { background: linear-gradient(135deg, #3b82f622, #60a5fa22); border-color: #3b82f633; }
.stat-orange { background: linear-gradient(135deg, #e4791122, #f59e0b22); border-color: #e4791133; }

.stat-icon { display: flex; align-items: center; justify-content: center; opacity: 0.75; }
.stat-info { display: flex; flex-direction: column; gap: 0.2rem; }
.stat-number { font-size: 2rem; font-weight: 800; color: var(--text); line-height: 1; }
.stat-label { font-size: 0.82rem; color: var(--text-muted); font-weight: 500; }

/* ─── Overview Panel ──────────────────── */
.overview-panel {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  padding: 1.5rem;
  box-shadow: var(--shadow-sm);
}
.panel-title {
  font-size: 1rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 1.2rem;
}
.view-all-btn {
  display: block;
  width: 100%;
  margin-top: 1rem;
  padding: 0.55rem;
  background: none;
  border: 1px solid var(--border);
  border-radius: 8px;
  color: var(--primary);
  font-size: 0.88rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s;
  text-align: center;
}
.view-all-btn:hover { background: var(--bg-secondary); }

/* ─── Toolbar ─────────────────────────── */
.table-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  margin-bottom: 1rem;
}
.search-wrap {
  position: relative;
  flex: 1;
  max-width: 380px;
}
.search-icon {
  position: absolute;
  left: 0.75rem;
  top: 50%;
  transform: translateY(-50%);
  pointer-events: none;
  font-size: 0.9rem;
}
.search-input {
  width: 100%;
  padding: 0.55rem 0.9rem 0.55rem 2.2rem;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  background: var(--bg);
  color: var(--text);
  font-size: 0.88rem;
  outline: none;
  transition: border-color 0.2s;
  box-sizing: border-box;
}
.search-input:focus { border-color: var(--primary); }
.toolbar-right { display: flex; align-items: center; gap: 0.8rem; }
.results-count { font-size: 0.82rem; color: var(--text-muted); }

/* ─── Table ───────────────────────────── */
.table-wrap {
  overflow-x: auto;
  border-radius: var(--r-lg);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}
.data-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.88rem;
}
.data-table thead {
  background: var(--bg-secondary);
}
.data-table th {
  padding: 0.75rem 1rem;
  text-align: left;
  font-weight: 700;
  color: var(--text);
  font-size: 0.8rem;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  border-bottom: 1px solid var(--border);
  white-space: nowrap;
}
.data-table td {
  padding: 0.7rem 1rem;
  border-bottom: 1px solid var(--border);
  color: var(--text);
}
.data-table tbody tr:last-child td { border-bottom: none; }
.data-table tbody tr { transition: background 0.15s; }
.data-table tbody tr:hover { background: var(--bg-secondary); }
.row-alt { background: rgba(0,0,0,0.018); }
[data-theme='dark'] .row-alt { background: rgba(255,255,255,0.018); }

/* Sortable */
.sortable { cursor: pointer; user-select: none; }
.sortable:hover { color: var(--primary); }
.sort-active { color: var(--primary); }
.sort-arrow { margin-left: 0.25rem; font-size: 0.75rem; opacity: 0.7; }

.cell-id { color: var(--text-muted); font-family: monospace; }
.cell-name { font-weight: 500; }
.cell-price { font-weight: 700; color: var(--primary); }
.cell-vendor { font-size: 0.82rem; color: var(--text-muted); }
.no-data { text-align: center; padding: 3rem !important; color: var(--text-muted); }

/* Badges */
.stock-badge {
  display: inline-block;
  font-size: 0.75rem;
  font-weight: 600;
  border-radius: 12px;
  padding: 0.15rem 0.6rem;
}
.badge-green  { background: var(--success-bg); color: var(--success-text); border: 1px solid var(--success-border); }
.badge-orange { background: var(--warning-bg); color: var(--warning-text); border: 1px solid var(--warning-border); }
.badge-red    { background: var(--error-bg); color: var(--error-text); border: 1px solid var(--error-border); }
.badge-grey   { background: var(--bg-secondary); color: var(--text-muted); border: 1px solid var(--border); }

.cat-chip {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 0.1rem 0.55rem;
  font-size: 0.78rem;
  color: var(--text);
}

/* ─── Categories Grid & Form ─────────────────── */
.create-category-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  padding: 1.5rem;
  margin-bottom: 2rem;
  box-shadow: var(--shadow-sm);
}
.create-form {
  display: flex;
  gap: 1rem;
  margin-bottom: 0.5rem;
}
.form-input {
  flex: 1;
  padding: 0.65rem 1rem;
  border: 1px solid var(--border);
  border-radius: 8px;
  background: var(--bg);
  color: var(--text);
  font-size: 0.95rem;
  transition: border-color 0.2s;
}
.form-input:focus { border-color: var(--primary); outline: none; }
.btn-primary {
  background: var(--primary);
  color: #fff;
  border: none;
  border-radius: 8px;
  padding: 0 1.5rem;
  font-size: 0.95rem;
  font-weight: 600;
  cursor: pointer;
  transition: opacity 0.2s;
  display: flex;
  align-items: center;
  justify-content: center;
}
.btn-primary:hover:not(:disabled) { opacity: 0.9; }
.btn-primary:disabled { opacity: 0.6; cursor: not-allowed; }
.flash-msg {
  margin-top: 1rem;
  padding: 0.75rem 1rem;
  border-radius: 8px;
  font-size: 0.9rem;
  font-weight: 500;
}
.flash-success { background: var(--success-bg); color: var(--success-text); border: 1px solid var(--success-border); }
.flash-error { background: var(--error-bg); color: var(--error-text); border: 1px solid var(--error-border); }
.fade-enter-active, .fade-leave-active { transition: opacity 0.3s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }

.categories-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
  gap: 1.1rem;
}
.cat-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  transition: transform 0.2s, box-shadow 0.2s, border-color 0.2s;
}
.cat-card:hover {
  transform: translateY(-3px);
  box-shadow: var(--shadow-md);
  border-color: var(--primary-border);
}
.cat-stripe {
  height: 5px;
  background: var(--accent, var(--primary));
}
.cat-body {
  padding: 1rem 1.2rem;
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}
.cat-id { font-size: 0.72rem; color: var(--text-muted); font-family: monospace; }
.cat-name { font-size: 1rem; font-weight: 700; color: var(--text); margin: 0; }
.cat-count { font-size: 0.78rem; color: var(--text-muted); }

/* ─── Loading / Empty ─────────────────── */
.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 4rem 0;
  color: var(--text-muted);
}
.spinner {
  width: 42px;
  height: 42px;
  border: 3px solid var(--border);
  border-top-color: var(--primary);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}
.empty-state {
  grid-column: 1 / -1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.8rem;
  padding: 4rem 0;
  color: var(--text-muted);
  font-size: 1rem;
}
.empty-state svg { opacity: 0.35; }

@keyframes spin { to { transform: rotate(360deg); } }

/* ── Status badge ─────────────────────────────────────────────────── */
.status-badge {
  display: inline-block;
  font-size: 0.72rem;
  font-weight: 700;
  border-radius: 999px;
  padding: 0.18rem 0.65rem;
  letter-spacing: 0.03em;
  text-transform: uppercase;
}
.status-active {
  background: #c6f6d5;
  color: #276749;
}
.status-inactive {
  background: var(--bg-secondary);
  color: var(--text-muted);
  border: 1px solid var(--border);
}
[data-theme='dark'] .status-active  { background: #1c4532; color: #9ae6b4; }
[data-theme='dark'] .status-inactive { background: rgba(255,255,255,0.05); }

/* ── Toggle action button ────────────────────────────────────────── */
.cell-actions { white-space: nowrap; }

.toggle-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  font-size: 0.75rem;
  font-weight: 600;
  border-radius: 6px;
  border: 1px solid transparent;
  cursor: pointer;
  transition: opacity 0.2s, transform 0.15s;
  white-space: nowrap;
}

.toggle-btn:hover:not(:disabled) { opacity: 0.85; transform: translateY(-1px); }
.toggle-btn:disabled { opacity: 0.45; cursor: not-allowed; }

.toggle-deactivate {
  background: rgba(220, 53, 69, 0.08);
  border-color: rgba(220, 53, 69, 0.3);
  color: #d93025;
}
.toggle-deactivate:hover:not(:disabled) {
  background: rgba(220, 53, 69, 0.15);
}

.toggle-activate {
  background: rgba(22, 163, 74, 0.08);
  border-color: rgba(22, 163, 74, 0.3);
  color: #15803d;
}
.toggle-activate:hover:not(:disabled) {
  background: rgba(22, 163, 74, 0.15);
}

/* ── Spinner xs ────────────────────────────────────────────────────── */
.spinner-xs {
  width: 11px;
  height: 11px;
  border: 2px solid rgba(0,0,0,0.12);
  border-top-color: currentColor;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
  vertical-align: middle;
}

/* ─── Users section ──────────────────── */
.role-badge {
  display: inline-block;
  font-size: 0.72rem;
  font-weight: 700;
  border-radius: 999px;
  padding: 0.18rem 0.65rem;
  text-transform: uppercase;
  letter-spacing: 0.03em;
}
.role-admin  { background: #e9d8fd; color: #553c9a; }
.role-vendor { background: #feebc8; color: #744210; }
.role-buyer  { background: #bee3f8; color: #2c5282; }
[data-theme='dark'] .role-admin  { background: #44337a; color: #d6bcfa; }
[data-theme='dark'] .role-vendor { background: #3d2408; color: #f6ad55; }
[data-theme='dark'] .role-buyer  { background: #1a365d; color: #90cdf4; }

.cell-date { color: var(--text-muted); font-size: 0.85rem; }

.delete-user-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  font-size: 0.78rem;
  font-weight: 600;
  border-radius: 6px;
  border: 1px solid rgba(220, 53, 69, 0.3);
  background: rgba(220, 53, 69, 0.08);
  color: #d93025;
  cursor: pointer;
  transition: background 0.15s;
}
.delete-user-btn:hover:not(:disabled) { background: rgba(220, 53, 69, 0.18); }
.delete-user-btn:disabled { opacity: 0.5; cursor: not-allowed; }

.admin-self-tag { color: var(--text-muted); font-size: 0.85rem; }

.alert-banner {
  border-radius: 8px;
  padding: 0.75rem 1rem;
  font-size: 0.9rem;
  font-weight: 500;
  margin-bottom: 1rem;
}
.alert-success { background: var(--success-bg); color: var(--success-text); border: 1px solid var(--success-border); }
.alert-error   { background: var(--error-bg); color: var(--error-text); border: 1px solid var(--error-border); }

.spinner-sm {
  width: 11px; height: 11px;
  border: 2px solid rgba(0,0,0,0.12);
  border-top-color: currentColor;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
  vertical-align: middle;
}

@media (max-width: 768px) {
  .admin-page { flex-direction: column; }
  .admin-sidebar { width: 100%; height: auto; position: static; flex-direction: row; flex-wrap: wrap; padding: 1rem; }
  .admin-content { padding: 1.5rem 1rem 3rem; }
}
</style>
