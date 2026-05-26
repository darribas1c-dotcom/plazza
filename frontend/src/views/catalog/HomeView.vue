<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { productsApi } from '@/api/products'
import { cartApi } from '@/api/cart'
import { useAuthStore } from '@/stores/auth'

const { t } = useI18n()
const router = useRouter()
const auth = useAuthStore()

// ── State ────────────────────────────────────────────────────────────────────
interface Product {
  id: number
  name: string
  price: number | string
  stock: number
  image_url?: string
  category_id?: number
  description?: string
}

interface Category {
  id: number
  name: string
}

const products = ref<Product[]>([])
const categories = ref<Category[]>([])
const loading = ref(true)
const error = ref('')
const searchQuery = ref('')
const searchHistory = ref<string[]>([])
const selectedCategory = ref<number | ''>('')
const addingToCart = ref<Record<number, boolean>>({})
const cartSuccess = ref<Record<number, boolean>>({})

// ── Data fetching ────────────────────────────────────────────────────────────
onMounted(async () => {
  try {
    const [prodRes, catRes] = await Promise.all([
      productsApi.getAll(),
      productsApi.getCategories(),
    ])

    // Handle both array and wrapped responses
    const prodData = prodRes.data
    products.value = Array.isArray(prodData)
      ? prodData
      : Array.isArray(prodData?.data)
        ? prodData.data
        : []

    const catData = catRes.data
    categories.value = Array.isArray(catData)
      ? catData
      : Array.isArray(catData?.data)
        ? catData.data
        : []
  } catch (e) {
    error.value = (e as Error).message || 'Error loading products'
  } finally {
    loading.value = false
  }

  try {
    const saved = localStorage.getItem('searchHistory')
    if (saved) {
      const parsed = JSON.parse(saved)
      if (Array.isArray(parsed)) searchHistory.value = parsed.slice(0, 5)
    }
  } catch {
    // ignore
  }
})

// ── Filtering ────────────────────────────────────────────────────────────────
const filtered = computed(() => {
  return products.value.filter((p) => {
    const matchName = p.name.toLowerCase().includes(searchQuery.value.toLowerCase())
    const matchCat = selectedCategory.value === '' || p.category_id === Number(selectedCategory.value)
    return matchName && matchCat
  })
})

// ── Search History ───────────────────────────────────────────────────────────
function saveSearch() {
  const term = searchQuery.value.trim()
  if (!term) return
  let history = [...searchHistory.value]
  history = history.filter(h => h.toLowerCase() !== term.toLowerCase())
  history.unshift(term)
  if (history.length > 5) history = history.slice(0, 5)
  searchHistory.value = history
  localStorage.setItem('searchHistory', JSON.stringify(history))
}

function removeHistoryItem(term: string) {
  searchHistory.value = searchHistory.value.filter(h => h !== term)
  localStorage.setItem('searchHistory', JSON.stringify(searchHistory.value))
}

function clearHistory() {
  searchHistory.value = []
  localStorage.removeItem('searchHistory')
}

function useHistoryItem(term: string) {
  searchQuery.value = term
  saveSearch()
}

// ── Actions ──────────────────────────────────────────────────────────────────
async function addToCart(product: Product, e: Event) {
  e.stopPropagation()
  if (!auth.isLoggedIn) return
  addingToCart.value[product.id] = true
  try {
    await cartApi.addItem(product.id, 1)
    cartSuccess.value[product.id] = true
    setTimeout(() => { cartSuccess.value[product.id] = false }, 2000)
  } catch {
    // silently ignore — user sees no change on error (could add toast)
  } finally {
    addingToCart.value[product.id] = false
  }
}

function goToProduct(id: number) {
  router.push(`/product/${id}`)
}

function formatPrice(price: number | string) {
  return Number(price).toFixed(2)
}

function placeholderLetter(name: string) {
  return name?.charAt(0)?.toUpperCase() ?? '?'
}
</script>

