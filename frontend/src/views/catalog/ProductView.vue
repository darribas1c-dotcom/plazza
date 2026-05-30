<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { productsApi } from '@/api/products'
import { cartApi } from '@/api/cart'
import { wishlistApi } from '@/api/wishlist'
import { useAuthStore } from '@/stores/auth'
import client from '@/api/client'

const { t } = useI18n()
const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

// ── Types ────────────────────────────────────────────────────────────────────
interface Product {
  id: number
  name: string
  price: number | string
  stock: number
  description?: string
  image_url?: string
  category_id?: number
  category?: { id: number; name: string }
  category_name?: string
}

interface Review {
  id: number
  rating: number
  comment: string
  created_at: string
  user_email?: string
  user?: { email: string }
}

// ── State ────────────────────────────────────────────────────────────────────
const product = ref<Product | null>(null)
const loading = ref(true)
const error = ref('')
const qty = ref(1)

// Flash messages
const flash = ref<{ type: 'success' | 'error'; msg: string } | null>(null)
let flashTimer: ReturnType<typeof setTimeout>

// Action loading
const addingCart = ref(false)
const addingWishlist = ref(false)

// ── Helpers ──────────────────────────────────────────────────────────────────
function showFlash(type: 'success' | 'error', msg: string) {
  clearTimeout(flashTimer)
  flash.value = { type, msg }
  flashTimer = setTimeout(() => { flash.value = null }, 3000)
}

function resolveProduct(raw: any): Product | null {
  if (!raw) return null
  // Shapes: { data: { attributes: {...} } }  |  { data: {...} }  |  plain object
  if (raw.data?.attributes) {
    return { id: raw.data.id, ...raw.data.attributes }
  }
  if (raw.data && typeof raw.data === 'object' && !Array.isArray(raw.data)) {
    return raw.data as Product
  }
  return raw as Product
}

function formatPrice(price: number | string) {
  return Number(price).toFixed(2)
}

function formatCurrencyPrice(price: number | string) {
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(Number(price))
}

function categoryLabel(p: Product): string {
  return p.category?.name ?? p.category_name ?? ''
}

function placeholderLetter(name: string) {
  return name?.charAt(0)?.toUpperCase() ?? '?'
}

// ── Fetch ────────────────────────────────────────────────────────────────────
const relatedProducts = ref<Product[]>([])

async function fetchRelatedProducts(curr: Product) {
  if (!curr.category_id) return
  try {
    const res = await productsApi.getAll()
    const all = Array.isArray(res.data) ? res.data : (Array.isArray(res.data?.data) ? res.data.data : [])
    relatedProducts.value = all
      .filter((p: Product) => p.category_id === curr.category_id && p.id !== curr.id)
      .slice(0, 4)
  } catch {
    // ignore
  }
}

async function fetchProductData() {
  const id = Number(route.params.id)
  if (!id) return
  loading.value = true
  error.value = ''
  relatedProducts.value = []
  try {
    const res = await productsApi.getOne(id)
    product.value = resolveProduct(res.data)
    if (!product.value) {
      error.value = t('product.notFound')
    } else {
      fetchRelatedProducts(product.value)
    }
  } catch (e: any) {
    error.value = e?.response?.status === 404
      ? t('product.notFound')
      : (e?.message ?? 'Error loading product')
  } finally {
    loading.value = false
  }
  // Load reviews independently (non-blocking)
  fetchReviews()
}

onMounted(() => {
  fetchProductData()
})

watch(() => route.params.id, (newId, oldId) => {
  if (newId && newId !== oldId && route.name === 'product') {
    fetchProductData()
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }
})

// ── Actions ──────────────────────────────────────────────────────────────────
async function handleAddToCart() {
  if (!product.value || !auth.isLoggedIn) return
  addingCart.value = true
  try {
    await cartApi.addItem(product.value.id, qty.value)
    showFlash('success', t('product.addedToCart'))
  } catch {
    showFlash('error', t('product.errorCart'))
  } finally {
    addingCart.value = false
  }
}

async function handleAddToWishlist() {
  if (!product.value || !auth.isLoggedIn) return
  addingWishlist.value = true
  try {
    await wishlistApi.addItem(product.value.id)
    showFlash('success', t('product.addedToWishlist'))
  } catch {
    showFlash('error', t('product.errorWishlist'))
  } finally {
    addingWishlist.value = false
  }
}

