import { ref, onMounted, onUnmounted } from 'vue'
import { subscribeToChatbot } from '../channels/chatbot_channel'

export function useChatConnection(chatbotId, callbacks) {
  const isConnected = ref(false)
  const isTyping = ref(false)
  let subscription = null

  const connect = () => {
    subscription = subscribeToChatbot(chatbotId, {
      onConnected: () => {
        isTyping.value = true
        isConnected.value = true
        callbacks.onConnected?.()
      },

      onDisconnected: () => {
        isConnected.value = false
        callbacks.onDisconnected?.()
      },

      onHistory: (messages, hasMoreMessages) => {
        callbacks.onHistory?.(messages, hasMoreMessages)
      },

      onUserMessage: (data) => {
        isTyping.value = true
        callbacks.onUserMessage?.(data)
      },

      onBotMessage: (data) => {
        isTyping.value = false
        callbacks.onBotMessage?.(data)
      },

      onSystemMessage: (data) => {
        callbacks.onSystemMessage?.(data)
      }
    })
  }

  const disconnect = () => {
    if (subscription) {
      subscription.unsubscribe()
      subscription = null
    }
  }

  const sendMessage = (text) => {
    if (!text?.trim() || !subscription || !isConnected.value) {
      return false
    }
    
    subscription.sendMessage(text)
    return true
  }

  const loadHistory = (beforeId) => {
    if (!subscription || !isConnected.value) {
      return false
    }
    
    subscription.loadHistory(beforeId)
    return true
  }

  return {
    isConnected,
    isTyping,
    connect,
    disconnect,
    sendMessage,
    loadHistory
  }
}
