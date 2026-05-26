<template>
  <div class="auth-wrapper">
    <div class="auth-card">
      <!-- Logo / Brand -->
      <div class="brand">
        <span class="brand-logo">🛒</span>
        <h1 class="brand-name">Plazza</h1>
      </div>

      <h2 class="card-title">{{ t('auth.registerTitle') }}</h2>

      <form class="auth-form" @submit.prevent="handleSubmit" novalidate>
        <!-- Email -->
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

        <!-- Password -->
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

        <!-- Role -->
        <div class="field-group">
          <label class="field-label" for="role">{{ t('auth.role') }}</label>
          <div class="select-wrapper">
            <select id="role" v-model="role" class="field-input field-select">
              <option :value="0">🛍️ Comprador / Buyer</option>
              <option :value="1">🏪 Vendedor / Vendor</option>
            </select>
            <span class="select-arrow">▾</span>
          </div>
        </div>

        <!-- Error Message -->
        <transition name="fade-slide">
          <div v-if="errorMsg" class="error-box">
            <span class="error-icon">⚠️</span>
            <span>{{ errorMsg }}</span>
          </div>
        </transition>

        <!-- Submit Button -->
        <button
          type="submit"
          class="btn-primary submit-btn"
          :disabled="loading"
        >
          <span v-if="loading" class="spinner" />
          <span>{{ loading ? '...' : t('auth.registerBtn') }}</span>
        </button>
      </form>

      <!-- Footer Link -->
      <p class="footer-link">
        {{ t('auth.hasAccount') }}
        <router-link to="/login" class="link">{{ t('auth.loginBtn') }}</router-link>
      </p>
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
  min-height: calc(100vh - 80px);
  display: flex;
  align-items: center;
  justify-content: center;
  background: var(--bg);
  padding: 2rem 1rem;
}

.auth-card {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: 12px;
  box-shadow:
    0 4px 6px rgba(0, 0, 0, 0.07),
    0 10px 30px rgba(0, 0, 0, 0.1);
  padding: 2.5rem 2rem;
  width: 100%;
  max-width: 400px;
  transition: box-shadow 0.3s ease;
}

.auth-card:hover {
  box-shadow:
    0 6px 12px rgba(0, 0, 0, 0.1),
    0 14px 40px rgba(0, 0, 0, 0.14);
}

/* Brand */
.brand {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  margin-bottom: 0.5rem;
}

.brand-logo {
  font-size: 2rem;
}

.brand-name {
  font-size: 1.8rem;
  font-weight: 800;
  color: var(--primary);
  letter-spacing: -0.5px;
  margin: 0;
}

.card-title {
  text-align: center;
  font-size: 1.25rem;
  font-weight: 600;
  color: var(--text);
  margin: 0 0 1.75rem;
}

/* Form */
.auth-form {
  display: flex;
  flex-direction: column;
  gap: 1.1rem;
}

.field-group {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.field-label {
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text);
  letter-spacing: 0.3px;
}

.field-input {
  background: var(--bg-secondary);
  border: 1.5px solid var(--border);
  border-radius: 8px;
  color: var(--text);
  font-size: 0.95rem;
  padding: 0.65rem 0.9rem;
  outline: none;
  transition: border-color 0.25s ease, box-shadow 0.25s ease;
  width: 100%;
  box-sizing: border-box;
}

.field-input::placeholder {
  color: var(--text-muted);
}

.field-input:focus {
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(228, 121, 17, 0.15);
}

/* Select */
.select-wrapper {
  position: relative;
  display: flex;
  align-items: center;
}

.field-select {
  appearance: none;
  -webkit-appearance: none;
  cursor: pointer;
  padding-right: 2.25rem;
}

.select-arrow {
  position: absolute;
  right: 0.9rem;
  color: var(--text-muted);
  font-size: 0.85rem;
  pointer-events: none;
  transition: color 0.2s ease;
}

.select-wrapper:focus-within .select-arrow {
  color: var(--primary);
}

/* Error */
.error-box {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  background: rgba(220, 53, 69, 0.1);
  border: 1px solid rgba(220, 53, 69, 0.35);
  border-radius: 8px;
  color: #dc3545;
  font-size: 0.875rem;
  padding: 0.6rem 0.85rem;
}

.error-icon {
  font-size: 1rem;
  flex-shrink: 0;
}

/* Submit */
.submit-btn {
  margin-top: 0.4rem;
  padding: 0.75rem;
  font-size: 1rem;
  font-weight: 700;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  transition: background 0.2s ease, transform 0.15s ease, box-shadow 0.2s ease;
}

.submit-btn:not(:disabled):hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 14px rgba(228, 121, 17, 0.4);
}

.submit-btn:not(:disabled):active {
  transform: translateY(0);
  box-shadow: none;
}

.submit-btn:disabled {
  opacity: 0.65;
  cursor: not-allowed;
}

/* Spinner */
.spinner {
  display: inline-block;
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255, 255, 255, 0.4);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

/* Footer */
.footer-link {
  text-align: center;
  margin-top: 1.5rem;
  font-size: 0.875rem;
  color: var(--text-muted);
}

.link {
  color: var(--primary);
  font-weight: 600;
  text-decoration: none;
  margin-left: 0.25rem;
  transition: color 0.2s ease;
}

.link:hover {
  color: var(--primary-hover);
  text-decoration: underline;
}

/* Transitions */
.fade-slide-enter-active,
.fade-slide-leave-active {
  transition: opacity 0.25s ease, transform 0.25s ease;
}

.fade-slide-enter-from,
.fade-slide-leave-to {
  opacity: 0;
  transform: translateY(-6px);
}
</style>
