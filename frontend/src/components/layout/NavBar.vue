<script setup lang="ts">
import { useAuthStore } from '@/stores/auth'
import { useUiStore } from '@/stores/ui'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import { ref } from 'vue'

const auth = useAuthStore()
const ui = useUiStore()
const { t, locale } = useI18n()
const router = useRouter()

const isMenuOpen = ref(false)

function toggleMenu() {
  isMenuOpen.value = !isMenuOpen.value
}

function closeMenu() {
  isMenuOpen.value = false
}

async function handleLogout() {
  closeMenu()
  await auth.logout()
  router.push('/login')
}

function switchLocale() {
  const next = locale.value === 'es' ? 'en' : 'es'
  ui.setLocale(next)
  locale.value = next
}

function onNavClick(e: Event) {
  const target = e.target as HTMLElement
  if (target.tagName === 'A' || target.tagName === 'BUTTON') {
    if (!target.classList.contains('menu-toggle') && !target.closest('.navbar-actions')) {
      closeMenu()
    }
  }
}
</script>

<template>
  <nav class="navbar">
    <div class="navbar-inner container">
      <RouterLink to="/" class="logo">plazza</RouterLink>

      <div class="navbar-links" :class="{ 'is-open': isMenuOpen }" @click="onNavClick">
        <RouterLink to="/">{{ t('nav.home') }}</RouterLink>
        <RouterLink to="/faq">FAQ</RouterLink>
        <template v-if="auth.isLoggedIn">
          <RouterLink to="/cart">{{ t('nav.cart') }}</RouterLink>
          <RouterLink to="/orders">{{ t('nav.orders') }}</RouterLink>
          <RouterLink to="/returns">{{ t('nav.returns') }}</RouterLink>
          <RouterLink to="/wishlist">{{ t('nav.wishlist') }}</RouterLink>
          <RouterLink v-if="auth.isVendor || auth.isAdmin" to="/vendor">{{ t('nav.vendor') }}</RouterLink>
          <RouterLink v-if="auth.isAdmin" to="/admin">{{ t('nav.admin') }}</RouterLink>
          <button class="btn-secondary nav-logout-btn" @click="handleLogout">{{ t('nav.logout') }}</button>
        </template>
        <template v-else>
          <RouterLink to="/login">{{ t('nav.login') }}</RouterLink>
          <RouterLink to="/register">{{ t('nav.register') }}</RouterLink>
        </template>
      </div>

      <div class="navbar-actions">
        <button class="btn-secondary" @click="ui.toggleTheme">{{ ui.dark ? '☀️' : '🌙' }}</button>
        <button class="btn-secondary" @click="switchLocale">{{ locale === 'es' ? 'EN' : 'ES' }}</button>
        <button class="btn-secondary menu-toggle" @click="toggleMenu">☰</button>
      </div>
    </div>
  </nav>
</template>

<style scoped>
.navbar {
  position: fixed;
  top: 0; left: 0; right: 0;
  background: var(--nav-bg);
  color: var(--nav-text);
  z-index: 100;
  height: 60px;
}
.navbar-inner {
  display: flex;
  align-items: center;
  gap: 16px;
  height: 100%;
}
.logo {
  font-size: 22px;
  font-weight: 700;
  color: var(--primary);
  margin-right: 16px;
}
.navbar-links {
  display: flex;
  align-items: center;
  gap: 12px;
  flex: 1;
}
.navbar-links a { color: var(--nav-text); font-size: 14px; text-decoration: none; }
.navbar-links a:hover { color: var(--primary); }
.navbar-actions { display: flex; gap: 8px; align-items: center; }

.menu-toggle {
  display: none;
  font-size: 1.1rem;
  padding: 4px 10px;
}

@media (max-width: 768px) {
  .menu-toggle {
    display: inline-flex;
    align-items: center;
    justify-content: center;
  }
  .navbar-links {
    position: absolute;
    top: 60px;
    left: 0;
    right: 0;
    flex-direction: column;
    background: var(--nav-bg);
    padding: 0 24px;
    gap: 0;
    max-height: 0;
    overflow: hidden;
    transition: max-height 0.3s ease, opacity 0.3s ease, padding 0.3s ease;
    opacity: 0;
    align-items: stretch;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  }
  .navbar-links.is-open {
    max-height: 500px;
    opacity: 1;
    padding: 16px 24px;
    border-top: 1px solid var(--border);
  }
  .navbar-links a, .nav-logout-btn {
    padding: 12px 0;
    width: 100%;
    text-align: left;
    border-radius: 0;
    border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
    font-size: 15px;
  }
  .nav-logout-btn {
    background: none;
    border: none;
    border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
    color: var(--nav-text);
  }
  .nav-logout-btn:hover {
    background: var(--bg-secondary);
  }
  .navbar-links a:last-child, .nav-logout-btn:last-child {
    border-bottom: none;
  }
}
</style>
