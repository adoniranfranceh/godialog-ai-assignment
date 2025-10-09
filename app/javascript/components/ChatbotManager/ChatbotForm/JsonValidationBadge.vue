<template>
  <span v-if="error" class="badge error">
    <Icon icon="mdi:close-circle" class="badge-icon" />
    Invalid JSON
  </span>
  <span v-else-if="hasContent" class="badge success">
    <Icon icon="mdi:check-circle" class="badge-icon" />
    Valid JSON
  </span>
</template>

<script setup>
import { Icon } from '@iconify/vue'

defineProps({
  error: {
    type: String,
    default: ''
  },
  hasContent: {
    type: Boolean,
    default: false
  }
})
</script>

<style scoped>
.badge {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
}

.badge-icon {
  width: 12px;
  height: 12px;
}

.error {
  background-color: #fee;
  color: #dc2626;
}

.success {
  background-color: #d1fae5;
  color: #059669;
}
</style>