<template>
  <div class="home">
    <!-- ── Filter bar ───────────────────────────────────────────────────────── -->
    <div class="filter-bar">
      <div class="search-wrap">
        <span class="search-icon">🔍</span>
        <input
          v-model="searchQuery"
          class="search-input"
          type="text"
          :placeholder="t('home.searchPlaceholder')"
          @keyup.enter="saveSearch"
          @change="saveSearch"
        />
      </div>
      <select v-model="selectedCategory" class="category-select">
        <option value="">{{ t('home.allCategories') }}</option>
        <option v-for="cat in categories" :key="cat.id" :value="cat.id">
          {{ cat.name }}
        </option>
      </select>
    </div>

    <!-- ── Search History ──────────────────────────────────────────────────── -->
    <div v-if="searchQuery === '' && searchHistory.length > 0" class="recent-searches">
      <span class="recent-label">{{ t('home.recentSearches') }}:</span>
      <div class="chips-list">
        <span v-for="term in searchHistory" :key="term" class="search-chip" @click="useHistoryItem(term)">
          {{ term }}
          <button class="chip-remove" @click.stop="removeHistoryItem(term)">×</button>
        </span>
        <button v-if="searchHistory.length > 1" class="clear-history-btn" @click="clearHistory">
          {{ t('home.clearHistory') }}
        </button>
      </div>
    </div>

    <!-- ── Loading skeletons ───────────────────────────────────────────────── -->
    <div v-if="loading" class="product-grid">
      <div v-for="n in 8" :key="n" class="skeleton-card">
        <div class="skeleton skeleton-img"></div>
        <div class="skeleton skeleton-title"></div>
        <div class="skeleton skeleton-subtitle"></div>
        <div class="skeleton skeleton-btn"></div>
      </div>
    </div>

    <!-- ── Error ───────────────────────────────────────────────────────────── -->
    <div v-else-if="error" class="state-box error-box">
      <span class="state-icon">⚠️</span>
      <p>{{ error }}</p>
    </div>

    <!-- ── Empty ───────────────────────────────────────────────────────────── -->
    <div v-else-if="filtered.length === 0" class="state-box empty-box">
      <span class="state-icon">📦</span>
      <h3>{{ t('home.noProducts') }}</h3>
      <p class="state-hint">{{ t('home.noProductsHint') }}</p>
    </div>

    <!-- ── Product grid ────────────────────────────────────────────────────── -->
    <div v-else class="product-grid">
      <article
        v-for="product in filtered"
        :key="product.id"
        class="product-card"
        @click="goToProduct(product.id)"
      >
        <!-- Image / placeholder -->
        <div class="card-image-wrap">
          <img
            v-if="product.image_url"
            :src="product.image_url"
            :alt="product.name"
            class="card-image"
          />
          <div v-else class="card-placeholder">
            <span class="placeholder-letter">{{ placeholderLetter(product.name) }}</span>
          </div>

          <!-- Stock badge -->
          <span class="stock-badge" :class="product.stock > 0 ? 'in-stock' : 'out-stock'">
            {{ product.stock > 0 ? `● ${t('product.inStock')}` : `● ${t('product.noStock')}` }}
          </span>
        </div>

        <!-- Info -->
        <div class="card-body">
          <h3 class="card-title">{{ product.name }}</h3>
          <p class="card-price">${{ formatPrice(product.price) }}</p>

          <!-- Add to cart -->
          <button
            v-if="auth.isLoggedIn && product.stock > 0"
            class="btn-primary card-btn"
            :class="{ success: cartSuccess[product.id] }"
            :disabled="addingToCart[product.id]"
            @click="addToCart(product, $event)"
          >
            <span v-if="addingToCart[product.id]" class="btn-spinner"></span>
            <span v-else-if="cartSuccess[product.id]">✓ {{ t('product.addedToCart') }}</span>
            <span v-else>{{ t('product.addToCart') }}</span>
          </button>

          <span v-else-if="product.stock === 0" class="no-stock-label">
            {{ t('product.noStock') }}
          </span>
        </div>
      </article>
    </div>
  </div>
</template>

<style scoped>
/* ── Layout ─────────────────────────────────────────────────────────────────── */
.home {
  padding: 24px 32px;
  max-width: 1400px;
  margin: 0 auto;
}

/* ── Filter bar ─────────────────────────────────────────────────────────────── */
.filter-bar {
  display: flex;
  gap: 12px;
  margin-bottom: 20px;
  flex-wrap: wrap;
  align-items: center;
}

.search-wrap {
  position: relative;
  flex: 1;
  min-width: 220px;
}

.search-icon {
  position: absolute;
  left: 14px;
  top: 50%;
  transform: translateY(-50%);
  font-size: 15px;
  pointer-events: none;
  opacity: 0.6;
}

.search-input {
  width: 100%;
  padding: 10px 14px 10px 40px;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  background: var(--card-bg);
  color: var(--text);
  font-size: 14px;
  transition: border-color 0.2s, box-shadow 0.2s;
  box-sizing: border-box;
}
.search-input:focus {
  outline: none;
  border-color: var(--primary);
  box-shadow: 0 0 0 3px color-mix(in srgb, var(--primary) 15%, transparent);
}

/* ── Recent Searches ────────────────────────────────────────────────────────── */
.recent-searches {
  display: flex;
  align-items: baseline;
  gap: 12px;
  margin-bottom: 24px;
  flex-wrap: wrap;
}
.recent-label {
  font-size: 0.85rem;
  color: var(--text-muted);
  font-weight: 600;
}
.chips-list {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
  align-items: center;
}
.search-chip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 10px;
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 16px;
  font-size: 0.85rem;
  cursor: pointer;
  color: var(--text);
  transition: all 0.2s;
}
.search-chip:hover {
  border-color: var(--primary);
  color: var(--primary);
}
.chip-remove {
  background: none;
  border: none;
  font-size: 1.1rem;
  line-height: 1;
  padding: 0 0 2px;
  margin-right: -2px;
  color: var(--text-muted);
  cursor: pointer;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
}
.chip-remove:hover {
  color: var(--color-error, #e53e3e);
}
.clear-history-btn {
  background: none;
  border: none;
  font-size: 0.8rem;
  color: var(--text-muted);
  cursor: pointer;
  text-decoration: underline;
  padding: 4px;
}
.clear-history-btn:hover {
  color: var(--text);
}

/* ── Category Select ────────────────────────────────────────────────────────── */
.category-select {
  padding: 10px 36px 10px 14px;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  background: var(--card-bg);
  color: var(--text);
  font-size: 14px;
  cursor: pointer;
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='8' viewBox='0 0 12 8'%3E%3Cpath d='M1 1l5 5 5-5' stroke='%23888' stroke-width='1.5' fill='none' stroke-linecap='round'/%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 12px center;
  transition: border-color 0.2s;
}
.category-select:focus {
  outline: none;
  border-color: var(--primary);
}

/* ── Product grid ────────────────────────────────────────────────────────────── */
.product-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
}

