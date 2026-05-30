<template>
  <div class="vendor-page">
    <!-- Sidebar + Content layout -->
    <aside class="vendor-sidebar">
      <div class="sidebar-header">
        <span class="sidebar-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="20" height="20"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
        </span>
        <span class="sidebar-brand">{{ t('vendor.myStore') }}</span>
      </div>
      <nav class="sidebar-nav">
        <button class="nav-item" :class="{ active: activeTab === 'create' }" @click="activeTab = 'create'">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" width="16" height="16"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
          {{ t('vendor.createProduct') }}
        </button>
        <button class="nav-item" :class="{ active: activeTab === 'products' }" @click="activeTab = 'products'">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
          {{ t('vendor.myProducts') }}
        </button>
        <button class="nav-item" :class="{ active: activeTab === 'orders' }" @click="switchToOrders">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
          {{ t('vendor.myOrders') }}
        </button>
      </nav>

      <!-- Sidebar Stats -->
      <div class="sidebar-stats">
        <div class="stat-pill">
          <span class="stat-val">{{ myProducts.length }}</span>
          <span class="stat-lbl">{{ t('vendor.totalProducts') }}</span>
        </div>
        <div class="stat-pill">
          <span class="stat-val">{{ categories.length }}</span>
          <span class="stat-lbl">{{ t('vendor.categories') }}</span>
        </div>
        <div class="stat-pill">
          <span class="stat-val">{{ vendorOrders.length }}</span>
          <span class="stat-lbl">{{ t('vendor.totalOrders') }}</span>
        </div>
      </div>
    </aside>

    <main class="vendor-content">
      <!-- === CREATE PRODUCT TAB === -->
      <section v-if="activeTab === 'create'" class="tab-section">
        <div class="section-header">
          <h2>{{ editMode ? t('vendor.editProduct') : t('vendor.createProduct') }}</h2>
          <p class="section-sub">{{ t('vendor.createSub') }}</p>
        </div>

        <!-- Success banner -->
        <transition name="slide-down">
          <div v-if="createSuccess" class="alert-success">
            {{ t('vendor.createSuccess') }}
          </div>
        </transition>

        <!-- Error banner -->
        <transition name="slide-down">
          <div v-if="createError" class="alert-error">
            {{ createError }}
          </div>
        </transition>

        <form class="product-form" @submit.prevent="submitCreate" novalidate>
          <div class="form-row">
            <div class="form-group">
              <label for="p-name">{{ t('vendor.form.name') }} <span class="required">*</span></label>
              <input
                id="p-name"
                v-model="form.name"
                type="text"
                :placeholder="t('vendor.form.namePlaceholder')"
                required
                :class="{ 'input-error': formErrors.name }"
              />
              <span v-if="formErrors.name" class="field-error">{{ formErrors.name }}</span>
            </div>
            <div class="form-group">
              <label for="p-price">{{ t('vendor.form.price') }} <span class="required">*</span></label>
              <div class="input-prefix-wrap">
                <span class="input-prefix">€</span>
                <input
                  id="p-price"
                  v-model.number="form.price"
                  type="number"
                  min="0.01"
                  step="0.01"
                  :placeholder="t('vendor.form.pricePlaceholder')"
                  required
                  :class="{ 'input-error': formErrors.price }"
                />
              </div>
              <span v-if="formErrors.price" class="field-error">{{ formErrors.price }}</span>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="p-stock">{{ t('vendor.form.stock') }}</label>
              <input
                id="p-stock"
                v-model.number="form.stock"
                type="number"
                min="0"
                :placeholder="t('vendor.form.stockPlaceholder')"
              />
            </div>
            <div class="form-group">
              <label for="p-category">{{ t('vendor.form.category') }}</label>
              <select id="p-category" v-model.number="form.category_id">
                <option value="">{{ t('vendor.form.selectCategory') }}</option>
                <option
                  v-for="cat in categories"
                  :key="cat.id"
                  :value="cat.id"
                >{{ cat.name }}</option>
              </select>
            </div>
          </div>

          <div class="form-group full-width">
            <label for="p-desc">{{ t('vendor.form.description') }}</label>
            <textarea
              id="p-desc"
              v-model="form.description"
              rows="4"
              :placeholder="t('vendor.form.descriptionPlaceholder')"
            ></textarea>
          </div>

          <div class="form-actions">
            <button v-if="editMode" type="button" class="btn-secondary" @click="cancelEdit">
              {{ t('common.cancel') }}
            </button>
            <button v-else type="button" class="btn-secondary" @click="resetForm">
              {{ t('vendor.form.clear') }}
            </button>
            <button type="submit" class="btn-primary" :disabled="creating">
              <span v-if="creating" class="mini-spinner"></span>
              <template v-else>
                {{ editMode ? t('vendor.saveChanges') : t('vendor.form.create') }}
              </template>
            </button>
          </div>
        </form>
      </section>

      <!-- === MY PRODUCTS TAB === -->
      <section v-if="activeTab === 'products'" class="tab-section">
        <div class="section-header">
          <h2>{{ t('vendor.myProducts') }}</h2>
          <p class="section-sub">{{ t('vendor.productsSub') }}</p>
        </div>

        <!-- Loading -->
        <div v-if="loadingProducts" class="loading-state">
          <div class="spinner"></div>
          <p>{{ t('vendor.loadingProducts') }}</p>
        </div>

        <template v-else>
          <!-- Search -->
          <div class="table-toolbar">
            <div class="search-wrap">
              <span class="search-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="15" height="15"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
              </span>
              <input
                v-model="productSearch"
                type="text"
                :placeholder="t('vendor.searchProducts')"
                class="search-input"
              />
            </div>
            <span class="results-count">
              {{ filteredProducts.length }} {{ t('vendor.results') }}
            </span>
          </div>

          <!-- Empty -->
          <div v-if="!filteredProducts.length" class="empty-table">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" class="empty-icon-svg"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
            <p>{{ t('vendor.noProducts') }}</p>
          </div>

          <!-- Cards grid -->
          <div v-else class="products-card-grid">
            <div
              v-for="product in filteredProducts"
              :key="product.id"
              class="product-card"
            >
              <div class="product-card-header">
                <span class="product-id">#{{ product.id }}</span>
                <span class="product-badge" :class="stockClass(product.stock)">
                  {{ stockLabel(product.stock) }}
                </span>
              </div>
              <h4 class="product-card-name">{{ product.name }}</h4>
              <div class="product-card-meta">
                <div class="meta-item">
                  <span class="meta-lbl">{{ t('vendor.price') }}</span>
                  <span class="meta-val price-val">{{ formatPrice(product.price) }}</span>
                </div>
                <div class="meta-item">
                  <span class="meta-lbl">{{ t('vendor.stock') }}</span>
                  <span class="meta-val">{{ product.stock ?? '—' }}</span>
                </div>
                <div class="meta-item">
                  <span class="meta-lbl">{{ t('vendor.category') }}</span>
                  <span class="meta-val cat-chip">{{ getCategoryName(product.category_id) }}</span>
                </div>
              </div>
              <div class="product-card-actions">
                <button class="card-btn edit-btn" @click="editProduct(product)">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="14" height="14"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                  {{ t('vendor.edit') }}
                </button>
                <button class="card-btn delete-btn" :disabled="deletingId === product.id" @click="deleteProduct(product.id)">
                  <span v-if="deletingId === product.id" class="mini-spinner-dark"></span>
                  <template v-else>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="14" height="14"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/></svg>
                    {{ t('vendor.delete') }}
                  </template>
                </button>
              </div>
            </div>
          </div>
        </template>
      </section>

      <!-- === ORDERS TAB === -->
      <section v-if="activeTab === 'orders'" class="tab-section">
        <div class="section-header">
          <h2>{{ t('vendor.myOrders') }}</h2>
          <p class="section-sub">{{ t('vendor.ordersSub') }}</p>
        </div>

        <div v-if="loadingOrders" class="vendor-orders-skeleton">
          <div v-for="i in 3" :key="i" class="skeleton-row"></div>
        </div>

        <div v-else-if="ordersError" class="alert-error">
          {{ ordersError }}
        </div>

        <div v-else-if="!vendorOrders.length" class="empty-orders">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" class="empty-orders-svg"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
          <p>{{ t('vendor.noOrders') }}</p>
        </div>

        <div v-else class="vendor-orders-list">
          <div
            v-for="order in vendorOrders"
            :key="order.id"
            class="vendor-order-card"
          >
            <div class="vo-header">
              <div class="vo-meta">
                <span class="vo-id">#{{ order.id }}</span>
                <span class="vo-buyer">{{ order.buyer_email }}</span>
                <time class="vo-date">{{ formatDate(order.created_at) }}</time>
              </div>
              <div class="vo-right">
                <span class="vo-badge" :class="`vo-badge--${order.status}`">
                  {{ t(`vendor.orderStatus.${order.status}`) }}
                </span>
                <span class="vo-total">{{ formatPrice(order.total_price) }}</span>
              </div>
            </div>

            <div class="vo-body">
              <div class="vo-address" v-if="order.address">
                {{ order.address }}
              </div>
              <ul class="vo-items">
                <li v-for="item in order.items" :key="item.id" class="vo-item">
                  <span class="vo-item-id">Producto #{{ item.product_id }}</span>
                  <span class="vo-item-qty">x{{ item.quantity }}</span>
                  <span class="vo-item-price">{{ formatPrice(item.unit_price) }} c/u</span>
                </li>
              </ul>
            </div>

            <div class="vo-footer">
              <button
                v-if="order.status === 'paid'"
                class="vo-btn vo-btn-ship"
                :disabled="updatingOrderId === order.id"
                @click="setOrderStatus(order.id, 'shipped')"
              >
                <span v-if="updatingOrderId === order.id" class="mini-spinner"></span>
                <template v-else>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="16" height="16"><rect x="1" y="3" width="15" height="13"/><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg>
                  {{ t('vendor.markShipped') }}
                </template>
              </button>
              <button
                v-if="order.status === 'shipped'"
                class="vo-btn vo-btn-deliver"
                :disabled="updatingOrderId === order.id"
                @click="setOrderStatus(order.id, 'delivered')"
              >
                <span v-if="updatingOrderId === order.id" class="mini-spinner"></span>
                <template v-else>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" width="15" height="15"><polyline points="20 6 9 17 4 12"/></svg>
                  {{ t('vendor.markDelivered') }}
                </template>
              </button>
              <span v-if="order.status === 'delivered'" class="vo-done-note">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" width="15" height="15"><polyline points="20 6 9 17 4 12"/></svg>
                {{ t('vendor.orderDelivered') }}
              </span>
            </div>
          </div>
        </div>
      </section>
    </main>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { productsApi } from '@/api/products'
