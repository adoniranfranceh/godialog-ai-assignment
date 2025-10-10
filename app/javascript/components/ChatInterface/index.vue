<template>
  <BackButton :disabled="!isConnected" @back="handleBack" />

  <div class="chat-interface-container">
    <div class="chat-interface">
      <ChatHeader 
        :chatbot="chatbot"
        :is-connected="isConnected"
        :online-users="onlineUsers"
      />

      <ChatMessages 
        :messages="messages"
        :is-typing="isTyping"
        :loading-history="isLoadingHistory"
        :has-more="hasMore"
        @load-more="handleLoadMore"
      />

      <ChatInput 
        @send="handleSendMessage"
        :disabled="!isConnected"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useChatMessages } from '../../composables/useChatMessages'
import { useChatConnection } from '../../composables/useChatConnection'
import ChatHeader from '../Chat/ChatHeader.vue'
import ChatMessages from '../Chat/ChatMessages.vue'
import ChatInput from '../Chat/ChatInput.vue'
import BackButton from '../ui/BackButton.vue'

const props = defineProps({
  chatbot: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['back'])

const onlineUsers = ref(0)
const isLoadingHistory = ref(false)

const {
  messages,
  hasMore,
  addMessage,
  prependMessages,
  oldestMessageId
} = useChatMessages()

const {
  isConnected,
  isTyping,
  connect,
  disconnect,
  sendMessage,
  loadHistory
} = useChatConnection(props.chatbot.id, {
  onHistory: (historyMessages, hasMoreMessages) => {
    prependMessages(historyMessages.reverse())
    isLoadingHistory.value = false
    hasMore.value = hasMoreMessages
  },

  onUserMessage: (data) => {
    addMessage(data)
  },

  onBotMessage: (data) => {
    addMessage(data)
  },

  onSystemMessage: (data) => {
    addMessage(data)
    updateOnlineUsers(data)
  }
})

const handleSendMessage = (text) => {
  sendMessage(text)
}

const handleLoadMore = () => {
  if (isLoadingHistory.value || !hasMore.value) return

  isLoadingHistory.value = true
  loadHistory(oldestMessageId.value)
}

const handleBack = () => {
  emit('back')
}

const updateOnlineUsers = (data) => {
  if (data.message.includes('joined')) {
    onlineUsers.value++
  } else if (data.message.includes('left')) {
    onlineUsers.value = Math.max(0, onlineUsers.value - 1)
  }
}

onMounted(() => {
  connect()
})

onUnmounted(() => {
  disconnect()
})
</script>

<style scoped>
.chat-interface-container {
  max-width: 800px;
  margin: 0 auto;
  padding: 24px;
}

.chat-interface {
  display: flex;
  flex-direction: column;
  height: 600px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  overflow: hidden;
  animation: slideUp 0.3s ease-out;
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@media (max-width: 768px) {
  .chat-interface {
    height: calc(100vh - 140px);
  }
}
</style>
