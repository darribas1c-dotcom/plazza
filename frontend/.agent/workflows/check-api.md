---
description: Verifica que la vista activa cumple con las reglas de arquitectura del proyecto
---

# check-api

Revisa el fichero de vista que el usuario indique (o la última vista modificada) y comprueba:

1. **Llamadas a la API**: ¿Usa los ficheros de src/api/ (authApi, productsApi, cartApi, ordersApi, wishlistApi)? Si hay algún `axios.get` o `axios.post` directo en la vista, reemplázalo por el método correspondiente del api/.
2. **Variables CSS**: ¿Usa `var(--bg)`, `var(--text)`, `var(--primary)`, etc.? Si hay colores hardcodeados (#fff, #333...) que no sean el naranja de marca (#e47911), reemplázalos por las variables.
3. **Traducciones**: ¿Todos los textos visibles usan `t('clave')`? Si hay strings en español o inglés hardcodeados, añade la clave a los locales y usa t().
4. **TypeScript**: ¿Hay algún `any` explícito evitable? Si es fácil tipar, hazlo.
5. Muestra un resumen de lo que encontraste y lo que corregiste.