import { vendorApi } from '@/api/vendor'
import { useAuthStore } from '@/stores/auth'

const { t } = useI18n()
const auth = useAuthStore()

interface Category {
  id: number
  name: string
}

interface Product {
  id: number
  name: string
  price: number | string
  stock?: number
  category_id?: number
  description?: string
  user_id?: number
}

interface FormErrors {
  name?: string
  price?: string
}

interface VendorOrderItem {
  id: number
  product_id: number
  quantity: number
  unit_price: number | string
}

interface VendorOrder {
  id: number
  status: string
  total_price: number | string
  address?: string
  created_at: string
  buyer_email?: string
  items: VendorOrderItem[]
}

const activeTab = ref<'create' | 'products' | 'orders'>('create')

// Categories
const categories = ref<Category[]>([])

// Products
const products = ref<Product[]>([])
const loadingProducts = ref(false)
const productSearch = ref('')

// Create form
const creating = ref(false)
const createSuccess = ref(false)
const createError = ref('')
const formErrors = reactive<FormErrors>({})

const editMode = ref(false)
const editingId = ref<number | null>(null)
const deletingId = ref<number | null>(null)

const form = reactive({
  name: '',
  price: null as number | null,
  description: '',
  stock: null as number | null,
  category_id: '' as number | '',
})

