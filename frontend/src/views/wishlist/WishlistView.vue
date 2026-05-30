<template>
  <div class="wishlist-page">
    <div class="page-header">
      <h1 class="page-title">{{ t('wishlist.title') }}</h1>
      <span v-if="items.length" class="item-count">{{ items.length }} {{ t('wishlist.items') }}</span>
    </div>

    <!-- Loading -->
    <div v-if="loading" class="loading-state">
      <div class="spinner"></div>
      <p>{{ t('wishlist.loading') }}</p>
    </div>

    <!-- Error -->
    <div v-else-if="error" class="error-state">
      <p>{{ error }}</p>
      <button class="btn-primary" @click="fetchWishlist">{{ t('wishlist.retry') }}</button>
    </div>

    <!-- Empty -->
    <div v-else-if="!items.length" class="empty-state">
      <div class="empty-icon">
        <svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M32 54s-22-13-22-28a13 13 0 0 1 22-9.4A13 13 0 0 1 54 26c0 15-22 28-22 28z" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
      <h2>{{ t('wishlist.empty') }}</h2>
      <p class="empty-subtitle">{{ t('wishlist.emptySubtitle') }}</p>
      <router-link to="/" class="btn-primary browse-btn">{{ t('wishlist.browseCatalog') }}</router-link>
    </div>

    <!-- Grid -->
    <div v-else class="wishlist-grid">
      <div
        v-for="item in items"
        :key="item.id"
        class="wish-card"
        :class="{ 'adding': addingToCart[item.id] }"
      >
        <!-- Heart badge -->
        <button
          class="remove-heart"
          :title="t('wishlist.remove')"
          @click="removeItem(item)"
          :disabled="removingItem[item.id]"
        >
          <span v-if="removingItem[item.id]" class="mini-spinner"></span>
          <span v-else>🗑️</span>
        </button>

        <!-- Image -->
        <div class="card-image-wrap">
          <img
            v-if="getImageUrl(item)"
            :src="getImageUrl(item)"
            :alt="getProductName(item)"
            class="card-image"
            @error="onImageError($event)"
          />
          <div v-else class="image-placeholder">
            <span class="placeholder-icon">🛍️</span>
          </div>
          <div class="image-overlay"></div>
        </div>

        <!-- Body -->
        <div class="card-body">
          <h3 class="product-name">{{ getProductName(item) }}</h3>
          <div class="price-row">
            <span class="price">{{ formatPrice(getProductPrice(item)) }}</span>
          </div>

          <!-- Add to cart -->
          <button
            class="btn-cart"
            :disabled="addingToCart[item.id]"
            @click="addToCart(item)"
          >
            <span v-if="addingToCart[item.id]" class="mini-spinner white"></span>
            <span v-else>🛒</span>
            {{ addingToCart[item.id] ? t('wishlist.adding') : t('product.addToCart') }}
          </button>

          <!-- Remove link -->
          <button
            class="btn-remove"
            :disabled="removingItem[item.id]"
            @click="removeItem(item)"
          >
            {{ t('wishlist.remove') }}
          </button>
        </div>

        <!-- Success flash -->
        <transition name="flash">
          <div v-if="addedFlash[item.id]" class="added-flash">✓ {{ t('wishlist.addedToCart') }}</div>
        </transition>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { wishlistApi } from '@/api/wishlist'
import { cartApi } from '@/api/cart'

const { t } = useI18n()

interface WishlistItem {
  id: number
  product_id: number
  product_name?: string
  product_price?: number | string
  image_url?: string
  product?: {
    name?: string
    price?: number | string
    image_url?: string
  }
}

const items = ref<WishlistItem[]>([])
const loading = ref(false)
const error = ref('')
const addingToCart = reactive<Record<number, boolean>>({})
const removingItem = reactive<Record<number, boolean>>({})
const addedFlash = reactive<Record<number, boolean>>({})

