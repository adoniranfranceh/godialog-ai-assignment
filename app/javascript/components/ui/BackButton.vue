<template>
  <button 
    type="button" 
    @click="$emit('back')"
    :disabled="disabled"
    class="btn-back"
  >
    <Icon icon="mdi:arrow-left" class="btn-icon" />
    <span class="btn-text">Back to list</span>
  </button>
</template>

<script setup>
import { Icon } from "@iconify/vue"

defineProps({
  disabled: Boolean
})
</script>

<style scoped>
.btn-back {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 10px 20px;
  margin-bottom: 20px;
  border: none;
  background: white;
  border-radius: 10px;
  color: #374151;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  cursor: pointer;
  font-weight: 500;
  font-size: 0.875rem;

  transition:
    color 0.2s,
    transform 0.2s,
    box-shadow 0.2s;
  position: relative;
  overflow: hidden;
  z-index: 1;
}

.btn-back::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  width: 0;
  height: 100%;
  background: linear-gradient(90deg, #667eea, #764ba2);
  transition: width 0.3s ease;
  z-index: -1;
}

.btn-back:hover {
  transform: translateX(-4px);
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
  color: white; /* Muda a cor do texto/ícone globalmente */
}

.btn-back:hover::before {
  width: 100%;
}

.btn-icon {
  width: 20px;
  height: 20px;
}

.btn-back:hover .btn-icon {
  transform: translateX(-2px);
}

.btn-back:active {
  transform: translateX(-2px) scale(0.98);
}

.btn-back:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  transform: none;
  color: #374151;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.btn-back:disabled:hover::before {
  width: 0;
}

@media (max-width: 768px) {
  .btn-back {
    width: 100%;
    justify-content: center;
  }
}
</style>
