<template>
  <div class="returns-page">
    <div class="container">

      <div class="page-header">
        <h1 class="page-title">{{ t('returns.title') }}</h1>
        <p class="page-sub">{{ t('returns.subtitle') }}</p>
      </div>

      <!-- New return form -->
      <div class="new-return-card">
        <h2 class="card-title">{{ t('returns.newRequest') }}</h2>

        <div v-if="formSuccess" class="alert-success">✅ {{ t('returns.createSuccess') }}</div>
        <div v-if="formError"   class="alert-error">⚠️ {{ formError }}</div>

        <form @submit.prevent="submitReturn" class="return-form" novalidate>
          <div class="form-group">
            <label>{{ t('returns.orderLabel') }} <span class="req">*</span></label>
            <select v-model="form.order_id" required :class="{ 'input-error': fieldErrors.order_id }">
              <option value="">{{ t('returns.selectOrder') }}</option>
              <option
                v-for="o in eligibleOrders"
                :key="o.id"
                :value="o.id"
              >
                #{{ o.id }} — {{ formatPrice(o.total_price) }} · {{ formatDate(o.created_at) }}
              </option>
            </select>
            <span v-if="fieldErrors.order_id" class="field-error">{{ fieldErrors.order_id }}</span>
          </div>

          <div class="form-group">
            <label>{{ t('returns.reasonLabel') }} <span class="req">*</span></label>
            <select v-model="form.reason" required>
              <option value="defective">{{ t('returns.reasons.defective') }}</option>
              <option value="wrong_item">{{ t('returns.reasons.wrong_item') }}</option>
              <option value="changed_mind">{{ t('returns.reasons.changed_mind') }}</option>
              <option value="damaged">{{ t('returns.reasons.damaged') }}</option>
              <option value="other">{{ t('returns.reasons.other') }}</option>
            </select>
          </div>

          <div class="form-group">
            <label>{{ t('returns.descriptionLabel') }} <span class="req">*</span></label>
            <textarea
              v-model="form.description"
              rows="4"
              :placeholder="t('returns.descriptionPlaceholder')"
              :class="{ 'input-error': fieldErrors.description }"
            ></textarea>
            <span class="char-hint">{{ form.description.length }} / 10 mín.</span>
            <span v-if="fieldErrors.description" class="field-error">{{ fieldErrors.description }}</span>
          </div>

          <button type="submit" class="btn-primary" :disabled="submitting">
            <span v-if="submitting" class="spinner-sm"></span>
            <template v-else>{{ t('returns.submit') }}</template>
          </button>
        </form>
      </div>

      <!-- Existing returns list -->
      <div class="returns-list-section">
        <h2 class="card-title">{{ t('returns.history') }}</h2>

        <div v-if="loadingReturns" class="loading-text">{{ t('common.loading') }}</div>

        <div v-else-if="!returns.length" class="empty-state">
          {{ t('returns.noReturns') }}
        </div>

        <div v-else class="returns-list">
          <div v-for="ret in returns" :key="ret.id" class="return-card">
            <div class="rc-header">
              <div>
                <span class="rc-id">{{ t('returns.returnHash') }}{{ ret.id }}</span>
                <span class="rc-order">{{ t('returns.forOrder') }} #{{ ret.order_id }}</span>
              </div>
              <span class="rc-badge" :class="`rc-badge--${ret.status}`">
                {{ t(`returns.status.${ret.status}`) }}
              </span>
            </div>
            <div class="rc-body">
              <div class="rc-row">
                <span class="rc-lbl">{{ t('returns.reason') }}:</span>
                <span>{{ t(`returns.reasons.${ret.reason}`) }}</span>
              </div>
              <div class="rc-row">
                <span class="rc-lbl">{{ t('returns.description') }}:</span>
                <span>{{ ret.description }}</span>
              </div>
              <div class="rc-row rc-date">
                {{ formatDate(ret.created_at) }}
              </div>
            </div>
          </div>
        </div>
      </div>

    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute } from 'vue-router'
import { returnsApi } from '@/api/returns'
import { ordersApi } from '@/api/orders'

const { t } = useI18n()
const route = useRoute()

interface OrderReturn {
  id: number
  order_id: number
  reason: string
  description: string
  status: string
  created_at: string
}

interface EligibleOrder {
  id: number
  status: string
  total_price: number | string
  created_at: string
  has_return: boolean
}

const returns = ref<OrderReturn[]>([])
const eligibleOrders = ref<EligibleOrder[]>([])
const loadingReturns = ref(false)
const submitting = ref(false)
const formSuccess = ref(false)
const formError = ref('')
const fieldErrors = reactive<Record<string, string>>({})

const form = reactive({
  order_id: '' as number | '',
  reason: 'defective',
  description: '',
})

function formatPrice(val: number | string): string {
  return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(Number(val) || 0)
}

function formatDate(d: string): string {
  if (!d) return ''
  return new Intl.DateTimeFormat('es-ES', { day: '2-digit', month: 'short', year: 'numeric' }).format(new Date(d))
}

function validate(): boolean {
  delete fieldErrors.order_id
  delete fieldErrors.description
  let ok = true
  if (!form.order_id) {
    fieldErrors.order_id = t('returns.errorNoOrder')
    ok = false
  }
  if (form.description.trim().length < 10) {
    fieldErrors.description = t('returns.errorShortDesc')
    ok = false
  }
  return ok
}

