import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', name: 'home', component: () => import('@/views/catalog/HomeView.vue') },
    { path: '/product/:id', name: 'product', component: () => import('@/views/catalog/ProductView.vue') },
    { path: '/login', name: 'login', component: () => import('@/views/auth/LoginView.vue'), meta: { guest: true } },
    { path: '/register', name: 'register', component: () => import('@/views/auth/RegisterView.vue'), meta: { guest: true } },
    { path: '/cart', name: 'cart', component: () => import('@/views/cart/CartView.vue'), meta: { auth: true } },
    { path: '/orders', name: 'orders', component: () => import('@/views/orders/OrdersView.vue'), meta: { auth: true } },
    { path: '/returns', name: 'returns', component: () => import('@/views/orders/ReturnsView.vue'), meta: { auth: true } },
    { path: '/wishlist', name: 'wishlist', component: () => import('@/views/wishlist/WishlistView.vue'), meta: { auth: true } },
    { path: '/admin', name: 'admin', component: () => import('@/views/admin/AdminView.vue'), meta: { auth: true, role: 2 } },
    { path: '/vendor', name: 'vendor', component: () => import('@/views/vendor/VendorView.vue'), meta: { auth: true, role: 1 } },
    { path: '/faq', name: 'faq', component: () => import('@/views/FaqView.vue') },
  ],
})

router.beforeEach((to) => {
  const auth = useAuthStore()
  if (to.meta.auth && !auth.isLoggedIn) return { name: 'login' }
  if (to.meta.guest && auth.isLoggedIn) return { name: 'home' }
  if (to.meta.role === 2 && !auth.isAdmin) return { name: 'home' }
  if (to.meta.role === 1 && !auth.isVendor && !auth.isAdmin) return { name: 'home' }
})

export default router