// Vendor orders
const vendorOrders = ref<VendorOrder[]>([])
const loadingOrders = ref(false)
const ordersError = ref('')
const ordersLoaded = ref(false)
const updatingOrderId = ref<number | null>(null)

// Only show products belonging to the logged-in vendor
const myProducts = computed(() =>
  products.value.filter(p => p.user_id === auth.user?.id)
)

const filteredProducts = computed(() => {
  const q = productSearch.value.toLowerCase().trim()
  if (!q) return myProducts.value
  return myProducts.value.filter(p =>
    p.name.toLowerCase().includes(q) ||
    String(p.id).includes(q)
  )
})

function formatPrice(price: number | string): string {
  const n = typeof price === 'string' ? parseFloat(price) : price
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(n)
}

function formatDate(dateStr: string): string {
  if (!dateStr) return ''
  return new Intl.DateTimeFormat('es-ES', {
    day: '2-digit', month: 'short', year: 'numeric',
    hour: '2-digit', minute: '2-digit',
  }).format(new Date(dateStr))
}

async function loadVendorOrders() {
  loadingOrders.value = true
  ordersError.value = ''
  try {
    const res = await vendorApi.getOrders()
    const raw = res.data
    if (Array.isArray(raw)) vendorOrders.value = raw
    else if (Array.isArray(raw?.data)) vendorOrders.value = raw.data
    else vendorOrders.value = []
    ordersLoaded.value = true
  } catch {
    ordersError.value = t('vendor.ordersError')
  } finally {
    loadingOrders.value = false
  }
}

