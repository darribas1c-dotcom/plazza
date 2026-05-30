<template>
  <div class="cart-page">
    <div class="container">

      <!-- Page Header -->
      <div class="page-header">
        <h1 class="page-title">
          {{ t('cart.title') }}
          <span v-if="items.length" class="item-count">{{ items.length }}</span>
        </h1>
      </div>

      <!-- Loading State -->
      <div v-if="loading" class="state-container">
        <div class="skeleton-layout">
          <div class="skeleton-items">
            <div v-for="i in 3" :key="i" class="skeleton-item">
              <div class="skeleton skeleton-thumb"></div>
              <div class="skeleton-info">
                <div class="skeleton skeleton-line wide"></div>
                <div class="skeleton skeleton-line medium"></div>
                <div class="skeleton skeleton-line short"></div>
              </div>
              <div class="skeleton skeleton-price"></div>
            </div>
          </div>
          <div class="skeleton-summary">
            <div class="skeleton skeleton-line wide"></div>
            <div class="skeleton skeleton-line medium"></div>
            <div class="skeleton skeleton-btn"></div>
          </div>
        </div>
      </div>

      <!-- Error State -->
      <div v-else-if="error" class="state-container">
        <div class="error-card">
          <span class="error-icon">⚠️</span>
          <p class="error-msg">{{ error }}</p>
          <button class="btn-primary" @click="fetchCart">{{ t('common.retry') }}</button>
        </div>
      </div>

      <!-- Empty State -->
      <div v-else-if="!items.length" class="state-container">
        <div class="empty-card">
          <div class="empty-illustration">
            <svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
              <circle cx="60" cy="60" r="55" fill="var(--bg-secondary)" />
              <path d="M35 42h5l8 30h34l6-22H48" stroke="var(--border)" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
              <circle cx="56" cy="78" r="4" fill="var(--border)" />
              <circle cx="74" cy="78" r="4" fill="var(--border)" />
              <path d="M60 30 L60 20 M50 34 L43 27 M70 34 L77 27" stroke="var(--text-muted)" stroke-width="2" stroke-linecap="round" opacity="0.4"/>
            </svg>
          </div>
          <h2 class="empty-title">{{ t('cart.empty') }}</h2>
          <p class="empty-sub">{{ t('cart.emptySub') }}</p>
          <router-link to="/" class="btn-primary empty-cta">{{ t('cart.browseCatalog') }}</router-link>
        </div>
      </div>

      <!-- Cart Content -->
      <div v-else class="cart-layout">

        <!-- ── Items Column ────────────────────────────────────────────── -->
        <div class="items-column">
          <div class="items-card">
            <h2 class="section-title">{{ t('cart.itemsTitle') }}</h2>

            <TransitionGroup name="item-slide" tag="ul" class="items-list">
              <li
                v-for="item in items"
                :key="item.id"
                class="item-row"
              >
                <!-- Thumbnail -->
                <div class="item-thumb">
                  <div class="thumb-gradient">
                    <span class="thumb-icon">📦</span>
                  </div>
                </div>

                <!-- Info -->
                <div class="item-info">
                  <p class="item-name">{{ getItemName(item) }}</p>
                  <div class="item-meta">
                    <span class="qty-badge">× {{ item.quantity }}</span>
                    <span class="unit-price">{{ formatPrice(getItemPrice(item)) }} / ud.</span>
                  </div>
                </div>

                <!-- Right: total + remove -->
                <div class="item-right">
                  <p class="item-total">{{ formatPrice(getItemTotal(item)) }}</p>
                  <button
                    class="remove-btn"
                    :disabled="removingId === item.id"
                    :title="t('cart.remove')"
                    @click="removeItem(item.id)"
                  >
                    <span v-if="removingId === item.id" class="spinner-sm"></span>
                    <template v-else>
                      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <polyline points="3 6 5 6 21 6"/>
                        <path d="M19 6l-1 14a2 2 0 01-2 2H8a2 2 0 01-2-2L5 6"/>
                        <path d="M10 11v6M14 11v6"/>
                        <path d="M9 6V4a1 1 0 011-1h4a1 1 0 011 1v2"/>
                      </svg>
                      <span class="remove-label">{{ t('cart.remove') }}</span>
                    </template>
                  </button>
                </div>
              </li>
            </TransitionGroup>
          </div>
        </div>

        <!-- ── Summary Column ──────────────────────────────────────────── -->
        <div class="summary-column">
          <div class="summary-card">
            <h2 class="summary-title">{{ t('cart.orderSummary') }}</h2>

            <!-- Price breakdown -->
            <div class="summary-lines">
              <div class="summary-line">
                <span>{{ t('cart.subtotal') }} ({{ totalUnits }} ud.)</span>
                <span>{{ formatPrice(subtotal) }}</span>
              </div>
              <Transition name="coupon-fade">
                <div v-if="couponData" class="summary-line discount-line">
                  <span class="discount-label">
                    🏷️ {{ t('cart.couponDiscount') }}
                    <span class="coupon-code-tag">{{ couponData.code }}</span>
                  </span>
                  <span class="discount-amount">−{{ formatPrice(discount) }}</span>
                </div>
              </Transition>
              <div class="summary-line">
                <span>{{ t('cart.shipping') }}</span>
                <span class="free-tag">{{ t('cart.free') }}</span>
              </div>
              <div class="summary-divider"></div>
              <div class="summary-line total-line">
                <span>{{ t('cart.total') }}</span>
                <span class="total-amount">{{ formatPrice(total) }}</span>
              </div>
            </div>

            <!-- ── Coupon widget ──────────────────────────────────────────── -->
            <div class="coupon-section">
              <!-- Applied state -->
              <Transition name="coupon-fade">
                <div v-if="couponData" class="coupon-applied">
                  <span class="coupon-applied-text">
                    ✅ {{ t('cart.couponApplied') }}
                  </span>
                  <button class="coupon-remove-btn" :title="t('cart.couponRemove')" @click="removeCoupon">×</button>
                </div>
              </Transition>
              <!-- Input state -->
              <Transition name="coupon-fade">
                <div v-if="!couponData" class="coupon-input-row">
                  <input
                    v-model="couponCode"
                    type="text"
                    class="coupon-input"
                    :placeholder="t('cart.couponPlaceholder')"
                    :disabled="applyingCoupon"
                    @keyup.enter="applyCoupon"
                  />
                  <button
                    class="coupon-apply-btn btn-secondary"
                    :disabled="applyingCoupon || !couponCode.trim()"
                    @click="applyCoupon"
                  >
                    <span v-if="applyingCoupon" class="spinner-xs"></span>
                    <span v-else>{{ t('cart.couponApply') }}</span>
                  </button>
                </div>
              </Transition>
              <Transition name="coupon-fade">
                <p v-if="couponError" class="coupon-error">{{ couponError }}</p>
              </Transition>
            </div>

            <!-- Step 1: Checkout button -->
            <div v-if="!showAddressForm">
              <button class="checkout-btn btn-primary" @click="showAddressForm = true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M5 12h14M12 5l7 7-7 7"/>
                </svg>
                {{ t('cart.checkout') }}
              </button>
            </div>

            <!-- Step 2: Address form -->
            <Transition name="form-expand">
              <div v-if="showAddressForm" class="address-form">
                <label class="form-label" for="delivery-address">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="label-icon">
                    <path d="M21 10c0 7-9 13-9 13S3 17 3 10a9 9 0 0118 0z"/>
                    <circle cx="12" cy="10" r="3"/>
                  </svg>
                  {{ t('cart.address') }}
                </label>
                <input
                  id="delivery-address"
                  v-model="address"
                  type="text"
                  class="address-input"
                  :placeholder="t('cart.addressPlaceholder')"
                  :disabled="checkingOut"
                  @keyup.enter="confirmCheckout"
                />
                <p v-if="addressError" class="field-error">{{ addressError }}</p>
                <div class="form-actions">
                  <button
                    class="btn-secondary cancel-form-btn"
                    :disabled="checkingOut"
                    @click="showAddressForm = false; address = ''; addressError = ''"
                  >
                    {{ t('common.cancel') }}
                  </button>
                  <button
                    class="btn-primary confirm-btn"
                    :disabled="checkingOut"
                    @click="confirmCheckout"
                  >
                    <span v-if="checkingOut" class="spinner-sm"></span>
                    <span v-else>{{ t('cart.confirmOrder') }}</span>
                  </button>
                </div>
              </div>
            </Transition>

            <!-- Trust badges -->
            <div class="security-badges">
              <span class="badge">🔒 {{ t('cart.badgeSecure') }}</span>
              <span class="badge">🚚 {{ t('cart.badgeShipping') }}</span>
              <span class="badge">↩️ {{ t('cart.badgeReturn') }}</span>
            </div>
          </div>
        </div>

      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { cartApi } from '@/api/cart'
