<template>
  <div class="chat-messages" ref="messagesContainer">
    <div v-if="loadingHistory" class="loading-indicator-container">
        <Icon icon="mdi:loading" class="loading-icon" />
    </div>

    <div
      v-for="message in messages"
      :key="message.id"
    >
      <div v-if="message.type === 'system_message'" class="system-notification">
        <span class="system-text">{{ message.message }}</span>
        <span class="message-time">
          {{ formatTime(message.timestamp) }}
        </span>
      </div>

      <div
        v-else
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
            {{ message.message }}
          </div>
        </div>
      </div>
    </div>

    <div v-if="isTyping" class="message bot_message typing">
      <div class="message-avatar">
        <Icon icon="mdi:robot" class="avatar-icon" />
      </div>
      <div class="typing-indicator">
        <span></span>
        <span></span>
        <span></span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, nextTick, onMounted, onUnmounted } from 'vue'
import { Icon } from '@iconify/vue'

const props = defineProps({
  messages: {
    type: Array,
    required: true
  },
  isTyping: {
    type: Boolean,
    default: false
  },
  loadingHistory: {
    type: Boolean
  }
})

const emit = defineEmits(['load-more'])

const messagesContainer = ref(null)
const lastScrollHeight = ref(0)

const formatTime = (timestamp) => {
  const date = new Date(timestamp)
  return date.toLocaleTimeString('en-US', { 
    hour: '2-digit', 
    minute: '2-digit' 
  })
}

const scrollToBottom = () => {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  })
}

const restoreScrollPosition = () => {
  nextTick(() => {
    if (messagesContainer.value && lastScrollHeight.value > 0) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight - lastScrollHeight.value
      lastScrollHeight.value = 0
    } else {
       scrollToBottom()
    }
  })
}

const handleScroll = () => {
  if (messagesContainer.value && messagesContainer.value.scrollTop === 0 && !props.loadingHistory) {
    lastScrollHeight.value = messagesContainer.value.scrollHeight
    emit('load-more')
  }
}

onMounted(() => {
    if (messagesContainer.value) {
      messagesContainer.value.addEventListener('scroll', handleScroll)
    }
    window.addEventListener('scroll-to-bottom', scrollToBottom);
    scrollToBottom()
})

onUnmounted(() => {
    if (messagesContainer.value) {
      messagesContainer.value.removeEventListener('scroll', handleScroll)
    }
    window.removeEventListener('scroll-to-bottom', scrollToBottom);
})

watch(() => props.messages.length, restoreScrollPosition)
watch(() => props.isTyping, scrollToBottom)
</script>

<style scoped>
.chat-messages {
  flex: 1;
  overflow-y: auto;
  padding: 1.5rem;
  background: #f9fafb;
}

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

.message-content {
  flex: 1;
  max-width: 70%;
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
  background: white;
  padding: 0.75rem 1rem;
  border-radius: 0.75rem;
  border: 1px solid #e5e7eb;
  box-shadow: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
}

.bot_message .message-text {
  background: #f3f4f6;
  border-color: #d1d5db;
}

.typing-indicator {
  display: flex;
  gap: 0.25rem;
  padding: 0.75rem 1rem;
  background: #f3f4f6;
  border-radius: 0.75rem;
  width: fit-content;
}

.typing-indicator span {
  width: 8px;
  height: 8px;
  background: #9ca3af;
  border-radius: 50%;
  animation: typing 1.4s infinite;
}

.typing-indicator span:nth-child(2) {
  animation-delay: 0.2s;
}

.typing-indicator span:nth-child(3) {
  animation-delay: 0.4s;
}

@keyframes typing {
  0%, 60%, 100% {
    transform: translateY(0);
  }
  30% {
    transform: translateY(-10px);
  }
}

.loading-indicator-container {
  text-align: center;
  font-size: 0.875rem;
  color: #6b7280;
  margin-bottom: 1rem;
  padding-top: 0.5rem;
}

.loading-icon {
  width: 1.25rem;
  height: 1.25rem;
  margin: 0 auto;
  color: #4f46e5;
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}
</style>
