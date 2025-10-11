<template>
  <div
    class="message"
    :class="message.type"
  >
    <div class="message-avatar">
      <Icon
        :icon="message.type === 'bot_message' ? 'mdi:robot' : 'mdi:account'"
        class="avatar-icon"
      />
    </div>
    <div class="message-content">
      <div class="message-header">
        <span class="message-author">
          {{ message.type === 'bot_message' ? `${message.user_name} Bot` : message.user_name }}
        </span>
        <span class="message-time">
          {{ formatTime(message.timestamp) }}
        </span>
      </div>
      <div class="message-text">
        {{ message.content }}
      </div>
    </div>
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue';

defineProps({
  message: Object,
  formatTime: Function
})
</script>

<style scoped>
.message {
  display: flex;
  gap: 0.75rem;
  margin-bottom: 1.5rem;
}

.message-avatar {
  flex-shrink: 0;
}

.avatar-icon {
  width: 40px;
  height: 40px;
  padding: 8px;
  border-radius: 50%;
  background: #e5e7eb;
  color: #6b7280;
}

.bot_message .avatar-icon {
  background: #ddd6fe;
  color: #7c3aed;
}

.user_message .avatar-icon {
  background: #dbeafe;
  color: #2563eb;
}

.user_message {
  flex-direction: row-reverse;
}

.user_message .message-content {
  align-items: flex-end;
  text-align: right;
}

.user_message .message-header {
  flex-direction: row-reverse;
}

.message-header {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-bottom: 0.25rem;
}

.message-author {
  font-weight: 600;
  font-size: 0.875rem;
  color: #374151;
}

.message-time {
  font-size: 0.75rem;
  color: #9ca3af;
}

.message-text {
  display: flex;
  background: white;
  padding: 0.75rem 1rem;
  border-radius: 0.75rem;
  border: 1px solid #e5e7eb;
  box-shadow: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
  word-break: break-all; 
}

.bot_message .message-text {
  background: #f3f4f6;
  border-color: #d1d5db;
}
</style>