import { ordersApi } from '@/api/orders'
import client from '@/api/client'

const { t } = useI18n()
const router = useRouter()

// ── Types ─────────────────────────────────────────────────────────────────────
interface CartItem {
  id: number
  product_id: number
  quantity: number
  price?: number
  total_price?: number
  product_name?: string
  product?: { name: string; price: number }
}

// ── State ─────────────────────────────────────────────────────────────────────
const items      = ref<CartItem[]>([])
const loading    = ref(false)
const error      = ref('')
const removingId = ref<number | null>(null)

const showAddressForm = ref(false)
const address         = ref('')
const addressError    = ref('')
const checkingOut     = ref(false)

// Coupon
interface CouponData {
  code: string
  discount_type: 'percentage' | 'fixed'
  discount_value: number
}
const couponCode    = ref('')
const couponData    = ref<CouponData | null>(null)
const couponError   = ref('')
const applyingCoupon = ref(false)

// ── Helpers ───────────────────────────────────────────────────────────────────
function normalizeItems(data: unknown): CartItem[] {
  if (Array.isArray(data)) return data as CartItem[]
  const d = data as Record<string, unknown>
  if (d?.data && (d.data as Record<string, unknown>)?.items)
    return (d.data as Record<string, unknown>).items as CartItem[]
  if (d?.items) return d.items as CartItem[]
  return []
}