function goBack() {
  router.back()
}

async function shareProduct() {
  if (!product.value) return
  const url = window.location.href
  if (navigator.share) {
    try {
      await navigator.share({
        title: product.value.name,
        url: url
      })
    } catch {
      // Ignored
    }
  } else {
    try {
      await navigator.clipboard.writeText(url)
      showFlash('success', t('product.linkCopied'))
    } catch {
      showFlash('error', 'Error copying link')
    }
  }
}

// ── Reviews ──────────────────────────────────────────────────────────────────
const reviews        = ref<Review[]>([])
const reviewsLoading = ref(false)
const reviewsError   = ref('')
const newRating      = ref(5)
const newComment     = ref('')
const submitting     = ref(false)
const submitError    = ref('')
const deletingId     = ref<number | null>(null)

function reviewEmail(r: Review): string {
  return r.user_email ?? r.user?.email ?? ''
}

function stars(n: number): string {
  return '★'.repeat(Math.max(1, Math.min(5, n))) + '☆'.repeat(5 - Math.max(1, Math.min(5, n)))
}

function formatReviewDate(dateStr: string): string {
  if (!dateStr) return ''
  return new Intl.DateTimeFormat('es-ES', { day: '2-digit', month: 'short', year: 'numeric' }).format(new Date(dateStr))
}

async function fetchReviews() {
  const id = Number(route.params.id)
  reviewsLoading.value = true
  reviewsError.value = ''
  try {
    const res = await client.get(`/api/v1/products/${id}/reviews`)
    const data = res.data
    reviews.value = Array.isArray(data) ? data
      : Array.isArray(data?.data) ? data.data
      : []
  } catch {
    reviewsError.value = t('reviews.loadError')
  } finally {
    reviewsLoading.value = false
  }
}

async function submitReview() {
  const id = Number(route.params.id)
  submitError.value = ''
  if (!newComment.value.trim()) {
    submitError.value = t('reviews.commentRequired')
    return
  }
  submitting.value = true
  try {
    await client.post(`/api/v1/products/${id}/reviews`, {
      review: { rating: newRating.value, comment: newComment.value.trim() },
    })
    newRating.value  = 5
    newComment.value = ''
    await fetchReviews()
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string } } }
    submitError.value = err?.response?.data?.error ?? t('common.error')
  } finally {
    submitting.value = false
  }
}

async function deleteReview(reviewId: number) {
  const productId = Number(route.params.id)
  deletingId.value = reviewId
  try {
    await client.delete(`/api/v1/products/${productId}/reviews/${reviewId}`)
    reviews.value = reviews.value.filter(r => r.id !== reviewId)
  } catch {
    // silently ignore
  } finally {
    deletingId.value = null
  }
}
</script>