@media (max-width: 1100px) {
  .product-grid { grid-template-columns: repeat(3, 1fr); }
}
@media (max-width: 768px) {
  .product-grid { grid-template-columns: repeat(2, 1fr); }
  .home { padding: 16px; }
}
@media (max-width: 480px) {
  .product-grid { grid-template-columns: 1fr; }
}

/* ── Product card ────────────────────────────────────────────────────────────── */
.product-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  overflow: hidden;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  transition: transform 0.22s ease, box-shadow 0.22s ease, border-color 0.22s ease;
  position: relative;
}
.product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0,0,0,0.14);
  border-color: var(--primary);
}

/* ── Card image ──────────────────────────────────────────────────────────────── */
.card-image-wrap {
  position: relative;
  width: 100%;
  aspect-ratio: 4 / 3;
  overflow: hidden;
  background: var(--bg-secondary);
}

.card-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s ease;
}
.product-card:hover .card-image {
  transform: scale(1.04);
}

.card-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #e47911 0%, #f0a030 50%, #f5c060 100%);
}
.placeholder-letter {
  font-size: 56px;
  font-weight: 800;
  color: #fff;
  opacity: 0.85;
  text-shadow: 0 2px 8px rgba(0,0,0,0.18);
  line-height: 1;
}

/* ── Stock badge ──────────────────────────────────────────────────────────────── */
.stock-badge {
  position: absolute;
  top: 10px;
  right: 10px;
  font-size: 11px;
  font-weight: 600;
  padding: 3px 9px;
  border-radius: 20px;
  backdrop-filter: blur(4px);
}
.in-stock {
  background: rgba(22, 163, 74, 0.18);
  color: #15803d;
  border: 1px solid rgba(22, 163, 74, 0.35);
}
.out-stock {
  background: rgba(107, 114, 128, 0.18);
  color: #6b7280;
  border: 1px solid rgba(107, 114, 128, 0.3);
}

/* ── Card body ────────────────────────────────────────────────────────────────── */
.card-body {
  padding: 14px 16px 16px;
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.card-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--text);
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  margin: 0;
}

.card-price {
  font-size: 18px;
  font-weight: 700;
  color: var(--primary);
  margin: 0;
  letter-spacing: -0.3px;
}

.card-btn {
  margin-top: auto;
  padding: 9px 14px;
  font-size: 13px;
  font-weight: 600;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  transition: background 0.18s, transform 0.15s;
  cursor: pointer;
  border: none;
  width: 100%;
}
.card-btn:active { transform: scale(0.97); }
.card-btn.success {
  background: #16a34a !important;
}
.card-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.btn-spinner {
  display: inline-block;
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255,255,255,0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}

.no-stock-label {
  margin-top: auto;
  font-size: 12px;
  font-weight: 600;
  color: #9ca3af;
  text-align: center;
  padding: 6px 0;
}

/* ── States ───────────────────────────────────────────────────────────────────── */
.state-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 80px 24px;
  text-align: center;
  gap: 12px;
  color: var(--text-muted);
}
.state-icon {
  font-size: 52px;
  line-height: 1;
}
.state-box h3 {
  font-size: 22px;
  font-weight: 700;
  color: var(--text);
  margin: 0;
}
.state-hint {
  font-size: 14px;
  margin: 0;
}
.error-box .state-icon { filter: grayscale(0.3); }

/* ── Skeleton ─────────────────────────────────────────────────────────────────── */
.skeleton-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  overflow: hidden;
  padding: 0 0 16px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.skeleton {
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite;
  border-radius: 6px;
}

.skeleton-img {
  width: 100%;
  aspect-ratio: 4 / 3;
  border-radius: 0;
}
.skeleton-title {
  height: 16px;
  margin: 0 16px;
}
.skeleton-subtitle {
  height: 22px;
  margin: 0 16px;
  width: 50%;
}
.skeleton-btn {
  height: 36px;
  margin: 0 16px;
  border-radius: 8px;
}

@keyframes shimmer {
  from { background-position: 200% 0; }
  to   { background-position: -200% 0; }
}
@keyframes spin {
  to { transform: rotate(360deg); }
}
</style>