function getItemName(item: CartItem): string {
  return item.product_name ?? item.product?.name ?? `Producto #${item.product_id}`
}

function getItemPrice(item: CartItem): number {
  return Number(item.price ?? item.product?.price ?? 0)
}

function getItemTotal(item: CartItem): number {
  if (item.total_price !== undefined) return Number(item.total_price)
  return getItemPrice(item) * item.quantity
}

function formatPrice(val: number): string {
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(val)
}

// ── Computed ──────────────────────────────────────────────────────────────────
const subtotal = computed(() =>
  items.value.reduce((sum, item) => sum + getItemTotal(item), 0)
)

const totalUnits = computed(() =>
  items.value.reduce((sum, item) => sum + item.quantity, 0)
)

const discount = computed((): number => {
  if (!couponData.value) return 0
  if (couponData.value.discount_type === 'percentage') {
    return subtotal.value * (couponData.value.discount_value / 100)
  }
  return Math.min(couponData.value.discount_value, subtotal.value)
})

const total = computed(() => subtotal.value - discount.value)

// ── API calls ─────────────────────────────────────────────────────────────────
async function fetchCart() {
  loading.value = true
  error.value = ''
  try {
    const res = await cartApi.get()
    items.value = normalizeItems(res.data)
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string } }; message?: string }
    error.value = err?.response?.data?.error ?? t('common.error')
  } finally {
    loading.value = false
  }
}

async function removeItem(id: number) {
  removingId.value = id
  try {
    await cartApi.removeItem(id)
    items.value = items.value.filter(i => i.id !== id)
  } catch {
    // silently ignore — item stays in list, user can retry
  } finally {
    removingId.value = null
  }
}

async function confirmCheckout() {
  addressError.value = ''
  if (!address.value.trim()) {
    addressError.value = t('cart.addressRequired')
    return
  }
  checkingOut.value = true
  try {
    await ordersApi.create(address.value.trim())
    router.push('/orders')
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string } } }
    addressError.value = err?.response?.data?.error ?? t('common.error')
  } finally {
    checkingOut.value = false
  }
}

async function applyCoupon() {
  const code = couponCode.value.trim()
  if (!code) return
  couponError.value = ''
  applyingCoupon.value = true
  try {
    const res = await client.post('/api/v1/coupons/validate', { code })
    couponData.value = { code, ...res.data }
    couponCode.value = ''
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string }; status?: number } }
    couponData.value = null
    couponError.value = err?.response?.data?.error ?? t('cart.couponInvalid')
  } finally {
    applyingCoupon.value = false
  }
}

