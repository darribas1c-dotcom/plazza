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
      <RouterLink to="/" class="logo">
        <span class="logo-mark">P</span>
        <span class="logo-text">lazza</span>
      </RouterLink>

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
          <RouterLink to="/register" class="nav-register-btn">{{ t('nav.register') }}</RouterLink>
        </template>
      </div>

      <div class="navbar-actions">
        <button class="icon-btn" :title="ui.dark ? 'Tema claro' : 'Tema oscuro'" @click="ui.toggleTheme">
          <svg v-if="ui.dark" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="5"/>
            <line x1="12" y1="1" x2="12" y2="3"/>
            <line x1="12" y1="21" x2="12" y2="23"/>
            <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"/>
            <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"/>
            <line x1="1" y1="12" x2="3" y2="12"/>
            <line x1="21" y1="12" x2="23" y2="12"/>
            <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"/>
            <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"/>
          </svg>
          <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>
          </svg>
        </button>
        <button class="locale-btn" @click="switchLocale">{{ locale === 'es' ? 'EN' : 'ES' }}</button>
        <button class="icon-btn menu-toggle" :class="{ 'is-open': isMenuOpen }" @click="toggleMenu" aria-label="Menu">
          <svg class="icon-hamburger" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <line x1="3" y1="6" x2="21" y2="6"/>
            <line x1="3" y1="12" x2="21" y2="12"/>
            <line x1="3" y1="18" x2="21" y2="18"/>
          </svg>
          <svg class="icon-close" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <line x1="18" y1="6" x2="6" y2="18"/>
            <line x1="6" y1="6" x2="18" y2="18"/>
          </svg>
        </button>
      </div>
    </div>
  </nav>
</template>

<style scoped>
.navbar {
  position: fixed;
  top: 0; left: 0; right: 0;
  background: var(--nav-bg);
  z-index: 100;
  height: 60px;
  border-bottom: 1px solid rgba(255,255,255,0.06);
  box-shadow: 0 1px 0 rgba(255,255,255,0.03), 0 4px 16px rgba(0,0,0,0.15);
}

.navbar-inner {
  display: flex;
  align-items: center;
  gap: 16px;
  height: 100%;
}

/* Logo */
.logo {
  display: flex;
  align-items: center;
  gap: 1px;
  text-decoration: none;
  margin-right: 8px;
  flex-shrink: 0;
}
.logo-mark {
  background: var(--primary);
  color: #fff;
  font-size: 15px;
  font-weight: 900;
  width: 26px;
  height: 26px;
  border-radius: 7px;
  display: flex;
  align-items: center;
  justify-content: center;
  letter-spacing: -0.5px;
}
.logo-text {
  font-size: 18px;
  font-weight: 700;
  color: var(--nav-text);
  letter-spacing: -0.3px;
  margin-left: 5px;
}
.logo:hover .logo-text { color: #fff; }

/* Nav links */
.navbar-links {
  display: flex;
  align-items: center;
  gap: 4px;
  flex: 1;
}
.navbar-links a {
  color: var(--nav-text-muted);
  font-size: 13.5px;
  font-weight: 500;
  text-decoration: none;
  padding: 5px 10px;
  border-radius: var(--r-sm);
  transition: color var(--t), background var(--t);
  white-space: nowrap;
}
.navbar-links a:hover {
  color: var(--nav-text);
  background: rgba(255,255,255,0.07);
}
.navbar-links a.router-link-active {
  color: var(--nav-text);
  background: rgba(255,255,255,0.08);
}
.navbar-links a.router-link-exact-active {
  color: var(--primary);
}

/* Register pill button in nav */
.nav-register-btn {
  background: var(--primary) !important;
  color: #fff !important;
  border-radius: var(--r-sm) !important;
  padding: 5px 14px !important;
  font-weight: 600 !important;
  margin-left: 4px;
}
.nav-register-btn:hover {
  background: var(--primary-hover) !important;
  color: #fff !important;
}

/* Actions area */
.navbar-actions {
  display: flex;
  gap: 4px;
  align-items: center;
  margin-left: auto;
}

/* Icon buttons */
.icon-btn {
  background: transparent;
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: var(--r-sm);
  color: var(--nav-text-muted);
  width: 34px;
  height: 34px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  transition: all var(--t);
  cursor: pointer;
}
.icon-btn svg {
  width: 16px;
  height: 16px;
}
.icon-btn:hover {
  background: rgba(255,255,255,0.1);
  color: var(--nav-text);
  border-color: rgba(255,255,255,0.18);
}

/* Locale button */
.locale-btn {
  background: transparent;
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: var(--r-sm);
  color: var(--nav-text-muted);
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.04em;
  padding: 0 10px;
  height: 34px;
  transition: all var(--t);
}
.locale-btn:hover {
  background: rgba(255,255,255,0.1);
  color: var(--nav-text);
  border-color: rgba(255,255,255,0.18);
}

/* Logout button */
.nav-logout-btn {
  background: transparent !important;
  border: 1px solid rgba(255,255,255,0.12) !important;
  color: var(--nav-text-muted) !important;
  font-size: 13.5px !important;
  font-weight: 500 !important;
  border-radius: var(--r-sm) !important;
  padding: 5px 12px !important;
  transition: all var(--t) !important;
}
.nav-logout-btn:hover {
  background: rgba(255,255,255,0.08) !important;
  color: var(--nav-text) !important;
  border-color: rgba(255,255,255,0.2) !important;
}

/* Hamburger icons (toggle) */
.menu-toggle {
  display: none;
}
.icon-close { display: none; }
.menu-toggle.is-open .icon-hamburger { display: none; }
.menu-toggle.is-open .icon-close { display: block; }

/* ── Responsive ─────────────────────────────────── */
@media (max-width: 768px) {
  .menu-toggle {
    display: flex;
  }

  .navbar-links {
    position: absolute;
    top: 60px;
    left: 0;
    right: 0;
    flex-direction: column;
    background: var(--nav-bg);
    padding: 0 16px;
    gap: 0;
    max-height: 0;
    overflow: hidden;
    transition: max-height 0.3s ease, opacity 0.3s ease, padding 0.3s ease;
    opacity: 0;
    align-items: stretch;
    border-bottom: 1px solid rgba(255,255,255,0.06);
    box-shadow: 0 8px 24px rgba(0,0,0,0.25);
  }

  .navbar-links.is-open {
    max-height: 520px;
    opacity: 1;
    padding: 12px 16px 16px;
  }

  .navbar-links a,
  .nav-logout-btn,
  .nav-register-btn {
    padding: 12px 14px !important;
    width: 100% !important;
    text-align: left !important;
    border-radius: var(--r) !important;
    font-size: 14.5px !important;
    background: transparent !important;
    border: none !important;
    border-bottom: 1px solid rgba(255,255,255,0.05) !important;
    margin-left: 0 !important;
  }

  .navbar-links a:last-child,
  .nav-logout-btn {
    border-bottom: none !important;
  }

  .navbar-links a.router-link-exact-active {
    color: var(--primary);
    background: rgba(228,121,17,0.08) !important;
  }

  .nav-register-btn {
    color: var(--primary) !important;
    font-weight: 600 !important;
  }
}
</style>
