import consumer from "./consumer"

export function subscribeToChatbot(chatbotId, callbacks) {
  return consumer.subscriptions.create(
    {
      channel: "ChatbotChannel",
      chatbot_id: chatbotId
    },
    {
      connected() {
        callbacks.onConnected?.()

        this.loadHistory()
      },

      disconnected() {
        callbacks.onDisconnected?.()
      },

      received(data) {
        console.log("Received:", data)

        if (data.type === 'history') {
          callbacks.onHistory?.(data.messages, data.has_more)
          return
        }

        switch(data.type) {
          case 'user_message':
            callbacks.onUserMessage?.(data)
            break
          case 'bot_message':
            callbacks.onBotMessage?.(data)
            break
          case 'system_message':
            callbacks.onBotMessage?.(data)
            break
        }
      },

      sendMessage(message) {
        this.perform('receive', {
          message: message
        })
      },

      loadHistory(beforeId = null) {
        this.perform('load_history', {
          before_id: beforeId
        })
      }
    }
  )
}