function removeCoupon() {
  couponData.value = null
  couponCode.value = ''
  couponError.value = ''
}

onMounted(fetchCart)
</script>

<style scoped>
/* ── Layout ───────────────────────────────────────────────────── */
.cart-page {
  min-height: 100vh;
  background: var(--bg);
  padding: 32px 0 72px;
}

.page-header { margin-bottom: 28px; }

.page-title {
  font-size: 1.7rem;
  font-weight: 800;
  color: var(--text);
  display: flex;
  align-items: center;
  gap: 10px;
  letter-spacing: -0.03em;
  line-height: 1.2;
}

.item-count {
  font-size: 0.9rem;
  font-weight: 600;
  color: var(--text-muted);
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: var(--r-full);
  padding: 2px 10px;
}

.cart-layout {
  display: grid;
  grid-template-columns: 1fr 360px;
  gap: 24px;
  align-items: start;
}

@media (max-width: 900px) {
  .cart-layout { grid-template-columns: 1fr; }
  .summary-column { order: -1; }
}

/* ── State containers ────────────────────────────────────────────────────── */
.state-container {
  display: flex;
  justify-content: center;
  padding: 48px 16px;
}

/* ── Empty state ──────────────────────────────────────────────── */
.empty-card {
  background: var(--surface);
  border-radius: var(--r-xl);
  border: 1px solid var(--border);
  padding: 56px 40px;
  text-align: center;
  max-width: 420px;
  width: 100%;
  box-shadow: var(--shadow-sm);
}

.empty-illustration svg {
  width: 120px;
  height: 120px;
  margin-bottom: 20px;
}

.empty-title {
  font-size: 1.4rem;
  font-weight: 600;
  color: var(--text);
  margin-bottom: 8px;
}

.empty-sub {
  color: var(--text-muted);
  font-size: 0.95rem;
  margin-bottom: 24px;
}

.empty-cta {
  display: inline-block;
  padding: 12px 28px;
  border-radius: 8px;
  font-size: 0.95rem;
  font-weight: 600;
  transition: background 0.2s, transform 0.15s;
}

.empty-cta:hover { transform: translateY(-2px); }

/* ── Error card ──────────────────────────────────────────────────────────── */
.error-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 40px;
  text-align: center;
}

.error-icon { font-size: 2.5rem; display: block; margin-bottom: 12px; }
.error-msg  { color: var(--text-muted); margin-bottom: 20px; }

/* ── Items card ───────────────────────────────────────────────── */
.items-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  box-shadow: var(--shadow-sm);
}

.section-title {
  font-size: 0.95rem;
  font-weight: 700;
  color: var(--text);
  padding: 18px 24px 14px;
  border-bottom: 1px solid var(--border);
  margin: 0;
  letter-spacing: -0.01em;
}

.items-list { list-style: none; padding: 0; margin: 0; }

.item-row {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px 24px;
  border-bottom: 1px solid var(--border);
  transition: background 0.2s;
}

.item-row:last-child { border-bottom: none; }
.item-row:hover      { background: var(--bg-secondary); }

/* Thumbnail */
.item-thumb { flex-shrink: 0; }

.thumb-gradient {
  width: 68px;
  height: 68px;
  border-radius: var(--r);
  background: linear-gradient(145deg, #f97316 0%, #fb923c 50%, #fdba74 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.6rem;
  box-shadow: 0 3px 10px rgba(228,121,17,0.25);
}

/* Info */
.item-info {
  flex: 1;
  min-width: 0;
}

.item-name {
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text);
  margin: 0 0 6px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.item-meta {
  display: flex;
  align-items: center;
  gap: 10px;
}

.qty-badge {
  background: var(--primary);
  color: #fff;
  font-size: 0.75rem;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 999px;
}

.unit-price {
  font-size: 0.82rem;
  color: var(--text-muted);
}

/* Right side */
.item-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 10px;
  flex-shrink: 0;
}

.item-total {
  font-size: 1.05rem;
  font-weight: 700;
  color: var(--text);
  margin: 0;
}

