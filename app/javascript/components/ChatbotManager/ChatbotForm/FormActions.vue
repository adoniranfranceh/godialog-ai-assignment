<template>
  <div class="form-actions">
    <button 
      type="submit"
      :disabled="hasError || isSubmitting"
      class="btn-primary"
    >
      <Icon :icon="isSubmitting ? 'line-md:loading-twotone-loop' : 'mdi:content-save'" class="btn-icon" />
      {{ isSubmitting ? 'Saving...' : 'Save' }}
    </button>

    <button 
      type="button" 
      @click="$emit('cancel')"
      :disabled="isSubmitting"
      class="btn-secondary"
    >
      <Icon icon="mdi:close" class="btn-icon" />
      Cancel
    </button>
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue'

defineProps({
  isSubmitting: {
    type: Boolean,
    default: false
  },
  hasError: {
    type: Boolean,
    default: false
  }
})

defineEmits(['cancel'])
</script>

<style scoped>
.form-actions {
  display: flex;
  gap: 12px;
  margin-top: 8px;
}

button {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 10px 20px;
  border-radius: 8px;
  font-weight: 600;
  font-size: 0.875rem;
  border: none;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-icon {
  width: 18px;
  height: 18px;
}

.btn-primary {
  background-color: #4f46e5;
  color: white;
  flex: 1;
}

.btn-primary:hover:not(:disabled) {
  background-color: #4338ca;
  box-shadow: 0 4px 6px -1px rgba(79, 70, 229, 0.3);
}

.btn-primary:disabled {
  background-color: #9ca3af;
  cursor: not-allowed;
  opacity: 0.6;
}

.btn-secondary {
  background-color: #e5e7eb;
  color: #374151;
}

.btn-secondary:hover:not(:disabled) {
  background-color: #d1d5db;
}

.btn-secondary:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}
</style>