async function submitReturn() {
  if (!validate()) return
  submitting.value = true
  formError.value = ''
  formSuccess.value = false
  try {
    const res = await returnsApi.create(form.order_id as number, {
      reason: form.reason,
      description: form.description,
    })
    returns.value.unshift(res.data)
    // Remove the order from eligible list
    eligibleOrders.value = eligibleOrders.value.filter(o => o.id !== form.order_id)
    form.order_id = ''
    form.reason = 'defective'
    form.description = ''
    formSuccess.value = true
    setTimeout(() => { formSuccess.value = false }, 5000)
  } catch (e: unknown) {
    const err = e as { response?: { data?: { error?: string; errors?: string[] } } }
    const d = err.response?.data
    formError.value = d?.error ?? (Array.isArray(d?.errors) ? d!.errors!.join(', ') : t('returns.createError'))
  } finally {
    submitting.value = false
  }
}

async function loadReturns() {
  loadingReturns.value = true
  try {
    const res = await returnsApi.getAll()
    returns.value = Array.isArray(res.data) ? res.data : (res.data?.data ?? [])
  } catch {
    returns.value = []
  } finally {
    loadingReturns.value = false
  }
}

async function loadEligibleOrders() {
  try {
    const res = await ordersApi.getAll()
    const all: EligibleOrder[] = Array.isArray(res.data) ? res.data : (res.data?.data ?? res.data?.orders ?? [])
    eligibleOrders.value = all.filter(o =>
      (o.status === 'paid' || o.status === 'shipped' || o.status === 'delivered') && !o.has_return
    )
    // Pre-select order from query param
    const qId = Number(route.query.orderId)
    if (qId && eligibleOrders.value.find(o => o.id === qId)) {
      form.order_id = qId
    }
  } catch {
    eligibleOrders.value = []
  }
}

onMounted(() => Promise.all([loadReturns(), loadEligibleOrders()]))
</script>

<style scoped>
.returns-page {
  min-height: 100vh;
  background: var(--bg-secondary);
  padding: 32px 0 64px;
}

.page-header { margin-bottom: 28px; }
.page-title {
  font-size: 1.75rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 6px;
}
.page-sub { color: var(--text-muted); font-size: 0.95rem; margin: 0; }

/* ── Cards ── */
.new-return-card,
.returns-list-section {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 28px 32px;
  margin-bottom: 24px;
}

.card-title {
  font-size: 1.15rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 20px;
}

/* ── Form ── */
.return-form { display: flex; flex-direction: column; gap: 18px; max-width: 560px; }

.form-group { display: flex; flex-direction: column; gap: 6px; }
.form-group label { font-size: 0.88rem; font-weight: 600; color: var(--text); }
.form-group select,
.form-group textarea {
  padding: 10px 14px;
  border: 1.5px solid var(--border);
  border-radius: 8px;
  background: var(--bg);
  color: var(--text);
  font-size: 0.92rem;
  transition: border-color 0.2s;
  font-family: inherit;
  resize: vertical;
}
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: var(--primary);
}
.input-error { border-color: #e53e3e !important; }
.field-error { font-size: 0.78rem; color: #e53e3e; }
.char-hint   { font-size: 0.75rem; color: var(--text-muted); }
.req { color: #e53e3e; }

/* ── Alerts ── */
.alert-success, .alert-error {
  border-radius: 8px;
  padding: 0.85rem 1.2rem;
  margin-bottom: 1rem;
  font-size: 0.92rem;
  font-weight: 500;
}
.alert-success { background: #c6f6d5; color: #276749; border: 1px solid #9ae6b4; }
.alert-error   { background: #fed7d7; color: #742a2a; border: 1px solid #fc8181; }
[data-theme='dark'] .alert-success { background: #1c4532; color: #9ae6b4; border-color: #276749; }
[data-theme='dark'] .alert-error   { background: #3b1010; color: #fc8181; border-color: #742a2a; }

/* ── Return history ── */
.returns-list { display: flex; flex-direction: column; gap: 14px; }
.loading-text  { color: var(--text-muted); font-size: 0.9rem; }
.empty-state   { color: var(--text-muted); font-size: 0.9rem; }

.return-card {
  border: 1px solid var(--border);
  border-radius: 10px;
  overflow: hidden;
}

.rc-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 14px 18px;
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  gap: 12px;
  flex-wrap: wrap;
}
.rc-id    { font-weight: 700; font-size: 0.95rem; color: var(--text); }
.rc-order { font-size: 0.82rem; color: var(--text-muted); margin-left: 10px; }

.rc-badge {
  padding: 3px 10px;
  border-radius: 999px;
  font-size: 0.72rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}
.rc-badge--pending  { background: rgba(228,121,17,0.12); color: var(--primary); }
.rc-badge--approved { background: rgba(46,125,50,0.12);  color: #2e7d32; }
.rc-badge--rejected { background: rgba(117,117,117,0.12); color: #757575; }

.rc-body { padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.rc-row  { display: flex; gap: 8px; font-size: 0.88rem; color: var(--text); }
.rc-lbl  { font-weight: 600; color: var(--text-muted); flex-shrink: 0; }
.rc-date { font-size: 0.78rem; color: var(--text-muted); }

/* ── Button ── */
.btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 0.65rem 1.6rem;
  background: var(--primary);
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 0.92rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s, transform 0.15s;
  align-self: flex-start;
}
.btn-primary:hover:not(:disabled) { background: var(--primary-hover); transform: translateY(-1px); }
.btn-primary:disabled { opacity: 0.7; cursor: not-allowed; }

.spinner-sm {
  width: 14px; height: 14px;
  border: 2px solid rgba(255,255,255,0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  display: inline-block;
}
@keyframes spin { to { transform: rotate(360deg); } }
</style>