function normalizeItems(data: unknown): WishlistItem[] {
  if (Array.isArray(data)) return data as WishlistItem[]
  const d = data as Record<string, unknown>
  if (d && Array.isArray(d.items)) return d.items as WishlistItem[]
  if (d && d.data) {
    const inner = d.data as Record<string, unknown>
    if (Array.isArray(inner.items)) return inner.items as WishlistItem[]
    if (Array.isArray(inner)) return inner as WishlistItem[]
  }
  return []
}

function getProductName(item: WishlistItem): string {
  return item.product_name || item.product?.name || '—'
}

function getProductPrice(item: WishlistItem): number {
  const raw = item.product_price ?? item.product?.price ?? 0
  return typeof raw === 'string' ? parseFloat(raw) : raw
}

function getImageUrl(item: WishlistItem): string {
  return item.image_url || item.product?.image_url || ''
}

function formatPrice(price: number): string {
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(price)
}

function onImageError(e: Event) {
  const img = e.target as HTMLImageElement
  img.style.display = 'none'
  const placeholder = img.parentElement?.querySelector('.image-placeholder') as HTMLElement | null
  if (placeholder) placeholder.style.display = 'flex'
}

async function fetchWishlist() {
  loading.value = true
  error.value = ''
  try {
    const res = await wishlistApi.get()
    items.value = normalizeItems(res.data)
  } catch (e: unknown) {
    const err = e as { response?: { data?: { message?: string } } }
    error.value = err.response?.data?.message || t('wishlist.loadError')
  } finally {
    loading.value = false
  }
}

async function addToCart(item: WishlistItem) {
  addingToCart[item.id] = true
  try {
    await cartApi.addItem(item.product_id, 1)
    addedFlash[item.id] = true
    setTimeout(() => { addedFlash[item.id] = false }, 2000)
  } catch {
    // silently fail – user can retry
  } finally {
    addingToCart[item.id] = false
  }
}

async function removeItem(item: WishlistItem) {
  removingItem[item.id] = true
  try {
    await wishlistApi.removeItem(item.id)
    items.value = items.value.filter(i => i.id !== item.id)
  } catch {
    // silently fail
  } finally {
    removingItem[item.id] = false
  }
}

onMounted(fetchWishlist)
</script>

<style scoped>
.wishlist-page {
  max-width: 1280px;
  margin: 0 auto;
  padding: 2rem 0 4rem;
  min-height: 70vh;
}

/* Header */
.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 2rem;
  padding-bottom: 1.25rem;
  border-bottom: 1px solid var(--border);
}
.page-title {
  font-size: 1.7rem;
  font-weight: 800;
  color: var(--text);
  margin: 0;
  letter-spacing: -0.03em;
  line-height: 1.2;
}
.item-count {
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text-muted);
  background: var(--bg-secondary);
  padding: 4px 12px;
  border-radius: var(--r-full);
  border: 1px solid var(--border);
}

/* Loading */
.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 5rem 0;
  color: var(--text-muted);
  font-size: 0.95rem;
}
.spinner {
  width: 36px;
  height: 36px;
  border: 3px solid var(--border);
  border-top-color: var(--primary);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

/* Error */
.error-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 4rem 0;
  color: var(--text-muted);
  font-size: 0.95rem;
}

/* Empty */
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 5rem 0;
  text-align: center;
}
.empty-icon {
  width: 64px;
  height: 64px;
  color: var(--border-strong);
}
.empty-icon svg { width: 100%; height: 100%; }
.empty-state h2 {
  font-size: 1.35rem;
  font-weight: 700;
  color: var(--text);
  margin: 0;
  letter-spacing: -0.02em;
}
.empty-subtitle {
  color: var(--text-muted);
  margin: 0;
  font-size: 0.95rem;
  max-width: 280px;
}
.browse-btn {
  display: inline-block;
  padding: 10px 24px;
  border-radius: var(--r);
  font-weight: 600;
  font-size: 0.92rem;
  background: var(--primary);
  color: #fff;
  box-shadow: var(--shadow-primary);
  margin-top: 4px;
  transition: background 0.2s, transform 0.15s;
}
.browse-btn:hover { background: var(--primary-hover); transform: translateY(-1px); color: #fff; }

/* Grid */
.wishlist-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1.25rem;
}
@media (max-width: 1100px) { .wishlist-grid { grid-template-columns: repeat(3, 1fr); } }
@media (max-width: 768px)  { .wishlist-grid { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 480px)  { .wishlist-grid { grid-template-columns: 1fr; } }

/* Card */
.wish-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  position: relative;
  display: flex;
  flex-direction: column;
  transition: transform 0.22s ease, box-shadow 0.22s ease, border-color 0.22s ease;
  box-shadow: var(--shadow-sm);
}
.wish-card:hover {
  transform: translateY(-4px);
  box-shadow: var(--shadow-md);
  border-color: var(--primary-border);
}
.wish-card.adding { opacity: 0.85; }

