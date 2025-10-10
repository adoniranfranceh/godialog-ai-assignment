<template>
  <BackButton :disable="isSubmitting" @back="$emit('back')" />
  <div class="chat-interface-container">

    <div class="chat-interface">
      <ChatHeader 
        :chatbot="chatbot"
        :is-connected="isConnected"
      />

      <ChatMessages 
        :messages="messages"
        :is-typing="isTyping"
      />

      <ChatInput 
        @send="sendMessage"
        :disabled="!isConnected"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from "vue"
import { subscribeToChatbot } from "../../channels/chatbot_channel"
import ChatHeader from "../Chat/ChatHeader.vue"
import ChatMessages from "../Chat/ChatMessages.vue"
import ChatInput from "../Chat/ChatInput.vue"
import BackButton from "../ui/BackButton.vue"

const props = defineProps({
  chatbot: { type: Object, required: true },
})

const messages = ref([])
const isConnected = ref(false)
const isTyping = ref(false)
const isSubmitting = ref(false)
let subscription = null

const addMessage = (message) => {
  messages.value.push({ id: Date.now(), ...message })
}

const sendMessage = (text) => {
  if (!text.trim() || !subscription) return
  subscription.sendMessage(text, "You")
}

onMounted(() => {
  addMessage({
    type: "bot_message",
    message: props.chatbot.greeting,
    timestamp: new Date().toISOString(),
  })

  subscription = subscribeToChatbot(props.chatbot.id, {
    onConnected: () => (isConnected.value = true),
    onDisconnected: () => (isConnected.value = false),
    onUserMessage: (data) => {
      isTyping.value = true
      addMessage(data)
    },
    onBotMessage: (data) => {
      isTyping.value = false
      addMessage(data)
    },
  })
})

onUnmounted(() => {
  subscription?.unsubscribe()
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
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1),
              0 4px 6px -2px rgba(0, 0, 0, 0.05);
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
