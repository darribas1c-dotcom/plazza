<template>
  <div class="orders-page">
    <div class="container">

      <!-- Page Header -->
      <div class="page-header">
        <h1 class="page-title">{{ t('orders.title') }}</h1>
      </div>

      <!-- Loading State -->
      <div v-if="loading" class="orders-skeleton">
        <div v-for="i in 3" :key="i" class="skeleton-card">
          <div class="skeleton-card-header">
            <div class="skeleton sk-line w40"></div>
            <div class="skeleton sk-badge"></div>
          </div>
          <div class="skeleton-card-body">
            <div class="skeleton sk-line w70"></div>
            <div class="skeleton sk-line w50"></div>
          </div>
          <div class="skeleton-card-footer">
            <div class="skeleton sk-btn"></div>
            <div class="skeleton sk-btn"></div>
          </div>
        </div>
      </div>

      <!-- Error State -->
      <div v-else-if="error" class="state-center">
        <div class="state-card">
          <span class="state-icon">⚠️</span>
          <p class="state-msg">{{ error }}</p>
          <button class="btn-primary" @click="fetchOrders">{{ t('common.retry') }}</button>
        </div>
      </div>

      <!-- Empty State -->
      <div v-else-if="!orders.length" class="state-center">
        <div class="state-card">
          <div class="empty-illustration">
            <svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
              <circle cx="60" cy="60" r="55" fill="var(--bg-secondary)" />
              <rect x="32" y="40" width="56" height="44" rx="4" fill="none" stroke="var(--border)" stroke-width="2.5"/>
              <path d="M44 40V34a16 16 0 0132 0v6" stroke="var(--border)" stroke-width="2.5" stroke-linecap="round"/>
              <path d="M48 62h8M64 62h8M48 72h24" stroke="var(--text-muted)" stroke-width="2" stroke-linecap="round" opacity="0.5"/>
            </svg>
          </div>
          <h2 class="state-title">{{ t('orders.empty') }}</h2>
          <p class="state-sub">{{ t('orders.emptySub') }}</p>
          <router-link to="/cart" class="btn-primary state-cta">{{ t('orders.goToCart') }}</router-link>
        </div>
      </div>

      <!-- Orders list -->
      <TransitionGroup v-else name="order-fade" tag="div" class="orders-list">
        <article
          v-for="card in displayCards"
          :key="card.key"
          class="order-card"
        >
          <!-- Left accent bar coloured by status -->
          <div class="status-accent" :style="{ background: statusColor(card.display_status) }"></div>

          <!-- ── Header ── -->
          <div class="card-header">
            <div class="order-meta">
              <h3 class="order-id">
                {{ t('orders.orderHash') }}{{ card.order_id }}
                <span v-if="card.is_sub" class="sub-label">
                  · {{ t('orders.shipmentOf', { index: card.vendor_index, count: card.vendor_count }) }}
                </span>
              </h3>
              <time class="order-date">{{ formatDate(card.created_at) }}</time>
            </div>
            <div class="header-right">
              <span class="status-badge" :style="statusBadgeStyle(card.display_status)">
                {{ statusLabel(card.display_status) }}
              </span>
              <span class="order-total">{{ formatPrice(card.total_price) }}</span>
            </div>
          </div>

          <!-- ── Body ── -->
          <div class="card-body">
            <!-- Address -->
            <div v-if="card.address" class="detail-row">
              <span class="detail-icon">📍</span>
              <span class="detail-text">{{ card.address }}</span>
            </div>

            <!-- Items expandable -->
            <div v-if="card.items?.length" class="items-section">
              <button
                class="expand-btn"
                :aria-expanded="expandedCards.has(card.key)"
                @click="toggleExpand(card.key)"
              >
                <span class="detail-icon">🛍️</span>
                <span v-if="expandedCards.has(card.key)">{{ t('orders.hideItems') }}</span>
                <span v-else>{{ t('orders.showItems', { count: card.items.length }) }}</span>
                <svg
                  class="chevron"
                  :class="{ rotated: expandedCards.has(card.key) }"
                  viewBox="0 0 24 24" fill="none"
                  stroke="currentColor" stroke-width="2"
                  stroke-linecap="round" stroke-linejoin="round"
                >
                  <polyline points="6 9 12 15 18 9"/>
                </svg>
              </button>

              <Transition name="expand">
                <ul v-show="expandedCards.has(card.key)" class="items-list">
                  <li
                    v-for="(item, idx) in card.items"
                    :key="idx"
                    class="order-item"
                  >
                    <span class="item-dot"></span>
                    <span class="item-name">{{ t('orders.productRef', { id: item.product_id }) }}</span>
                    <span class="item-qty">— x {{ item.quantity }}</span>
                    <span class="item-price">— {{ formatPrice(getItemPrice(item)) }} {{ t('orders.unitPrice') }}</span>
                  </li>
                </ul>
              </Transition>
            </div>
          </div>

          <!-- ── Stepper ── -->
          <div class="stepper-wrap">
            <div v-if="card.order_status === 'failed'" class="stepper-cancelled">
              {{ t('orders.cancelled') }}
            </div>
            <div v-else class="stepper">
              <div class="step" :class="{ 'step-active': getStepIndex(card.display_status) === 1, 'step-completed': getStepIndex(card.display_status) > 1 }">
                <div class="step-circle">1</div>
                <div class="step-label">{{ t('orders.stepPending') }}</div>
              </div>
              <div class="step-line" :class="{ 'line-completed': getStepIndex(card.display_status) >= 2 }"></div>
              <div class="step" :class="{ 'step-active': getStepIndex(card.display_status) === 2, 'step-completed': getStepIndex(card.display_status) > 2 }">
                <div class="step-circle">2</div>
                <div class="step-label">{{ t('orders.stepPaid') }}</div>
              </div>
              <div class="step-line" :class="{ 'line-completed': getStepIndex(card.display_status) >= 3 }"></div>
              <div class="step" :class="{ 'step-active': getStepIndex(card.display_status) === 3, 'step-completed': getStepIndex(card.display_status) > 3 }">
                <div class="step-circle">3</div>
                <div class="step-label">{{ t('orders.stepShipped') }}</div>
              </div>
              <div class="step-line" :class="{ 'line-completed': getStepIndex(card.display_status) >= 4 }"></div>
              <div class="step" :class="{ 'step-active': getStepIndex(card.display_status) === 4, 'step-completed': getStepIndex(card.display_status) > 4 }">
                <div class="step-circle">4</div>
                <div class="step-label">{{ t('orders.stepDelivered') }}</div>
              </div>
            </div>
          </div>

          <!-- ── Footer ── -->
          <div class="card-footer">
            <!-- Action buttons (only when pending) -->
            <div class="action-group">
              <button
                v-if="card.show_actions"
                class="action-btn pay-btn btn-primary"
                :disabled="actioningId === card.order_id"
                @click="payOrder(card.order_id)"
              >
                <span v-if="actioningId === card.order_id && lastAction === 'pay'" class="spinner-sm"></span>
                <template v-else>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="1" y="4" width="22" height="16" rx="2" ry="2"/>
                    <line x1="1" y1="10" x2="23" y2="10"/>
                  </svg>
                </template>
                {{ t('orders.pay') }}
              </button>

              <button
                v-if="card.show_actions"
                class="action-btn cancel-btn btn-secondary"
                :disabled="actioningId === card.order_id"
                @click="cancelOrder(card.order_id)"
              >
                <span v-if="actioningId === card.order_id && lastAction === 'cancel'" class="spinner-sm spinner-dark"></span>
                <template v-else>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"/>
                    <line x1="15" y1="9" x2="9" y2="15"/>
                    <line x1="9" y1="9" x2="15" y2="15"/>
                  </svg>
                </template>
                {{ t('orders.cancel') }}
              </button>

              <!-- Return button -->
              <button
                v-if="card.show_return_btn"
                class="action-btn return-btn btn-secondary"
                @click="goToReturn(card.order_id)"
              >
                ↩ {{ t('orders.requestReturn') }}
              </button>
            </div>

            <!-- Status note for non-pending orders -->
            <div v-if="!card.show_actions" class="status-note">
              <span v-if="card.display_status === 'paid'" class="note paid-note">✅ {{ t('orders.notePaid') }}</span>
              <span v-else-if="card.order_status === 'failed'" class="note cancelled-note">❌ {{ t('orders.noteCancelled') }}</span>
              <span v-else-if="card.display_status === 'shipped'" class="note shipped-note">🚚 {{ t('orders.statusShipped') }}</span>
              <span v-else-if="card.display_status === 'delivered'" class="note delivered-note">✅ {{ t('orders.statusDelivered') }}</span>
              <!-- Return status badge -->
              <span v-if="card.has_return" class="note return-note">
                📦 {{ t(`orders.return${card.return_status ? card.return_status.charAt(0).toUpperCase() + card.return_status.slice(1) : 'Pending'}`) }}
              </span>
            </div>
          </div>
        </article>
      </TransitionGroup>

    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import { ordersApi } from '@/api/orders'

