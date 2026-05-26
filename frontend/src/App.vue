<script setup lang="ts">
import NavBar from '@/components/layout/NavBar.vue'
</script>

<template>
  <NavBar />
  <main class="container" style="padding-top: 80px">
    <RouterView />
  </main>
</template>
