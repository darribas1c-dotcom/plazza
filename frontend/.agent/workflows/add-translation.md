---
description: Añade una nueva clave de traducción a es.json y en.json manteniendo la estructura existente
---

# add-translation

El usuario te indicará una clave y su traducción en español. Tú debes:

1. Abrir src/locales/es.json y añadir la clave en la sección correcta
2. Abrir src/locales/en.json y añadir la misma clave con su traducción al inglés
3. Verificar que el JSON sigue siendo válido (sin comas sobrantes ni llaves mal cerradas)
4. Confirmar qué línea se añadió en cada fichero

Formato de clave esperado: "seccion.nombreClave"
Ejemplo: "cart.couponApplied" → es: "Cupón aplicado", en: "Coupon applied"
