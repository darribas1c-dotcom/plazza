<template>
  <div class="wishlist-page">
    <div class="page-header">
      <h1 class="page-title">
        <span class="title-icon">♥</span>
        {{ t('wishlist.title') }}
      </h1>
      <span v-if="items.length" class="item-count">{{ items.length }} {{ t('wishlist.items') }}</span>
    </div>

    <!-- Loading -->
    <div v-if="loading" class="loading-state">
      <div class="spinner"></div>
      <p>{{ t('wishlist.loading') }}</p>
    </div>

    <!-- Error -->
    <div v-else-if="error" class="error-state">
      <span class="error-icon">⚠️</span>
      <p>{{ error }}</p>
      <button class="btn-primary" @click="fetchWishlist">{{ t('wishlist.retry') }}</button>
    </div>

    <!-- Empty -->
    <div v-else-if="!items.length" class="empty-state">
      <div class="empty-heart">💔</div>
      <h2>{{ t('wishlist.empty') }}</h2>
      <p class="empty-subtitle">{{ t('wishlist.emptySubtitle') }}</p>
      <router-link to="/" class="btn-primary">{{ t('wishlist.browseCatalog') }}</router-link>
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
  padding: 2rem 1.5rem 4rem;
  min-height: 70vh;
}

/* Header */
.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 2rem;
  padding-bottom: 1rem;
  border-bottom: 2px solid var(--border);
}
.page-title {
  font-size: 1.9rem;
  font-weight: 700;
  color: var(--text);
  display: flex;
  align-items: center;
  gap: 0.6rem;
  margin: 0;
}
.title-icon {
  color: var(--color-error, #e53e3e);
  font-size: 1.6rem;
  animation: heartbeat 1.8s ease-in-out infinite;
}
.item-count {
  font-size: 0.9rem;
  color: var(--text-muted);
  background: var(--bg-secondary);
  padding: 0.3rem 0.8rem;
  border-radius: 20px;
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
}
.spinner {
  width: 48px;
  height: 48px;
  border: 4px solid var(--border);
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
}
.error-icon { font-size: 2.5rem; }

/* Empty */
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 5rem 0;
  text-align: center;
}
.empty-heart {
  font-size: 5rem;
  animation: float 3s ease-in-out infinite;
}
.empty-state h2 {
  font-size: 1.6rem;
  color: var(--text);
  margin: 0;
}
.empty-subtitle {
  color: var(--text-muted);
  margin: 0;
  font-size: 1rem;
}

/* Grid */
.wishlist-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1.5rem;
}
@media (max-width: 900px) {
  .wishlist-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 560px) {
  .wishlist-grid { grid-template-columns: 1fr; }
}

/* Card */
.wish-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  overflow: hidden;
  position: relative;
  display: flex;
  flex-direction: column;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}
.wish-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}
.wish-card.adding {
  opacity: 0.85;
}

/* Remove heart button */
.remove-heart {
  position: absolute;
  top: 0.6rem;
  right: 0.6rem;
  z-index: 10;
  background: rgba(0,0,0,0.5);
  border: none;
  border-radius: 50%;
  width: 34px;
  height: 34px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  font-size: 1rem;
  transition: background 0.2s, transform 0.2s;
  backdrop-filter: blur(4px);
}
.remove-heart:hover {
  background: rgba(229, 62, 62, 0.8);
  transform: scale(1.15);
}
.remove-heart:disabled { cursor: not-allowed; opacity: 0.6; }

/* Image */
.card-image-wrap {
  position: relative;
  height: 200px;
  overflow: hidden;
  background: linear-gradient(135deg, #667eea22 0%, #764ba222 100%);
}
.card-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}
.wish-card:hover .card-image {
  transform: scale(1.06);
}
.image-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(to top, rgba(0,0,0,0.18) 0%, transparent 60%);
}
.image-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, var(--bg-secondary) 0%, var(--border) 100%);
}
.placeholder-icon { font-size: 3.5rem; opacity: 0.4; }

/* Body */
.card-body {
  padding: 1.1rem 1.2rem 1.4rem;
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  flex: 1;
}
.product-name {
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text);
  margin: 0;
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.price-row {
  display: flex;
  align-items: baseline;
  gap: 0.5rem;
}
.price {
  font-size: 1.25rem;
  font-weight: 700;
  color: var(--primary);
}

/* Buttons */
.btn-cart {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.45rem;
  margin-top: auto;
  padding: 0.65rem 1rem;
  background: var(--primary);
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 0.9rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s, transform 0.15s;
  width: 100%;
}
.btn-cart:hover:not(:disabled) {
  background: var(--primary-hover);
  transform: translateY(-1px);
}
.btn-cart:disabled { opacity: 0.7; cursor: not-allowed; }

.btn-remove {
  background: none;
  border: 1px solid var(--border);
  border-radius: 8px;
  color: var(--text-muted);
  font-size: 0.82rem;
  padding: 0.4rem 0.8rem;
  cursor: pointer;
  transition: border-color 0.2s, color 0.2s;
}
.btn-remove:hover:not(:disabled) {
  border-color: var(--color-error, #e53e3e);
  color: var(--color-error, #e53e3e);
}
.btn-remove:disabled { opacity: 0.5; cursor: not-allowed; }

/* Mini spinner */
.mini-spinner {
  display: inline-block;
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255,255,255,0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  flex-shrink: 0;
}
.mini-spinner.white { border-color: rgba(255,255,255,0.3); border-top-color: #fff; }

/* Flash */
.added-flash {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  background: #276749ee;
  color: #fff;
  text-align: center;
  font-size: 0.85rem;
  font-weight: 600;
  padding: 0.5rem;
}
.flash-enter-active, .flash-leave-active { transition: opacity 0.3s; }
.flash-enter-from, .flash-leave-to { opacity: 0; }

/* Animations */
@keyframes spin {
  to { transform: rotate(360deg); }
}
@keyframes heartbeat {
  0%, 100% { transform: scale(1); }
  14% { transform: scale(1.3); }
  28% { transform: scale(1); }
  42% { transform: scale(1.2); }
  70% { transform: scale(1); }
}
@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-12px); }
}
</style>