.remove-btn {
  display: flex;
  align-items: center;
  gap: 5px;
  padding: 6px 10px;
  background: transparent;
  border: 1px solid var(--border);
  border-radius: 6px;
  color: var(--text-muted);
  font-size: 0.78rem;
  transition: color 0.2s, border-color 0.2s, background 0.2s;
  cursor: pointer;
}

.remove-btn svg {
  width: 14px;
  height: 14px;
  flex-shrink: 0;
}

.remove-btn:hover:not(:disabled) {
  color: #d93025;
  border-color: #d93025;
  background: rgba(217, 48, 37, 0.06);
}

.remove-btn:disabled { opacity: 0.5; cursor: not-allowed; }

/* ── Summary card ─────────────────────────────────────────────── */
.summary-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  padding: 22px 24px;
  position: sticky;
  top: 76px;
  box-shadow: var(--shadow-sm);
}

.summary-title {
  font-size: 0.95rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 18px;
  padding-bottom: 14px;
  border-bottom: 1px solid var(--border);
  letter-spacing: -0.01em;
}

.summary-lines { margin-bottom: 20px; }

.summary-line {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 0.9rem;
  color: var(--text-muted);
  margin-bottom: 10px;
}

.free-tag {
  color: #2e7d32;
  font-weight: 600;
  font-size: 0.85rem;
}

.summary-divider {
  height: 1px;
  background: var(--border);
  margin: 14px 0;
}

.total-line {
  font-size: 1rem;
  font-weight: 700;
  color: var(--text);
}

.total-amount {
  font-size: 1.25rem;
  color: var(--primary);
}

/* Checkout button */
.checkout-btn {
  width: 100%;
  padding: 13px;
  border-radius: var(--r);
  font-size: 0.95rem;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: background 0.2s, transform 0.15s, box-shadow 0.2s;
  box-shadow: var(--shadow-primary);
  letter-spacing: 0.01em;
}
.checkout-btn svg { width: 17px; height: 17px; }
.checkout-btn:hover {
  transform: translateY(-1px);
  box-shadow: var(--shadow-primary-lg);
}

/* ── Address form ────────────────────────────────────────────────────────── */
.address-form { padding-top: 4px; }

.form-label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text);
  margin-bottom: 8px;
}

.label-icon {
  width: 15px;
  height: 15px;
  color: var(--primary);
  flex-shrink: 0;
}

.address-input {
  width: 100%;
  margin-bottom: 6px;
  padding: 10px 12px;
  border-radius: 6px;
  box-sizing: border-box;
}

.field-error {
  color: var(--color-error, #d93025);
  font-size: 0.8rem;
  margin: 0 0 8px;
}

.form-actions {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}

.cancel-form-btn {
  flex: 1;
  padding: 10px;
  border-radius: 6px;
  font-size: 0.88rem;
}

.confirm-btn {
  flex: 2;
  padding: 10px;
  border-radius: 6px;
  font-size: 0.88rem;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
}

/* ── Security badges ──────────────────────────────────────────── */
.security-badges {
  display: flex;
  flex-direction: column;
  gap: 5px;
  margin-top: 16px;
  padding-top: 14px;
  border-top: 1px solid var(--border);
}
.badge {
  font-size: 0.77rem;
  color: var(--text-muted);
  font-weight: 500;
}

/* ── Spinner ─────────────────────────────────────────────────────────────── */
.spinner-sm {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255, 255, 255, 0.4);
  border-top-color: #fff;
  border-radius: 50%;
  display: inline-block;
  animation: spin 0.7s linear infinite;
  flex-shrink: 0;
}

@keyframes spin { to { transform: rotate(360deg); } }

/* ── Coupon section ──────────────────────────────────────────────────────── */
.coupon-section {
  margin-bottom: 16px;
}

/* Applied pill */
.coupon-applied {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 12px;
  background: rgba(22, 163, 74, 0.08);
  border: 1px solid rgba(22, 163, 74, 0.3);
  border-radius: 8px;
  margin-bottom: 6px;
}

.coupon-applied-text {
  font-size: 0.82rem;
  font-weight: 600;
  color: #15803d;
}