<template>
  <div class="product-view">
    <!-- Back button -->
    <button class="back-btn" @click="goBack">
      ← {{ t('product.back') }}
    </button>

    <!-- Loading -->
    <div v-if="loading" class="detail-layout">
      <div class="skeleton-image"></div>
      <div class="skeleton-info">
        <div class="skeleton skeleton-badge"></div>
        <div class="skeleton skeleton-h1"></div>
        <div class="skeleton skeleton-price"></div>
        <div class="skeleton skeleton-text"></div>
        <div class="skeleton skeleton-text short"></div>
        <div class="skeleton skeleton-btn-lg"></div>
      </div>
    </div>

    <!-- Error -->
    <div v-else-if="error || !product" class="state-box error-box">
      <span class="state-icon">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" width="52" height="52"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
      </span>
      <h3>{{ error || t('product.notFound') }}</h3>
      <button class="btn-secondary" @click="goBack">{{ t('product.back') }}</button>
    </div>

    <!-- Product detail -->
    <div v-else class="detail-layout">
      <!-- Left: image -->
      <div class="image-col">
        <div class="image-frame">
          <img
            v-if="product.image_url"
            :src="product.image_url"
            :alt="product.name"
            class="product-img"
          />
          <div v-else class="product-placeholder">
            <span class="placeholder-letter">{{ placeholderLetter(product.name) }}</span>
          </div>
        </div>
      </div>

      <!-- Right: info -->
      <div class="info-col">
        <!-- Category badge -->
        <span v-if="categoryLabel(product)" class="category-badge">
          {{ categoryLabel(product) }}
        </span>

        <!-- Name -->
        <h1 class="product-name">{{ product.name }}</h1>

        <!-- Share Button -->
        <div class="share-row">
          <button class="share-btn" @click="shareProduct" :title="t('product.share')">
            <svg viewBox="0 0 24 24" width="16" height="16" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="18" cy="5" r="3"></circle>
              <circle cx="6" cy="12" r="3"></circle>
              <circle cx="18" cy="19" r="3"></circle>
              <line x1="8.59" y1="13.51" x2="15.42" y2="17.49"></line>
              <line x1="15.41" y1="6.51" x2="8.59" y2="10.49"></line>
            </svg>
            {{ t('product.share') }}
          </button>
        </div>

        <!-- Price -->
        <div class="price-row">
          <span class="product-price">{{ formatCurrencyPrice(product.price) }}</span>
        </div>

        <!-- Stock indicator -->
        <div class="stock-row">
          <span v-if="product.stock > 0" class="stock-indicator in-stock">
            <span class="dot"></span> {{ t('product.inStock') }}
            <span class="stock-count">({{ product.stock }} {{ product.stock === 1 ? 'unit' : 'units' }})</span>
          </span>
          <span v-else class="stock-indicator out-stock">
            <span class="dot"></span> {{ t('product.noStock') }}
          </span>
        </div>

        <!-- Description -->
        <div v-if="product.description" class="description-block">
          <h4 class="section-label">{{ t('product.description') }}</h4>
          <p class="description-text">{{ product.description }}</p>
        </div>

        <!-- Divider -->
        <hr class="divider" />

        <!-- Auth guard notice -->
        <p v-if="!auth.isLoggedIn" class="login-hint">
          {{ t('product.loginToAdd') }}
        </p>

        <template v-if="auth.isLoggedIn">
          <!-- Quantity selector -->
          <div v-if="product.stock > 0" class="qty-row">
            <label class="qty-label" for="qty-input">{{ t('product.quantity') }}</label>
            <div class="qty-control">
              <button class="qty-btn" :disabled="qty <= 1" @click="qty = Math.max(1, qty - 1)">−</button>
              <input
                id="qty-input"
                v-model.number="qty"
                type="number"
                class="qty-input"
                :min="1"
                :max="product.stock"
              />
              <button class="qty-btn" :disabled="qty >= product.stock" @click="qty = Math.min(product.stock, qty + 1)">+</button>
            </div>
          </div>

          <!-- Action buttons -->
          <div class="action-row">
            <button
              class="btn-primary action-btn cart-btn"
              :disabled="addingCart || product.stock === 0"
              @click="handleAddToCart"
            >
              <span v-if="addingCart" class="btn-spinner"></span>
              <span v-else style="display:inline-flex;align-items:center;gap:7px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="18" height="18"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
                {{ t('product.addToCart') }}
              </span>
            </button>

            <button
              class="btn-secondary action-btn wish-btn"
              :disabled="addingWishlist"
              @click="handleAddToWishlist"
            >
              <span v-if="addingWishlist" class="btn-spinner dark"></span>
              <span v-else style="display:inline-flex;align-items:center;gap:7px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="18" height="18"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                {{ t('product.addToWishlist') }}
              </span>
            </button>
          </div>
        </template>

        <!-- Flash message -->
        <Transition name="flash">
          <div v-if="flash" :class="['flash-message', flash.type]">
            {{ flash.type === 'success' ? '✓' : '✗' }} {{ flash.msg }}
          </div>
        </Transition>
      </div>
    </div>

    <!-- ── Reviews section ─────────────────────────────────────────────────── -->
    <section v-if="product" class="reviews-section">
      <h2 class="reviews-title">{{ t('product.reviews') }}</h2>

      <!-- Loading -->
      <div v-if="reviewsLoading" class="reviews-loading">
        <span class="spinner-sm"></span>
      </div>

      <!-- Error -->
      <p v-else-if="reviewsError" class="reviews-error">{{ reviewsError }}</p>

      <!-- List -->
      <template v-else>
        <p v-if="!reviews.length" class="reviews-empty">{{ t('reviews.empty') }}</p>
        <TransitionGroup v-else name="review-fade" tag="ul" class="reviews-list">
          <li
            v-for="review in reviews"
            :key="review.id"
            class="review-card"
          >
            <div class="review-header">
              <div class="review-meta">
                <span class="review-author">{{ reviewEmail(review) }}</span>
                <span class="review-stars">{{ stars(review.rating) }}</span>
              </div>
              <div class="review-header-right">
                <time class="review-date">{{ formatReviewDate(review.created_at) }}</time>
                <button
                  v-if="auth.isLoggedIn && auth.user && reviewEmail(review) === auth.user.email"
                  class="delete-btn"
                  :disabled="deletingId === review.id"
                  @click="deleteReview(review.id)"
                >
                  <span v-if="deletingId === review.id" class="spinner-xs"></span>
                  <span v-else>{{ t('reviews.delete') }}</span>
                </button>
              </div>
            </div>
            <p class="review-comment">{{ review.comment }}</p>
          </li>
        </TransitionGroup>
      </template>

      <!-- Form (logged-in only) -->
      <div v-if="auth.isLoggedIn" class="review-form">
        <h3 class="form-title">{{ t('reviews.writeTitle') }}</h3>
        <div class="form-row">
          <label class="form-label" for="review-rating">{{ t('reviews.rating') }}</label>
          <div class="rating-select">
            <button
              v-for="n in 5"
              :key="n"
              class="star-btn"
              :class="{ active: n <= newRating }"
              type="button"
              @click="newRating = n"
            >★</button>
          </div>
        </div>
        <div class="form-row">
          <label class="form-label" for="review-comment">{{ t('reviews.comment') }}</label>
          <textarea
            id="review-comment"
            v-model="newComment"
            class="review-textarea"
            rows="3"
            :placeholder="t('reviews.commentPlaceholder')"
            :disabled="submitting"
          ></textarea>
        </div>
        <p v-if="submitError" class="form-error">{{ submitError }}</p>
        <button
          class="btn-primary submit-review-btn"
          :disabled="submitting"
          @click="submitReview"
        >
          <span v-if="submitting" class="btn-spinner"></span>
          <span v-else>{{ t('reviews.submit') }}</span>
        </button>
      </div>
    </section>

    <!-- ── Related Products ────────────────────────────────────────────────── -->
    <section v-if="relatedProducts.length > 0" class="related-section">
      <h2 class="related-title">{{ t('product.relatedProducts') }}</h2>
      <div class="related-grid">
        <RouterLink
          v-for="rel in relatedProducts"
          :key="rel.id"
          :to="`/product/${rel.id}`"
          class="related-card"
        >
          <div class="related-img-wrap">
            <img v-if="rel.image_url" :src="rel.image_url" :alt="rel.name" class="related-img" />
            <div v-else class="related-placeholder">{{ placeholderLetter(rel.name) }}</div>
          </div>
          <div class="related-info">
            <h4 class="related-name">{{ rel.name }}</h4>
            <span class="related-price">{{ formatCurrencyPrice(rel.price) }}</span>
            <span class="related-view-btn">{{ t('product.viewProduct') }}</span>
          </div>
        </RouterLink>
      </div>
    </section>

  </div>