const { t } = useI18n()
const router = useRouter()

// ── Types ─────────────────────────────────────────────────────────────────────
interface OrderItem {
  id?: number
  quantity: number
  unit_price?: number | string
  price?: number
  product_id: number
}

interface VendorGroup {
  vendor_id: number
  status: string
  items: OrderItem[]
}

interface Order {
  id: number
  status: string
  total_price: number | string
  created_at: string
  address?: string
  has_return?: boolean
  return_status?: string
  items?: OrderItem[]
  vendor_groups?: VendorGroup[]
}

interface DisplayCard {
  key: string
  order_id: number
  order_status: string
  display_status: string
  total_price: number | string
  created_at: string
  address?: string
  has_return: boolean
  return_status?: string
  items: OrderItem[]
  is_sub: boolean
  vendor_index?: number
  vendor_count?: number
  show_actions: boolean
  show_return_btn: boolean
}

// ── State ─────────────────────────────────────────────────────────────────────
const orders         = ref<Order[]>([])
const loading        = ref(false)
const error          = ref('')
const expandedCards  = ref<Set<string>>(new Set())
const actioningId    = ref<number | null>(null)
const lastAction     = ref<'pay' | 'cancel' | null>(null)

// ── Computed: flatten vendor groups into display cards ────────────────────────
const displayCards = computed((): DisplayCard[] =>
  orders.value.flatMap(order => {
    const canReturn = !order.has_return &&
      (order.status === 'paid' || order.status === 'shipped' || order.status === 'delivered')

    if (order.vendor_groups && order.vendor_groups.length > 0) {
      const count = order.vendor_groups.length
      return order.vendor_groups.map((vg, idx) => {
        const subTotal = vg.items.reduce(
          (s, i) => s + Number(i.unit_price ?? i.price ?? 0) * i.quantity, 0
        )
        return {
          key: `${order.id}-${idx}`,
          order_id: order.id,
          order_status: order.status,
          display_status: vg.status,
          total_price: count > 1 ? subTotal : order.total_price,
          created_at: order.created_at,
          address: order.address,
          has_return: order.has_return ?? false,
          return_status: order.return_status,
          items: vg.items,
          is_sub: count > 1,
          vendor_index: count > 1 ? idx + 1 : undefined,
          vendor_count: count > 1 ? count : undefined,
          show_actions: false,
          show_return_btn: canReturn && idx === 0,
        }
      })
    }

    return [{
      key: `${order.id}-0`,
      order_id: order.id,
      order_status: order.status,
      display_status: order.status,
      total_price: order.total_price,
      created_at: order.created_at,
      address: order.address,
      has_return: order.has_return ?? false,
      return_status: order.return_status,
      items: order.items ?? [],
      is_sub: false,
      show_actions: order.status === 'pending',
      show_return_btn: canReturn,
    }]
  })
)