.coupon-remove-btn {
  background: none;
  border: none;
  color: #15803d;
  font-size: 1.1rem;
  line-height: 1;
  cursor: pointer;
  padding: 0 4px;
  opacity: 0.7;
  transition: opacity 0.2s;
  flex-shrink: 0;
}
.coupon-remove-btn:hover { opacity: 1; }

/* Input row */
.coupon-input-row {
  display: flex;
  gap: 8px;
}

.coupon-input {
  flex: 1;
  min-width: 0;
  padding: 9px 12px;
  border-radius: 6px;
  font-size: 0.85rem;
  box-sizing: border-box;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.coupon-input:focus {
  outline: none;
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(228, 121, 17, 0.12);
}

.coupon-apply-btn {
  padding: 9px 14px;
  border-radius: 6px;
  font-size: 0.82rem;
  font-weight: 700;
  white-space: nowrap;
  display: flex;
  align-items: center;
  gap: 5px;
  flex-shrink: 0;
  transition: opacity 0.2s;
}

.coupon-apply-btn:disabled { opacity: 0.5; cursor: not-allowed; }

.coupon-error {
  font-size: 0.78rem;
  color: var(--color-error, #d93025);
  margin: 6px 0 0;
}

/* Discount line in summary */
.discount-line {
  color: #15803d !important;
}

.discount-label {
  display: flex;
  align-items: center;
  gap: 6px;
}

.coupon-code-tag {
  font-size: 0.72rem;
  font-weight: 700;
  background: rgba(22, 163, 74, 0.12);
  color: #15803d;
  border-radius: 4px;
  padding: 1px 5px;
  text-transform: uppercase;
  letter-spacing: 0.4px;
}

.discount-amount {
  font-weight: 700;
  color: #15803d;
}

/* Spinner xs (for apply button) */
.spinner-xs {
  width: 12px;
  height: 12px;
  border: 2px solid rgba(0, 0, 0, 0.15);
  border-top-color: currentColor;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
}

/* Coupon fade transition */
.coupon-fade-enter-active,
.coupon-fade-leave-active { transition: opacity 0.25s ease, transform 0.25s ease; }
.coupon-fade-enter-from,
.coupon-fade-leave-to     { opacity: 0; transform: translateY(-6px); }

/* ── Skeleton ────────────────────────────────────────────────────────────── */
.skeleton-layout {
  display: grid;
  grid-template-columns: 65fr 35fr;
  gap: 24px;
  width: 100%;
  max-width: 1000px;
}

.skeleton {
  background: var(--border);
  border-radius: 6px;
  animation: shimmer 1.4s ease-in-out infinite;
}

@keyframes shimmer {
  0%, 100% { opacity: 0.4; }
  50%       { opacity: 0.9; }
}

.skeleton-item {
  display: flex;
  gap: 16px;
  padding: 20px;
  border-bottom: 1px solid var(--border);
  align-items: center;
}

.skeleton-items {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  overflow: hidden;
}

.skeleton-summary {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 24px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.skeleton-thumb  { width: 72px; height: 72px; border-radius: 10px; flex-shrink: 0; }
.skeleton-info   { flex: 1; display: flex; flex-direction: column; gap: 8px; }
.skeleton-price  { width: 60px; height: 20px; }
.skeleton-line   { height: 14px; }
.skeleton-line.wide   { width: 70%; }
.skeleton-line.medium { width: 45%; }
.skeleton-line.short  { width: 25%; }
.skeleton-btn    { height: 44px; border-radius: 8px; }

/* ── Transitions ─────────────────────────────────────────────────────────── */
.item-slide-leave-active {
  transition: all 0.35s ease;
  overflow: hidden;
}
.item-slide-leave-to {
  opacity: 0;
  transform: translateX(30px);
  max-height: 0;
  padding-top: 0;
  padding-bottom: 0;
}
.item-slide-enter-active { transition: all 0.3s ease; }
.item-slide-enter-from   { opacity: 0; transform: translateX(-20px); }

.form-expand-enter-active,
.form-expand-leave-active {
  transition: all 0.3s ease;
  overflow: hidden;
}
.form-expand-enter-from,
.form-expand-leave-to   { opacity: 0; max-height: 0; }
.form-expand-enter-to,
.form-expand-leave-from { max-height: 400px; }
</style>
