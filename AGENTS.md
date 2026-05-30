\# Plazza Backend — Contexto del agente



\## Qué es esto

API Rails 8.1 modo API, base de datos PostgreSQL.

Backend de un e-commerce tipo Amazon llamado Plazza.

El frontend Vue 3 corre en http://localhost:5173.



\## Stack

\- Ruby 3.3 / Rails 8.1 en modo --api

\- PostgreSQL

\- Devise + devise-jwt para autenticación JWT

\- Pundit para autorización por roles

\- rack-cors para CORS con Vue

\- pg\_search para búsqueda

\- jsonapi-serializer para respuestas JSON



\## Roles de usuario

\- buyer (0): comprador

\- seller (1): vendedor

\- admin (2): administrador



\## Reglas de arquitectura

\- Lógica de negocio en modelos, no en controladores

\- Todos los endpoints bajo namespace /api/v1/

\- Autenticación JWT en header Authorization: Bearer <token>

\- Respuestas siempre en JSON, sin vistas HTML

\- Usar before\_action para autenticación y autorización

\- Controladores de vendor bajo api/v1/vendor/

\- Controladores de admin bajo api/v1/admin/



\## Fases de desarrollo

1\. Setup inicial: Rails API + PostgreSQL + Devise JWT + CORS

2\. Modelos de productos y categorías

3\. Carrito y pedidos con transacciones

4\. Reseñas, cupones y lista de deseos

5\. Devoluciones, panel vendedor y panel admin



\## Usuarios de prueba (seeds)

\- admin@plazza.com / password123 (role: admin)

\- vendedor@plazza.com / password123 (role: seller)

\- comprador@plazza.com / password123 (role: buyer)



\## CORS

Origen permitido: http://localhost:5173

Exponer header: Authorization