// ── Helpers ───────────────────────────────────────────────────────────────────
function getItemPrice(item: OrderItem): number {
  return Number(item.unit_price ?? item.price ?? 0)
}

function formatPrice(val: number | string): string {
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(Number(val) || 0)
}

function formatDate(dateStr: string): string {
  if (!dateStr) return ''
  return new Intl.DateTimeFormat('es-ES', {
    day: '2-digit', month: 'long', year: 'numeric',
    hour: '2-digit', minute: '2-digit',
  }).format(new Date(dateStr))
}

function statusLabel(status: string): string {
  const map: Record<string, string> = {
    pending:   t('orders.statusPending'),
    paid:      t('orders.statusPaid'),
    failed:    t('orders.statusCancelled'),
    shipped:   t('orders.statusShipped'),
    delivered: t('orders.statusDelivered'),
  }
  return map[status] ?? status
}

function statusColor(status: string): string {
  const map: Record<string, string> = {
    pending:   'var(--primary)',
    paid:      '#2e7d32',
    failed:    '#757575',
    shipped:   '#1565c0',
    delivered: '#2e7d32',
  }
  return map[status] ?? '#1565c0'
}

function statusBadgeStyle(status: string): Record<string, string> {
  const bg: Record<string, string> = {
    pending:   'rgba(228,121,17,0.12)',
    paid:      'rgba(46,125,50,0.12)',
    failed:    'rgba(117,117,117,0.12)',
    shipped:   'rgba(21,101,192,0.12)',
    delivered: 'rgba(46,125,50,0.12)',
  }
  return {
    background: bg[status] ?? 'rgba(21,101,192,0.12)',
    color: statusColor(status),
  }
}

