import consumer from "./consumer"

export function subscribeToChatbot(chatbotId, callbacks) {
  return consumer.subscriptions.create(
    {
      channel: "ChatbotChannel",
      chatbot_id: chatbotId
    },
    {
      connected() {
        console.log("Connected to chatbot channel")
        callbacks.onConnected?.()
      },

      disconnected() {
        console.log("Disconnected from chatbot channel")
        callbacks.onDisconnected?.()
      },

      received(data) {
        console.log("Received:", data)
        if (data.type === 'user_message') {
          callbacks.onUserMessage?.(data)
        } else if (data.type === 'bot_message') {
          callbacks.onBotMessage?.(data)
        }
      },

      sendMessage(message, userName = 'Anonymous') {
        this.perform('receive', {
          message: message,
          user_name: userName
        })
      }
    }
  )
}
