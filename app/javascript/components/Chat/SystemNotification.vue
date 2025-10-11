<template>
  <div v-if="message.type === 'system_message'" class="system-notification">
    <span class="system-text">{{ message.content }}</span>
    <span class="message-time">
      {{ formatTime(message.timestamp) }}
    </span>
  </div>
</template>

<script setup>
defineProps({
  message: String,
  formatTime: Function
})
</script>

<style scoped>
.system-notification {
  margin-bottom: 1.5rem;
  display: flex;
  justify-content: center;
  gap: 0.5rem;
  align-items: center;
}

.system-text {
  display: inline-block;
  font-size: 0.75rem;
  color: #6b7280;
  padding: 0.25rem 0.75rem;
  border-radius: 9999px;
  background-color: #e5e7eb;
  font-weight: 500;
}

.message-time {
  font-size: 0.75rem;
  color: #9ca3af;
}
</style>