</template>

<style scoped>
/* ── Container ───────────────────────────────────────────────── */
.product-view {
  max-width: 1100px;
  margin: 0 auto;
  padding: 28px 0 60px;
}

/* ── Back button ────────────────────────────────────────────────────────────── */
.back-btn {
  background: none;
  border: none;
  color: var(--primary);
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  padding: 0;
  margin-bottom: 28px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  transition: opacity 0.15s;
}
.back-btn:hover { opacity: 0.75; }

/* ── Two-column layout ──────────────────────────────────────────────────────── */
.detail-layout {
  display: grid;
  grid-template-columns: 40% 1fr;
  gap: 48px;
  align-items: start;
}

@media (max-width: 768px) {
  .detail-layout { grid-template-columns: 1fr; gap: 28px; }
  .product-view { padding: 16px 16px 48px; }
}

/* ── Image column ───────────────────────────────────────────────────────────── */
.image-col { position: sticky; top: 80px; }

.image-frame {
  width: 100%;
  height: 340px;
  border-radius: 12px;
  overflow: hidden;
  border: 1px solid var(--border);
  background: var(--bg-secondary);
  box-shadow: 0 4px 24px rgba(0,0,0,0.09);
}

.product-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}
.image-frame:hover .product-img {
  transform: scale(1.03);
}

