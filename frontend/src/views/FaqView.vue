<script setup lang="ts">
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

const expandedIndex = ref<number | null>(null)

function toggle(index: number) {
  expandedIndex.value = expandedIndex.value === index ? null : index
}

const faqs = [
  { q: 'faq.q1', a: 'faq.a1' },
  { q: 'faq.q2', a: 'faq.a2' },
  { q: 'faq.q3', a: 'faq.a3' },
  { q: 'faq.q4', a: 'faq.a4' },
  { q: 'faq.q5', a: 'faq.a5' },
  { q: 'faq.q6', a: 'faq.a6' },
  { q: 'faq.q7', a: 'faq.a7' },
  { q: 'faq.q8', a: 'faq.a8' }
]
</script>

<template>
  <div class="faq-view">
    <div class="faq-container">
      <h1 class="faq-title">{{ t('faq.title') }}</h1>
      
      <div class="accordion">
        <div 
          v-for="(faq, idx) in faqs" 
          :key="idx"
          class="accordion-item"
          :class="{ active: expandedIndex === idx }"
        >
          <button class="accordion-header" @click="toggle(idx)">
            <span class="accordion-question">{{ t(faq.q) }}</span>
            <svg 
              class="chevron" 
              :class="{ rotated: expandedIndex === idx }"
              viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
            >
              <polyline points="6 9 12 15 18 9"></polyline>
            </svg>
          </button>
          
          <div class="accordion-collapse" v-show="expandedIndex === idx">
            <div class="accordion-body">
              {{ t(faq.a) }}
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.faq-view {
  padding: 40px 24px;
  min-height: 100vh;
}

.faq-container {
  max-width: 800px;
  margin: 0 auto;
}

.faq-title {
  font-size: 2rem;
  font-weight: 800;
  color: var(--text);
  margin-bottom: 32px;
  text-align: center;
}

.accordion {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.accordion-item {
  background: var(--card-bg);
  border: 1px solid var(--border);
  border-radius: var(--r-lg);
  overflow: hidden;
  box-shadow: var(--shadow-xs);
  transition: border-color 0.3s, box-shadow 0.3s;
}

.accordion-item:hover {
  border-color: var(--primary);
}

.accordion-item.active {
  border-color: var(--primary);
  box-shadow: var(--shadow-primary);
}

.accordion-header {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 24px;
  background: none;
  border: none;
  cursor: pointer;
  text-align: left;
  transition: background 0.3s;
}

.accordion-question {
  font-size: 1.1rem;
  font-weight: 600;
  color: var(--primary);
  line-height: 1.4;
  padding-right: 24px;
}

.chevron {
  width: 24px;
  height: 24px;
  color: var(--primary);
  transition: transform 0.3s ease;
  flex-shrink: 0;
}

.chevron.rotated {
  transform: rotate(180deg);
}

.accordion-body {
  padding: 0 24px 24px;
  font-size: 1rem;
  color: var(--text-muted);
  line-height: 1.6;
}
</style>