function toggleExpand(key: string) {
  const next = new Set(expandedCards.value)
  next.has(key) ? next.delete(key) : next.add(key)
  expandedCards.value = next
}

function getStepIndex(status: string): number {
  if (status === 'pending') return 1
  if (status === 'paid') return 2
  if (status === 'shipped') return 3
  if (status === 'delivered') return 4
  return 0
}

// ── API ───────────────────────────────────────────────────────────────────────
function normalizeOrders(data: unknown): Order[] {
  if (Array.isArray(data)) return data as Order[]
  const d = data as Record<string, unknown>
  if (Array.isArray(d?.data))   return d.data as Order[]
  if (Array.isArray(d?.orders)) return d.orders as Order[]
  return []
}

async function fetchOrders() {
  loading.value = true
  error.value = ''
  try {
    const res = await ordersApi.getAll()
    orders.value = normalizeOrders(res.data)
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string } } }
    error.value = err?.response?.data?.error ?? t('common.error')
  } finally {
    loading.value = false
  }
}

async function payOrder(id: number) {
  actioningId.value = id
  lastAction.value  = 'pay'
  try {
    await ordersApi.pay(id)
    await fetchOrders()
  } catch {
    // silently fail — user can retry
  } finally {
    actioningId.value = null
    lastAction.value  = null
  }
}

async function cancelOrder(id: number) {
  actioningId.value = id
  lastAction.value  = 'cancel'
  try {
    await ordersApi.cancel(id)
    await fetchOrders()
  } catch {
    // silently fail — user can retry
  } finally {
    actioningId.value = null
    lastAction.value  = null
  }
}

function goToReturn(orderId: number) {
  router.push({ name: 'returns', query: { orderId } })
}

onMounted(fetchOrders)
</script>

<style scoped>
/* ── Layout ───────────────────────────────────────────────────── */
.orders-page {
  min-height: 100vh;
  background: var(--bg);
  padding: 32px 0 72px;
}

.page-header { margin-bottom: 28px; }

.page-title {
  font-size: 1.7rem;
  font-weight: 800;
  color: var(--text);
  margin: 0;
  letter-spacing: -0.03em;
  line-height: 1.2;
}

/* ── State containers ────────────────────────────────────────────────────── */
.state-center {
  display: flex;
  justify-content: center;
  padding: 56px 16px;
}

.state-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-xl);
  padding: 56px 40px;
  text-align: center;
  max-width: 420px;
  width: 100%;
  box-shadow: var(--shadow-sm);
}

.state-icon { font-size: 2.5rem; display: block; margin-bottom: 12px; }
.state-msg  { color: var(--text-muted); margin-bottom: 20px; }

.empty-illustration svg {
  width: 120px;
  height: 120px;
  margin-bottom: 20px;
}

.state-title {
  font-size: 1.4rem;
  font-weight: 600;
  color: var(--text);
  margin: 0 0 8px;
}

.state-sub {
  color: var(--text-muted);
  font-size: 0.95rem;
  margin: 0 0 24px;
}

