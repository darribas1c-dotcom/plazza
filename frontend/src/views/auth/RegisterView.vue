<template>
  <div class="auth-wrapper">
    <div class="auth-card">
      <div class="auth-brand">
        <RouterLink to="/" class="brand-link">
          <span class="brand-mark">P</span>
          <span class="brand-name">lazza</span>
        </RouterLink>
      </div>

      <div class="auth-header">
        <h1 class="auth-title">{{ t('auth.registerTitle') }}</h1>
        <p class="auth-sub">{{ t('auth.hasAccount') }} <RouterLink to="/login">{{ t('auth.loginBtn') }}</RouterLink></p>
      </div>

      <form class="auth-form" @submit.prevent="handleSubmit" novalidate>
        <div class="field-group">
          <label class="field-label" for="email">{{ t('auth.email') }}</label>
          <input
            id="email"
            v-model="email"
            type="email"
            class="field-input"
            :placeholder="t('auth.email')"
            autocomplete="email"
            required
          />
        </div>

        <div class="field-group">
          <label class="field-label" for="password">{{ t('auth.password') }}</label>
          <input
            id="password"
            v-model="password"
            type="password"
            class="field-input"
            :placeholder="t('auth.password')"
            autocomplete="new-password"
            required
          />
        </div>

        <div class="field-group">
          <label class="field-label" for="role">{{ t('auth.role') }}</label>
          <div class="select-wrapper">
            <select id="role" v-model="role" class="field-input field-select">
              <option :value="0">{{ t('auth.roleBuyer') }}</option>
              <option :value="1">{{ t('auth.roleVendor') }}</option>
            </select>
            <svg class="select-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <polyline points="6 9 12 15 18 9"/>
            </svg>
          </div>
        </div>

        <transition name="fade-slide">
          <div v-if="errorMsg" class="error-alert">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/>
            </svg>
            <span>{{ errorMsg }}</span>
          </div>
        </transition>

        <button type="submit" class="submit-btn" :disabled="loading">
          <span v-if="loading" class="btn-spinner"></span>
          <span>{{ loading ? '…' : t('auth.signUp') }}</span>
        </button>
      </form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '@/stores/auth'

const { t } = useI18n()
const router = useRouter()
const auth = useAuthStore()

const email = ref('')
const password = ref('')
const role = ref<0 | 1>(0)
const loading = ref(false)
const errorMsg = ref('')

async function handleSubmit() {
  errorMsg.value = ''
  loading.value = true
  try {
    await auth.register(email.value, password.value, role.value)
    router.push('/login')
  } catch (err: any) {
    errorMsg.value =
      err?.response?.data?.error ||
      err?.message ||
      t('common.error')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.auth-wrapper {
  min-height: calc(100vh - 60px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem 1rem;
  background: var(--bg);
}

.auth-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--r-xl);
  box-shadow: var(--shadow-lg);
  padding: 2.5rem 2.25rem;
  width: 100%;
  max-width: 400px;
}

.auth-brand {
  display: flex;
  justify-content: center;
  margin-bottom: 2rem;
}
.brand-link {
  display: flex;
  align-items: center;
  text-decoration: none;
}
.brand-mark {
  background: var(--primary);
  color: #fff;
  font-size: 16px;
  font-weight: 900;
  width: 30px;
  height: 30px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.brand-name {
  font-size: 1.5rem;
  font-weight: 700;
  color: var(--text);
  letter-spacing: -0.5px;
  margin-left: 4px;
}

.auth-header {
  margin-bottom: 1.75rem;
  text-align: center;
}
.auth-title {
  font-size: 1.35rem;
  font-weight: 700;
  color: var(--text);
  margin: 0 0 0.4rem;
  letter-spacing: -0.02em;
}
.auth-sub {
  font-size: 0.875rem;
  color: var(--text-muted);
  margin: 0;
}
.auth-sub a {
  color: var(--primary);
  font-weight: 600;
}

.auth-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.field-group {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}
.field-label {
  font-size: 0.82rem;
  font-weight: 600;
  color: var(--text-secondary);
  letter-spacing: 0.01em;
}
.field-input {
  background: var(--bg-secondary);
  border: 1.5px solid var(--border);
  border-radius: var(--r);
  color: var(--text);
  font-size: 0.95rem;
  padding: 0.7rem 0.95rem;
  transition: border-color 0.2s, box-shadow 0.2s;
  width: 100%;
  box-sizing: border-box;
}
.field-input:focus {
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(228,121,17,0.12);
  outline: none;
}
.field-input::placeholder { color: var(--text-light); }

.select-wrapper {
  position: relative;
}
.field-select {
  appearance: none;
  -webkit-appearance: none;
  cursor: pointer;
  padding-right: 2.5rem;
}
.select-chevron {
  position: absolute;
  right: 12px;
  top: 50%;
  transform: translateY(-50%);
  width: 16px;
  height: 16px;
  color: var(--text-muted);
  pointer-events: none;
}

.error-alert {
  display: flex;
  align-items: center;
  gap: 8px;
  background: var(--error-bg);
  border: 1px solid var(--error-border);
  border-radius: var(--r);
  color: var(--error-text);
  font-size: 0.85rem;
  padding: 0.65rem 0.9rem;
}
.error-alert svg {
  width: 16px;
  height: 16px;
  flex-shrink: 0;
}

.submit-btn {
  margin-top: 0.25rem;
  padding: 0.8rem;
  font-size: 0.95rem;
  font-weight: 700;
  border-radius: var(--r);
  background: var(--primary);
  color: #fff;
  border: none;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  cursor: pointer;
  transition: background 0.2s, transform 0.15s, box-shadow 0.2s;
  box-shadow: var(--shadow-primary);
  letter-spacing: 0.01em;
}
.submit-btn:hover:not(:disabled) {
  background: var(--primary-hover);
  transform: translateY(-1px);
  box-shadow: var(--shadow-primary-lg);
}
.submit-btn:active:not(:disabled) { transform: translateY(0); }
.submit-btn:disabled { opacity: 0.65; cursor: not-allowed; box-shadow: none; transform: none; }

.btn-spinner {
  display: inline-block;
  width: 15px;
  height: 15px;
  border: 2px solid rgba(255,255,255,0.35);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

.fade-slide-enter-active, .fade-slide-leave-active {
  transition: opacity 0.22s ease, transform 0.22s ease;
}
.fade-slide-enter-from, .fade-slide-leave-to {
  opacity: 0;
  transform: translateY(-5px);
}
</style>
