# Plazza Frontend — Contexto del proyecto

## Qué es esto
Frontend Vue 3 + Vite de un e-commerce tipo Amazon llamado Plazza.
El backend Rails API corre en http://localhost:3000.

## Stack
- Vue 3 (Composition API, <script setup>)
- TypeScript
- Vue Router (rutas con guards por rol en src/router/index.ts)
- Pinia (stores en src/stores/)
- vue-i18n v9 (traducciones en src/locales/es.json y en.json)
- Axios (cliente HTTP en src/api/client.ts con JWT automático)

## Estructura de carpetas
src/
  api/          → llamadas al backend (client.ts, auth.ts, products.ts, cart.ts, orders.ts, wishlist.ts)
  stores/       → auth.ts (usuario/token/rol), ui.ts (dark mode, idioma)
  router/       → index.ts con guards: meta.auth, meta.guest, meta.role
  locales/      → es.json, en.json
  components/layout/ → NavBar.vue (ya creada)
  views/
    auth/       → LoginView.vue, RegisterView.vue
    catalog/    → HomeView.vue, ProductView.vue
    cart/       → CartView.vue
    orders/     → OrdersView.vue
    wishlist/   → WishlistView.vue
    admin/      → AdminView.vue
    vendor/     → VendorView.vue

## API del backend (URL base: http://localhost:3000)
- POST /users/sign_in → login, devuelve JWT en header Authorization
- POST /users → registro, body: { user: { email, password, role } } (0=comprador,1=vendedor,2=admin)
- DELETE /users/sign_out → logout
- GET /api/v1/products → lista productos (público)
- GET /api/v1/products/:id → detalle (público)
- GET /api/v1/categories → categorías (público)
- GET /api/v1/cart → ver carrito (auth)
- POST /api/v1/cart/items → añadir item, body: { product_id, quantity }
- DELETE /api/v1/cart/items/:id → eliminar item
- GET /api/v1/orders → mis pedidos (auth)
- POST /api/v1/orders → crear pedido, body: { address }
- POST /api/v1/orders/:id/pay → pagar
- POST /api/v1/orders/:id/cancel → cancelar
- GET /api/v1/wishlist → lista de deseos (auth)
- POST /api/v1/wishlist/items → añadir, body: { product_id }
- DELETE /api/v1/wishlist/items/:id → eliminar

## Usuarios de prueba
- admin@plazza.com / password123 (role 2)
- vendedor@plazza.com / password123 (role 1)
- comprador@plazza.com / password123 (role 0)

## Reglas de estilo
- Usar SIEMPRE CSS variables definidas en main.css (--bg, --text, --primary, --border, --card-bg, --nav-bg)
- Dark mode funciona con [data-theme='dark'] en el html, ya gestionado por ui store
- Textos SIEMPRE con t('clave') de vue-i18n, nunca hardcodeados
- Componentes en Composition API con <script setup lang="ts">
- Llamadas a la API SIEMPRE a través de los ficheros en src/api/, nunca axios directo en vistas
- Diseño inspirado en Amazon: naranja (#e47911) como color principal, navbar oscura
