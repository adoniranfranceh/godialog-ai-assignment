<template>
  <div class="chat-header">
    <div class="bot-info">
      <Icon icon="mdi:robot" class="bot-icon" />
      <div>
        <h3>{{ chatbot.name }}</h3>
        <p class="status">
          <span 
            class="status-dot" 
            :class="{ 'online': isConnected }"
          ></span>
          {{ isConnected ? 'Online' : 'Offline' }}
        </p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue'

defineProps({
  chatbot: {
    type: Object,
    required: true
  },
  isConnected: {
    type: Boolean,
    default: false
  }
})
</script>

<style scoped>
.chat-header {
  padding: 1rem 1.5rem;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.bot-info {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.bot-icon {
  width: 48px;
  height: 48px;
  background: rgba(255, 255, 255, 0.2);
  padding: 8px;
  border-radius: 12px;
}

h3 {
  margin: 0;
  font-size: 1.25rem;
}

.status {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin: 0;
  font-size: 0.875rem;
  opacity: 0.9;
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #cbd5e1;
  animation: pulse 2s infinite;
}

.status-dot.online {
  background: #10b981;
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: 0.5;
  }
}
</style>
