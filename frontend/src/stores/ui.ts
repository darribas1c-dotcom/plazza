import { defineStore } from 'pinia'
import { ref, watch } from 'vue'

export const useUiStore = defineStore('ui', () => {
  const dark = ref(localStorage.getItem('theme') === 'dark')
  const locale = ref(localStorage.getItem('locale') || 'es')

  function toggleTheme() {
    dark.value = !dark.value
  }

  function setLocale(lang: string) {
    locale.value = lang
  }

  watch(dark, (val) => {
    localStorage.setItem('theme', val ? 'dark' : 'light')
    document.documentElement.setAttribute('data-theme', val ? 'dark' : 'light')
  }, { immediate: true })

  watch(locale, (val) => {
    localStorage.setItem('locale', val)
  })

  return { dark, locale, toggleTheme, setLocale }
})