.product-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #e47911 0%, #f0a030 50%, #f5c060 100%);
}
.placeholder-letter {
  font-size: 80px;
  font-weight: 900;
  color: #fff;
  opacity: 0.85;
  text-shadow: 0 4px 16px rgba(0,0,0,0.2);
  line-height: 1;
}

/* ── Info column ────────────────────────────────────────────────────────────── */
.info-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* Category badge */
.category-badge {
  display: inline-block;
  background: color-mix(in srgb, var(--primary) 15%, transparent);
  color: var(--primary);
  border: 1px solid color-mix(in srgb, var(--primary) 35%, transparent);
  font-size: 12px;
  font-weight: 700;
  padding: 4px 12px;
  border-radius: 20px;
  letter-spacing: 0.4px;
  align-self: flex-start;
  text-transform: uppercase;
}

/* Name */
.product-name {
  font-size: 28px;
  font-weight: 700;
  color: var(--text);
  margin: 0;
  line-height: 1.3;
}

/* Price */
.price-row { display: flex; align-items: baseline; gap: 10px; }
.product-price {
  font-size: 32px;
  font-weight: 800;
  color: var(--text);
  letter-spacing: -0.5px;
}

/* Share */
.share-row {
  margin-top: -8px;
  margin-bottom: 12px;
}
.share-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  background: none;
  border: none;
  color: var(--text-muted);
  font-size: 0.85rem;
  font-weight: 500;
  cursor: pointer;
  padding: 6px 10px;
  margin-left: -10px;
  border-radius: 6px;
  transition: all 0.2s;
}
.share-btn:hover {
  background: var(--bg-secondary);
  color: var(--text);
}

