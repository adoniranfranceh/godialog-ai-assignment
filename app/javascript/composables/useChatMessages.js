import { ref, computed } from 'vue'

export function useChatMessages() {
  const messages = ref([])
  const hasMore = ref(true)
  const isLoading = ref(false)
  
  const MAX_MESSAGES_IN_MEMORY = 200
  const KEEP_MESSAGES = 150

  const addMessage = (message) => {
    if (messages.value.some(m => m.id === message.id)) {
      return false
    }
    
    messages.value.push(message)
    
    if (messages.value.length > MAX_MESSAGES_IN_MEMORY) {
      messages.value = messages.value.slice(-KEEP_MESSAGES)
    }
    
    return true
  }

  const prependMessages = (newMessages) => {
    const uniqueMessages = newMessages.filter(
      msg => !messages.value.some(m => m.id === msg.id)
    )
    
    messages.value = [...uniqueMessages, ...messages.value]
  }

  const clear = () => {
    messages.value = []
    hasMore.value = true
    isLoading.value = false
  }

  const oldestMessageId = computed(() => {
    return messages.value[0]?.id
  })

  return {
    messages,
    hasMore,
    isLoading,
    addMessage,
    prependMessages,
    clear,
    oldestMessageId
  }
}