.state-cta {
  display: inline-block;
  padding: 12px 28px;
  border-radius: 8px;
  font-size: 0.95rem;
  font-weight: 600;
  transition: background 0.2s, transform 0.15s;
}

.state-cta:hover { transform: translateY(-2px); }

/* ── Orders list ─────────────────────────────────────────────────────────── */
.orders-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* ── Order card ───────────────────────────────────────────────── */
.order-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  position: relative;
  transition: box-shadow 0.25s ease, transform 0.2s ease;
  box-shadow: var(--shadow-sm);
}
.order-card:hover {
  box-shadow: var(--shadow-md);
  transform: translateY(-2px);
}

/* Coloured left accent bar */
.status-accent {
  position: absolute;
  left: 0; top: 0; bottom: 0;
  width: 3px;
}

/* ── Card header ────────────────────────────────────────────────────────── */
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  padding: 20px 24px 14px 28px;
  border-bottom: 1px solid var(--border);
  gap: 12px;
  flex-wrap: wrap;
}

.order-meta { display: flex; flex-direction: column; gap: 4px; }

.order-id {
  font-size: 0.95rem;
  font-weight: 700;
  color: var(--text);
  margin: 0;
  letter-spacing: -0.01em;
}

.order-date {
  font-size: 0.78rem;
  color: var(--text-light);
  font-weight: 400;
}

.header-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 6px;
}

.status-badge {
  padding: 3px 10px;
  border-radius: var(--r-full);
  font-size: 0.7rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

.order-total {
  font-size: 1.15rem;
  font-weight: 800;
  color: var(--text);
  letter-spacing: -0.02em;
}

/* ── Card body ───────────────────────────────────────────────────────────── */
.card-body {
  padding: 16px 24px 16px 28px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.detail-row {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  font-size: 0.88rem;
  color: var(--text-muted);
}

.detail-icon { flex-shrink: 0; font-size: 1rem; line-height: 1.3; }
.detail-text { flex: 1; }

/* Items expandable */
.items-section { display: flex; flex-direction: column; }

.expand-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: none;
  border: none;
  padding: 6px 8px;
  margin: -6px -8px;
  border-radius: 6px;
  color: var(--text-muted);
  font-size: 0.88rem;
  cursor: pointer;
  transition: color 0.2s, background 0.2s;
  width: fit-content;
}

.expand-btn:hover {
  color: var(--primary);
  background: rgba(228, 121, 17, 0.06);
}

.chevron {
  width: 16px;
  height: 16px;
  transition: transform 0.25s ease;
  margin-left: 2px;
}
.chevron.rotated { transform: rotate(180deg); }

.items-list {
  list-style: none;
  padding: 12px 14px;
  margin: 10px 0 0;
  background: var(--bg);
  border-radius: var(--r);
  border: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.order-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 0.85rem;
  color: var(--text);
}

.item-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--primary);
  flex-shrink: 0;
}

.item-name { flex: 1; }
.item-qty  { font-size: 0.78rem; color: var(--text-muted); font-weight: 600; }
.item-price { font-size: 0.82rem; color: var(--text-muted); min-width: 60px; text-align: right; }

/* ── Card footer ─────────────────────────────────────────────────────────── */
.card-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 24px 18px 28px;
  border-top: 1px solid var(--border);
  gap: 12px;
  flex-wrap: wrap;
}

.action-group { display: flex; gap: 10px; flex-wrap: wrap; }

.action-btn {
  display: flex;
  align-items: center;
  gap: 7px;
  padding: 9px 18px;
  border-radius: 7px;
  font-size: 0.88rem;
  font-weight: 600;
  transition: background 0.2s, transform 0.15s, box-shadow 0.2s;
  cursor: pointer;
}

.action-btn svg { width: 15px; height: 15px; flex-shrink: 0; }

.pay-btn { box-shadow: 0 3px 10px rgba(228, 121, 17, 0.3); }
.pay-btn:hover:not(:disabled) {
  transform: translateY(-1px);
  box-shadow: 0 5px 16px rgba(228, 121, 17, 0.4);
}

.cancel-btn:hover:not(:disabled) {
  border-color: #d93025;
  color: #d93025;
}