/* Stock */
.stock-row { display: flex; align-items: center; }
.stock-indicator {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
  font-weight: 600;
}
.dot {
  display: inline-block;
  width: 9px;
  height: 9px;
  border-radius: 50%;
}
.in-stock { color: #16a34a; }
.in-stock .dot { background: #16a34a; box-shadow: 0 0 6px #16a34a88; }
.out-stock { color: #9ca3af; }
.out-stock .dot { background: #9ca3af; }
.stock-count {
  font-size: 12px;
  font-weight: 400;
  color: var(--text-muted);
}

/* Description */
.section-label {
  font-size: 12px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.6px;
  color: var(--text-muted);
  margin: 0 0 6px;
}
.description-text {
  font-size: 15px;
  line-height: 1.65;
  color: var(--text-muted);
  margin: 0;
}

/* Divider */
.divider {
  border: none;
  border-top: 1px solid var(--border);
  margin: 4px 0;
}

/* Login hint */
.login-hint {
  font-size: 14px;
  color: var(--text-muted);
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 12px 16px;
  margin: 0;
}

/* Quantity control */
.qty-row {
  display: flex;
  align-items: center;
  gap: 16px;
}
.qty-label {
  font-size: 14px;
  font-weight: 600;
  color: var(--text);
  min-width: 60px;
}
.qty-control {
  display: flex;
  align-items: center;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  overflow: hidden;
}
.qty-btn {
  background: var(--bg-secondary);
  border: none;
  color: var(--text);
  font-size: 18px;
  width: 38px;
  height: 38px;
  cursor: pointer;
  transition: background 0.15s;
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}
.qty-btn:hover:not(:disabled) { background: var(--border); }
.qty-btn:disabled { opacity: 0.4; cursor: not-allowed; }
.qty-input {
  width: 52px;
  height: 38px;
  text-align: center;
  border: none;
  border-left: 1.5px solid var(--border);
  border-right: 1.5px solid var(--border);
  background: var(--card-bg);
  color: var(--text);
  font-size: 15px;
  font-weight: 600;
  outline: none;
  -moz-appearance: textfield;
}
.qty-input::-webkit-inner-spin-button,
.qty-input::-webkit-outer-spin-button { -webkit-appearance: none; }

/* Action buttons */
.action-row {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}
.action-btn {
  flex: 1;
  min-width: 140px;
  padding: 13px 20px;
  font-size: 15px;
  font-weight: 700;
  border-radius: 10px;
  cursor: pointer;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: transform 0.15s, box-shadow 0.15s, opacity 0.15s;
}
.action-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(0,0,0,0.12);
}
.action-btn:active:not(:disabled) { transform: scale(0.97); }
.action-btn:disabled { opacity: 0.55; cursor: not-allowed; }

/* btn-secondary override for wish button */
.wish-btn {
  background: transparent;
  border: 1.5px solid var(--border) !important;
  color: var(--text);
}
.wish-btn:hover:not(:disabled) {
  border-color: var(--primary) !important;
  color: var(--primary);
}

/* Spinner */
.btn-spinner {
  display: inline-block;
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255,255,255,0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}
.btn-spinner.dark {
  border-color: rgba(0,0,0,0.2);
  border-top-color: var(--text);
}

/* Flash message */
.flash-message {
  padding: 12px 18px;
  border-radius: 8px;
  font-size: 14px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 8px;
}
.flash-message.success {
  background: rgba(22, 163, 74, 0.12);
  color: #15803d;
  border: 1px solid rgba(22, 163, 74, 0.3);
}
.flash-message.error {
  background: rgba(220, 38, 38, 0.10);
  color: #dc2626;
  border: 1px solid rgba(220, 38, 38, 0.25);
}

/* Flash transition */
.flash-enter-active, .flash-leave-active {
  transition: opacity 0.3s, transform 0.3s;
}
.flash-enter-from { opacity: 0; transform: translateY(-8px); }
.flash-leave-to  { opacity: 0; transform: translateY(-8px); }

/* ── States ───────────────────────────────────────────────────────────────────── */
.state-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 80px 24px;
  text-align: center;
  gap: 16px;
  color: var(--text-muted);
}
.state-icon { color: var(--text-muted); }
.state-box h3 { font-size: 22px; font-weight: 700; color: var(--text); margin: 0; }

/* ── Skeleton ─────────────────────────────────────────────────────────────────── */
.skeleton-image {
  width: 100%;
  height: 340px;
  border-radius: 12px;
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite;
}
.skeleton-info {
  display: flex;
  flex-direction: column;
  gap: 16px;
  padding-top: 4px;
}
.skeleton {
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite;
  border-radius: 6px;
}
.skeleton-badge  { height: 22px; width: 100px; border-radius: 20px; }
.skeleton-h1     { height: 36px; width: 80%; }
.skeleton-price  { height: 44px; width: 120px; }
.skeleton-text   { height: 14px; }
.skeleton-text.short { width: 60%; }
.skeleton-btn-lg { height: 50px; border-radius: 10px; margin-top: 8px; }

@keyframes shimmer {
  from { background-position: 200% 0; }
  to   { background-position: -200% 0; }
}

/* ── Spinner ─────────────────────────────────────────────────────────────── */
.btn-spinner {
  display: inline-block;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  border: 2px solid transparent;
  border-top-color: currentColor;
  animation: spin 0.6s linear infinite;
}
.btn-spinner.dark {
  border-top-color: var(--text);
}
@keyframes spin { to { transform: rotate(360deg); } }

/* ── Related Products ──────────────────────────────────────────────────────── */
.related-section {
  margin-top: 64px;
  padding-top: 48px;
  border-top: 1px solid var(--border);
}
.related-title {
  font-size: 1.5rem;
  font-weight: 800;
  color: var(--text);
  margin-bottom: 24px;
}
.related-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 20px;
}
.related-card {
  display: flex;
  flex-direction: column;
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  overflow: hidden;
  text-decoration: none;
  transition: transform 0.2s, box-shadow 0.2s;
}
.related-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 24px rgba(0, 0, 0, 0.08);
}
.related-img-wrap {
  width: 100%;
  aspect-ratio: 1;
  background: var(--bg-secondary);
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
}
.related-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}
.related-placeholder {
  font-size: 48px;
  font-weight: 800;
  color: var(--border);
}
.related-info {
  padding: 16px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.related-name {
  font-size: 1rem;
  font-weight: 600;
  color: var(--text);
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.related-price {
  font-size: 1.1rem;
  font-weight: 700;
  color: var(--primary);
}
.related-view-btn {
  margin-top: 4px;
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text-muted);
  text-decoration: underline;
}
.related-card:hover .related-view-btn {
  color: var(--primary);
}

/* ── Responsive ────────────────────────────────────────────────────────────── */
.reviews-section {
  margin-top: 56px;
  padding-top: 40px;
  border-top: 2px solid var(--border);
  max-width: 1100px;
}

.reviews-title {
  font-size: 1.4rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 28px;
}

/* Loading / error / empty */
.reviews-loading {
  display: flex;
  justify-content: center;
  padding: 24px 0;
}

.reviews-error,
.reviews-empty {
  font-size: 0.95rem;
  color: var(--text-muted);
  padding: 16px 0;
  margin: 0;
}

/* Review list */
.reviews-list {
  list-style: none;
  padding: 0;
  margin: 0 0 40px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.review-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 20px 24px;
  transition: box-shadow 0.2s;
}

.review-card:hover {
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.07);
}