async function setOrderStatus(id: number, status: 'shipped' | 'delivered') {
  updatingOrderId.value = id
  try {
    await vendorApi.updateOrderStatus(id, status)
    const order = vendorOrders.value.find(o => o.id === id)
    if (order) order.status = status
  } catch {
    // silently fail
  } finally {
    updatingOrderId.value = null
  }
}

function switchToOrders() {
  activeTab.value = 'orders'
  if (!ordersLoaded.value) loadVendorOrders()
}

function getCategoryName(catId?: number): string {
  if (!catId) return '—'
  return categories.value.find(c => c.id === catId)?.name || String(catId)
}

function stockClass(stock?: number): string {
  if (stock == null) return 'badge-grey'
  if (stock === 0) return 'badge-red'
  if (stock < 5) return 'badge-orange'
  return 'badge-green'
}

function stockLabel(stock?: number): string {
  if (stock == null) return '—'
  if (stock === 0) return t('product.noStock')
  return `${stock} uds`
}

function validateForm(): boolean {
  delete formErrors.name
  delete formErrors.price
  let valid = true
  if (!form.name.trim()) {
    formErrors.name = t('vendor.form.nameRequired')
    valid = false
  }
  if (!form.price || form.price < 0.01) {
    formErrors.price = t('vendor.form.priceRequired')
    valid = false
  }
  return valid
}

function resetForm() {
  form.name = ''
  form.price = null
  form.description = ''
  form.stock = null
  form.category_id = ''
  delete formErrors.name
  delete formErrors.price
  createError.value = ''
  createSuccess.value = false
  editMode.value = false
  editingId.value = null
}

function cancelEdit() {
  resetForm()
  activeTab.value = 'products'
}

function editProduct(product: Product) {
  editMode.value = true
  editingId.value = product.id
  form.name = product.name
  form.price = typeof product.price === 'string' ? parseFloat(product.price) : product.price
  form.description = product.description || ''
  form.stock = product.stock ?? null
  form.category_id = product.category_id ?? ''
  activeTab.value = 'create'
}

async function deleteProduct(id: number) {
  if (!window.confirm(t('vendor.confirmDelete'))) return
  deletingId.value = id
  try {
    await productsApi.delete(id)
    products.value = products.value.filter(p => p.id !== id)
  } catch (e: unknown) {
    console.error('Failed to delete product', e)
  } finally {
    deletingId.value = null
  }
}

async function submitCreate() {
  if (!validateForm()) return
  creating.value = true
  createError.value = ''
  createSuccess.value = false
  try {
    const payload = {
      product: {
        name: form.name.trim(),
        price: form.price,
        description: form.description.trim(),
        stock: form.stock ?? 0,
        category_id: form.category_id || undefined,
      },
    }

    if (editMode.value && editingId.value) {
      await productsApi.update(editingId.value, payload)
      createSuccess.value = true
      resetForm()
      await loadProducts()
      activeTab.value = 'products'
    } else {
      await productsApi.create(payload)
      createSuccess.value = true
      resetForm()
      await loadProducts()
      setTimeout(() => { createSuccess.value = false }, 4000)
    }
  } catch (e: unknown) {
    const err = e as { response?: { data?: { errors?: string[] | string; message?: string } } }
    const errors = err.response?.data?.errors
    if (Array.isArray(errors)) createError.value = errors.join(', ')
    else if (typeof errors === 'string') createError.value = errors
    else createError.value = err.response?.data?.message || t('vendor.createError')
  } finally {
    creating.value = false
  }
}