/* Remove button */
.remove-heart {
  position: absolute;
  top: 8px;
  right: 8px;
  z-index: 10;
  background: rgba(0,0,0,0.45);
  border: none;
  border-radius: 50%;
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  font-size: 0.9rem;
  transition: background 0.2s, transform 0.2s;
  backdrop-filter: blur(4px);
}
.remove-heart:hover {
  background: rgba(220,38,38,0.8);
  transform: scale(1.1);
}
.remove-heart:disabled { cursor: not-allowed; opacity: 0.6; }

/* Image */
.card-image-wrap {
  position: relative;
  height: 190px;
  overflow: hidden;
  background: var(--bg-secondary);
}
.card-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}
.wish-card:hover .card-image { transform: scale(1.05); }
.image-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(to top, rgba(0,0,0,0.12) 0%, transparent 55%);
}
.image-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(145deg, var(--bg-secondary) 0%, var(--border) 100%);
}
.placeholder-icon { font-size: 3rem; opacity: 0.35; }

/* Body */
.card-body {
  padding: 14px 16px 16px;
  display: flex;
  flex-direction: column;
  gap: 6px;
  flex: 1;
}
.product-name {
  font-size: 0.9rem;
  font-weight: 600;
  color: var(--text);
  margin: 0;
  line-height: 1.45;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.price-row { display: flex; align-items: baseline; }
.price {
  font-size: 1.2rem;
  font-weight: 800;
  color: var(--primary);
  letter-spacing: -0.02em;
}

/* Buttons */
.btn-cart {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  margin-top: auto;
  padding: 10px;
  background: var(--primary);
  color: #fff;
  border: none;
  border-radius: var(--r);
  font-size: 0.87rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s, transform 0.15s, box-shadow 0.15s;
  width: 100%;
  box-shadow: 0 2px 8px rgba(228,121,17,0.2);
}
.btn-cart:hover:not(:disabled) {
  background: var(--primary-hover);
  transform: translateY(-1px);
  box-shadow: var(--shadow-primary);
}
.btn-cart:disabled { opacity: 0.65; cursor: not-allowed; transform: none; box-shadow: none; }

.btn-remove {
  background: none;
  border: 1px solid var(--border);
  border-radius: var(--r-sm);
  color: var(--text-muted);
  font-size: 0.78rem;
  font-weight: 500;
  padding: 5px 12px;
  cursor: pointer;
  transition: border-color 0.2s, color 0.2s;
}
.btn-remove:hover:not(:disabled) {
  border-color: var(--error);
  color: var(--error);
}
.btn-remove:disabled { opacity: 0.5; cursor: not-allowed; }

/* Mini spinner */
.mini-spinner {
  display: inline-block;
  width: 13px;
  height: 13px;
  border: 2px solid rgba(255,255,255,0.35);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  flex-shrink: 0;
}

/* Flash */
.added-flash {
  position: absolute;
  bottom: 0; left: 0; right: 0;
  background: rgba(5,150,105,0.92);
  color: #fff;
  text-align: center;
  font-size: 0.82rem;
  font-weight: 600;
  padding: 9px;
  letter-spacing: 0.01em;
}
.flash-enter-active, .flash-leave-active { transition: opacity 0.3s; }
.flash-enter-from, .flash-leave-to { opacity: 0; }

@keyframes spin { to { transform: rotate(360deg); } }
</style>
