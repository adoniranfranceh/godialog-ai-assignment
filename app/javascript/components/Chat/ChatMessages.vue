<template>
  <div class="chat-messages" ref="messagesContainer">
    <div v-if="loadingHistory" class="loading-indicator-container">
      <Icon icon="mdi:loading" class="loading-icon" />
    </div>

    <div
      v-for="message in messages"
      :key="message.id"
    >
      <SystemNotification
        v-if="message.type === 'system_message'"
        :message="message"
        :formatTime="formatTime"
      />

      <ChatMessageItem
        v-else
        :message="message"
        :formatTime="formatTime"
        :isTyping="isTyping"
        :loadingHistory="loadingHistory"
      />
    </div>
    <BotTyping :isTyping="isTyping" />
  </div>
</template>

<script setup>
import { ref, watch, nextTick, onMounted, onUnmounted } from 'vue'
import ChatMessageItem from './ChatMessageItem.vue'
import SystemNotification from './SystemNotification.vue'
import BotTyping from './BotTyping.vue'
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