async function loadProducts() {
  loadingProducts.value = true
  try {
    const res = await productsApi.getAll()
    const raw = res.data
    if (Array.isArray(raw)) products.value = raw
    else if (Array.isArray(raw?.data)) products.value = raw.data
    else if (Array.isArray(raw?.products)) products.value = raw.products
    else products.value = []
  } catch {
    products.value = []
  } finally {
    loadingProducts.value = false
  }
}

async function loadCategories() {
  try {
    const res = await productsApi.getCategories()
    const raw = res.data
    if (Array.isArray(raw)) categories.value = raw
    else if (Array.isArray(raw?.data)) categories.value = raw.data
    else if (Array.isArray(raw?.categories)) categories.value = raw.categories
    else categories.value = []
  } catch {
    categories.value = []
  }
}

onMounted(async () => {
  await Promise.all([loadCategories(), loadProducts()])
})
</script>

<style scoped>
.vendor-page {
  display: flex;
  min-height: calc(100vh - 64px);
  background: var(--bg);
}

/* ─── Sidebar ─────────────────────────── */
.vendor-sidebar {
  width: 240px;
  flex-shrink: 0;
  background: var(--nav-bg);
  border-right: 1px solid var(--border);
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
  padding: 0 1.3rem 1.5rem;
  border-bottom: 1px solid rgba(255,255,255,0.08);
  margin-bottom: 0.5rem;
}
.sidebar-icon { display: flex; align-items: center; color: var(--primary); }
.sidebar-brand {
  font-size: 1rem;
  font-weight: 700;
  color: var(--nav-text);
}

.sidebar-nav {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  padding: 0 0.8rem;
}
.nav-item {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.7rem 1rem;
  border: none;
  border-radius: 8px;
  background: transparent;
  color: var(--nav-text);
  font-size: 0.9rem;
  cursor: pointer;
  transition: background 0.2s, color 0.2s;
  text-align: left;
  opacity: 0.75;
}
.nav-item:hover { background: rgba(255,255,255,0.08); opacity: 1; }
.nav-item.active {
  background: var(--primary);
  color: #fff;
  opacity: 1;
  font-weight: 600;
}

.sidebar-stats {
  margin-top: auto;
  padding: 1rem 1.2rem 0;
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
}
.stat-pill {
  background: rgba(255,255,255,0.06);
  border-radius: 8px;
  padding: 0.7rem 1rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.stat-val {
  font-size: 1.3rem;
  font-weight: 700;
  color: var(--primary);
}
.stat-lbl {
  font-size: 0.75rem;
  color: var(--nav-text);
  opacity: 0.6;
  text-align: right;
}

/* ─── Content ─────────────────────────── */
.vendor-content {
  flex: 1;
  padding: 2rem 2.5rem 4rem;
  overflow-y: auto;
}

.tab-section {
  max-width: 960px;
}
.section-header {
  margin-bottom: 1.8rem;
}
.section-header h2 {
  font-size: 1.6rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 0.3rem;
}
.section-sub {
  color: var(--text-muted);
  font-size: 0.9rem;
  margin: 0;
}

/* ─── Alerts ──────────────────────────── */
.alert-success, .alert-error {
  border-radius: 8px;
  padding: 0.85rem 1.2rem;
  margin-bottom: 1.4rem;
  font-size: 0.92rem;
  font-weight: 500;
}
.alert-success { background: var(--success-bg); color: var(--success-text); border: 1px solid var(--success-border); }
.alert-error   { background: var(--error-bg); color: var(--error-text); border: 1px solid var(--error-border); }

.slide-down-enter-active, .slide-down-leave-active {
  transition: all 0.3s ease;
}
.slide-down-enter-from, .slide-down-leave-to {
  opacity: 0;
  transform: translateY(-8px);
}

/* ─── Form ────────────────────────────── */
.product-form {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  padding: 2rem;
  box-shadow: var(--shadow-sm);
}
.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1.2rem;
  margin-bottom: 1.2rem;
}
.form-group {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}
.form-group.full-width { margin-bottom: 1.2rem; }