.review-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 10px;
  flex-wrap: wrap;
}

.review-meta {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.review-author {
  font-size: 0.88rem;
  font-weight: 700;
  color: var(--text);
}

.review-stars {
  font-size: 1rem;
  color: var(--primary);
  letter-spacing: 1px;
}

.review-header-right {
  display: flex;
  align-items: center;
  gap: 12px;
}

.review-date {
  font-size: 0.78rem;
  color: var(--text-muted);
}

.review-comment {
  font-size: 0.93rem;
  line-height: 1.6;
  color: var(--text-muted);
  margin: 0;
}

/* Delete button */
.delete-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  font-size: 0.75rem;
  font-weight: 600;
  background: transparent;
  border: 1px solid var(--border);
  border-radius: 6px;
  color: var(--text-muted);
  cursor: pointer;
  transition: color 0.2s, border-color 0.2s, background 0.2s;
}

.delete-btn:hover:not(:disabled) {
  color: #d93025;
  border-color: #d93025;
  background: rgba(217, 48, 37, 0.06);
}

.delete-btn:disabled { opacity: 0.5; cursor: not-allowed; }

/* Review form */
.review-form {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 14px;
  padding: 28px 28px 24px;
}

.form-title {
  font-size: 1.05rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 20px;
}

.form-row {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin-bottom: 16px;
}

.form-label {
  font-size: 0.82rem;
  font-weight: 700;
  color: var(--text);
  text-transform: uppercase;
  letter-spacing: 0.4px;
}

/* Star rating picker */
.rating-select {
  display: flex;
  gap: 4px;
}

.star-btn {
  font-size: 1.6rem;
  background: none;
  border: none;
  color: var(--border);
  cursor: pointer;
  padding: 0 2px;
  line-height: 1;
  transition: color 0.15s, transform 0.1s;
}

.star-btn.active { color: var(--primary); }
.star-btn:hover  { color: var(--primary-hover); transform: scale(1.15); }

/* Textarea */
.review-textarea {
  resize: vertical;
  min-height: 80px;
  border-radius: 8px;
  font-size: 0.93rem;
  line-height: 1.5;
  transition: border-color 0.2s, box-shadow 0.2s;
}

.review-textarea:focus {
  outline: none;
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(228, 121, 17, 0.12);
}

.form-error {
  font-size: 0.8rem;
  color: var(--color-error, #d93025);
  margin: -8px 0 12px;
}

.submit-review-btn {
  padding: 11px 28px;
  font-size: 0.95rem;
  font-weight: 700;
  border-radius: 8px;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: transform 0.15s, box-shadow 0.15s;
}

.submit-review-btn:hover:not(:disabled) {
  transform: translateY(-1px);
  box-shadow: 0 4px 14px rgba(228, 121, 17, 0.35);
}

.submit-review-btn:disabled { opacity: 0.6; cursor: not-allowed; }

/* Spinners */
.spinner-sm {
  width: 20px;
  height: 20px;
  border: 2.5px solid var(--border);
  border-top-color: var(--primary);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
  display: inline-block;
}

.spinner-xs {
  width: 12px;
  height: 12px;
  border: 2px solid rgba(0,0,0,0.15);
  border-top-color: currentColor;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
}

/* Review list transitions */
.review-fade-enter-active,
.review-fade-leave-active { transition: all 0.3s ease; }
.review-fade-enter-from   { opacity: 0; transform: translateY(10px); }
.review-fade-leave-to     { opacity: 0; transform: translateX(16px); }
</style>