.action-btn:disabled {
  opacity: 0.55;
  cursor: not-allowed;
  transform: none !important;
}

/* Status notes */
.status-note { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.note { font-size: 0.82rem; font-weight: 600; }
.paid-note      { color: #2e7d32; }
.cancelled-note { color: #757575; }
.shipped-note   { color: #1565c0; }
.delivered-note { color: #2e7d32; }
.other-note     { color: var(--text-muted); }
.return-note    { color: var(--primary); }

/* Sub-order label */
.sub-label {
  font-size: 0.75rem;
  font-weight: 500;
  color: var(--text-muted);
  margin-left: 4px;
}

/* Return button */
.return-btn {
  font-size: 0.82rem;
  padding: 8px 14px;
}
.return-btn:hover:not(:disabled) {
  border-color: var(--primary);
  color: var(--primary);
}

/* ── Stepper ──────────────────────────────────────────────────── */
.stepper-wrap {
  padding: 14px 24px 8px 28px;
}
.stepper-cancelled {
  background: var(--error-bg);
  color: var(--error-text);
  border: 1px solid var(--error-border);
  padding: 8px 16px;
  border-radius: var(--r);
  text-align: center;
  font-weight: 600;
  font-size: 0.85rem;
}
.stepper {
  display: flex;
  align-items: flex-start;
  max-width: 480px;
}
.step {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 5px;
  opacity: 0.4;
  width: 68px;
  transition: opacity 0.3s;
}
.step-active, .step-completed { opacity: 1; }
.step-circle {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: var(--bg);
  border: 2px solid var(--border);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.7rem;
  font-weight: 700;
  color: var(--text-light);
  transition: all 0.25s;
}
.step-active .step-circle {
  border-color: var(--primary);
  color: var(--primary);
  background: var(--primary-light);
}
.step-completed .step-circle {
  background: var(--primary);
  border-color: var(--primary);
  color: #fff;
}
.step-label {
  font-size: 0.67rem;
  font-weight: 600;
  color: var(--text-light);
  text-align: center;
  line-height: 1.2;
}
.step-active .step-label, .step-completed .step-label { color: var(--text-secondary); }
.step-line {
  flex: 1;
  height: 2px;
  background: var(--border);
  margin-top: 10px;
  transition: background 0.3s;
}
.step-line.line-completed { background: var(--primary); }

/* ── Spinner ─────────────────────────────────────────────────────────────── */
.spinner-sm {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255, 255, 255, 0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
  flex-shrink: 0;
}

.spinner-dark {
  border-color: rgba(0, 0, 0, 0.2);
  border-top-color: var(--text);
}

@keyframes spin { to { transform: rotate(360deg); } }

/* ── Skeleton ─────────────────────────────────────────────────── */
.orders-skeleton {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.skeleton {
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--surface) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.6s infinite;
  border-radius: var(--r-sm);
}

@keyframes shimmer { from { background-position: 200% 0; } to { background-position: -200% 0; } }

.skeleton-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  box-shadow: var(--shadow-sm);
}

.skeleton-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px 24px;
  border-bottom: 1px solid var(--border);
}

.skeleton-card-body {
  padding: 20px 24px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.skeleton-card-footer {
  padding: 14px 24px;
  border-top: 1px solid var(--border);
  display: flex;
  gap: 10px;
}

.sk-line  { height: 14px; }
.sk-badge { width: 80px; height: 24px; border-radius: 999px; }
.sk-btn   { width: 90px; height: 36px; border-radius: 7px; }
.w40 { width: 40%; }
.w50 { width: 50%; }
.w70 { width: 70%; }

/* ── Transitions ─────────────────────────────────────────────────────────── */
.order-fade-enter-active,
.order-fade-leave-active { transition: all 0.35s ease; }
.order-fade-enter-from   { opacity: 0; transform: translateY(16px); }
.order-fade-leave-to     { opacity: 0; transform: translateX(20px); }

.expand-enter-active,
.expand-leave-active {
  transition: all 0.3s ease;
  overflow: hidden;
}
.expand-enter-from,
.expand-leave-to  { opacity: 0; max-height: 0; margin-top: 0; }
.expand-enter-to,
.expand-leave-from { max-height: 400px; opacity: 1; }
</style>