label {
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text);
}
.required { color: var(--color-error, #e53e3e); }

input[type='text'],
input[type='number'],
textarea,
select {
  padding: 0.65rem 0.9rem;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  background: var(--bg);
  color: var(--text);
  font-size: 0.9rem;
  transition: border-color 0.2s, box-shadow 0.2s;
  outline: none;
  width: 100%;
  box-sizing: border-box;
}
input:focus, textarea:focus, select:focus {
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(228, 121, 17, 0.15);
}
.input-error { border-color: var(--color-error, #e53e3e) !important; }
.field-error { font-size: 0.78rem; color: var(--color-error, #e53e3e); }

.input-prefix-wrap {
  position: relative;
  display: flex;
  align-items: center;
}
.input-prefix {
  position: absolute;
  left: 0.9rem;
  color: var(--text-muted);
  font-weight: 600;
  pointer-events: none;
}
.input-prefix-wrap input { padding-left: 1.8rem; }

textarea { resize: vertical; min-height: 100px; }

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 0.8rem;
  margin-top: 1.5rem;
  padding-top: 1.2rem;
  border-top: 1px solid var(--border);
}

/* ─── Product Grid ─────────────────────── */
.table-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  margin-bottom: 1.2rem;
}
.search-wrap {
  position: relative;
  flex: 1;
  max-width: 340px;
}
.search-icon {
  position: absolute;
  left: 0.75rem;
  top: 50%;
  transform: translateY(-50%);
  font-size: 0.9rem;
  pointer-events: none;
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
.results-count {
  font-size: 0.82rem;
  color: var(--text-muted);
  white-space: nowrap;
}

.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 4rem 0;
  color: var(--text-muted);
}
.spinner {
  width: 40px;
  height: 40px;
  border: 3px solid var(--border);
  border-top-color: var(--primary);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

.empty-table {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.8rem;
  padding: 4rem 0;
  color: var(--text-muted);
  font-size: 1rem;
}
.empty-icon-svg { width: 48px; height: 48px; opacity: 0.35; }

.products-card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 1.2rem;
}
.product-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  padding: 1.2rem;
  transition: box-shadow 0.2s, transform 0.2s, border-color 0.2s;
}
.product-card:hover {
  box-shadow: var(--shadow-md);
  transform: translateY(-2px);
  border-color: var(--primary-border);
}
.product-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 0.6rem;
}
.product-id { font-size: 0.75rem; color: var(--text-muted); }
.product-card-name {
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text);
  margin: 0 0 0.8rem;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.product-card-meta { display: flex; flex-direction: column; gap: 0.4rem; }
.meta-item { display: flex; align-items: center; justify-content: space-between; }
.meta-lbl { font-size: 0.75rem; color: var(--text-muted); }
.meta-val { font-size: 0.85rem; font-weight: 500; color: var(--text); }
.price-val { color: var(--primary); font-weight: 700; }
.cat-chip {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 0.1rem 0.5rem;
  font-size: 0.75rem;
}

.product-card-actions {
  display: flex;
  gap: 0.5rem;
  margin-top: 1rem;
  padding-top: 1rem;
  border-top: 1px dashed var(--border);
}
.card-btn {
  flex: 1;
  padding: 0.5rem;
  font-size: 0.8rem;
  font-weight: 600;
  border-radius: 6px;
  border: 1px solid transparent;
  cursor: pointer;
  transition: all 0.2s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.3rem;
}
.card-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
.edit-btn {
  background: rgba(59, 130, 246, 0.08);
  color: #2563eb;
  border-color: rgba(59, 130, 246, 0.2);
}
.edit-btn:hover:not(:disabled) {
  background: rgba(59, 130, 246, 0.15);
}
.delete-btn {
  background: rgba(220, 53, 69, 0.08);
  color: #d93025;
  border-color: rgba(220, 53, 69, 0.2);
}
.delete-btn:hover:not(:disabled) {
  background: rgba(220, 53, 69, 0.15);
}
[data-theme='dark'] .edit-btn { color: #60a5fa; }
[data-theme='dark'] .delete-btn { color: #f87171; }

/* Badges */
.product-badge {
  font-size: 0.7rem;
  font-weight: 600;
  border-radius: 12px;
  padding: 0.15rem 0.55rem;
}
.badge-green  { background: var(--success-bg); color: var(--success-text); border: 1px solid var(--success-border); }
.badge-orange { background: var(--warning-bg); color: var(--warning-text); border: 1px solid var(--warning-border); }
.badge-red    { background: var(--error-bg); color: var(--error-text); border: 1px solid var(--error-border); }
.badge-grey   { background: var(--bg-secondary); color: var(--text-muted); border: 1px solid var(--border); }

/* Buttons */
.btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 0.4rem;
  padding: 0.65rem 1.4rem;
  background: var(--primary);
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 0.9rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s, transform 0.15s;
  text-decoration: none;
}
.btn-primary:hover:not(:disabled) { background: var(--primary-hover); transform: translateY(-1px); }
.btn-primary:disabled { opacity: 0.7; cursor: not-allowed; }

.btn-secondary {
  padding: 0.65rem 1.2rem;
  background: transparent;
  color: var(--text);
  border: 1.5px solid var(--border);
  border-radius: 8px;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  transition: border-color 0.2s, background 0.2s;
}
.btn-secondary:hover { border-color: var(--primary); background: var(--bg-secondary); }

.mini-spinner {
  display: inline-block;
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255,255,255,0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}
.mini-spinner-dark {
  display: inline-block;
  width: 14px;
  height: 14px;
  border: 2px solid rgba(0,0,0,0.2);
  border-top-color: currentColor;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

/* ─── Vendor Orders ───────────────────── */
.vendor-orders-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.vendor-orders-skeleton {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.skeleton-row {
  height: 80px;
  background: var(--border);
  border-radius: 10px;
  animation: shimmer 1.4s ease-in-out infinite;
}
@keyframes shimmer { 0%,100% { opacity: 0.35; } 50% { opacity: 0.75; } }

.empty-orders {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
  padding: 56px 0;
  color: var(--text-muted);
}
.empty-orders-svg { width: 48px; height: 48px; opacity: 0.35; }

.vendor-order-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  box-shadow: var(--shadow-xs);
}

.vo-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  padding: 16px 20px 12px;
  border-bottom: 1px solid var(--border);
  gap: 12px;
  flex-wrap: wrap;
}

.vo-meta {
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.vo-id { font-weight: 700; color: var(--text); font-size: 0.95rem; }
.vo-buyer { font-size: 0.82rem; color: var(--text-muted); }
.vo-date  { font-size: 0.78rem; color: var(--text-muted); }

.vo-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 6px;
}
.vo-total { font-weight: 700; font-size: 1.1rem; color: var(--text); }

.vo-badge {
  padding: 3px 10px;
  border-radius: 999px;
  font-size: 0.72rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}
.vo-badge--paid      { background: rgba(46,125,50,0.12); color: #2e7d32; }
.vo-badge--shipped   { background: rgba(21,101,192,0.12); color: #1565c0; }
.vo-badge--delivered { background: rgba(46,125,50,0.15); color: #1b5e20; }
.vo-badge--failed    { background: rgba(117,117,117,0.12); color: #757575; }

.vo-body {
  padding: 14px 20px;
}
.vo-address {
  font-size: 0.83rem;
  color: var(--text-muted);
  margin-bottom: 10px;
}
.vo-items {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.vo-item {
  display: flex;
  gap: 12px;
  font-size: 0.85rem;
  color: var(--text);
  align-items: center;
}
.vo-item-id { flex: 1; font-weight: 500; }
.vo-item-qty { color: var(--text-muted); min-width: 32px; }
.vo-item-price { color: var(--text-muted); text-align: right; }

.vo-footer {
  padding: 12px 20px 16px;
  border-top: 1px solid var(--border);
  display: flex;
  gap: 10px;
  align-items: center;
}

.vo-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 18px;
  border-radius: 7px;
  font-size: 0.87rem;
  font-weight: 600;
  border: none;
  cursor: pointer;
  transition: opacity 0.2s, transform 0.15s;
}
.vo-btn:disabled { opacity: 0.55; cursor: not-allowed; }
.vo-btn:not(:disabled):hover { transform: translateY(-1px); }

.vo-btn-ship    { background: #1565c0; color: #fff; }
.vo-btn-deliver { background: #2e7d32; color: #fff; }

.vo-done-note { font-size: 0.83rem; font-weight: 600; color: #2e7d32; }

@media (max-width: 768px) {
  .vendor-page { flex-direction: column; }
  .vendor-sidebar { width: 100%; height: auto; position: static; flex-direction: row; flex-wrap: wrap; padding: 1rem; }
  .sidebar-stats { flex-direction: row; margin-top: 0; padding: 0; }
  .vendor-content { padding: 1.5rem 1rem 3rem; }
  .form-row { grid-template-columns: 1fr; }
}
</style>
