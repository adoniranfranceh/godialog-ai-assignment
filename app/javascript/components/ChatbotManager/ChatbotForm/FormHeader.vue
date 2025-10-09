<template>
  <h3>
    <Icon :icon="isNew ? 'mdi:robot-love-outline' : 'mdi:robot-outline'" class="header-icon" />
    {{ isNew ? 'New Chatbot' : 'Edit Chatbot' }}
  </h3>
</template>

<script setup>
import { Icon } from '@iconify/vue'

defineProps({
  isNew: {
    type: Boolean,
    required: true
  }
})
</script>

<style scoped>
h3 {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 1.5rem;
  font-weight: 600;
  margin-bottom: 24px;
  color: #1f2937;
  border-bottom: 2px solid #4f46e5;
  padding-bottom: 12px;
}

.header-icon {
  width: 28px;
  height: 28px;
  color: #4f46e5;
}
</style>
