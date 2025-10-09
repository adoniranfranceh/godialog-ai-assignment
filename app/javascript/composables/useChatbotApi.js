export function useChatbotApi() {
  const saveChatbot = async (chatbotData) => {
    const isEditing = !!chatbotData.id
    const url = isEditing
      ? `/api/chatbots/${chatbotData.id}`
      : '/api/chatbots'
    const method = isEditing ? 'PATCH' : 'POST'

    const payload = {
      chatbot: {
        name: chatbotData.name,
        greeting: chatbotData.greeting,
        rules: chatbotData.rules
      }
    }

    const response = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    })

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}))
      throw new Error(errorData.error || response.statusText)
    }

    return response.json()
  }

  return {
    saveChatbot
  }
}
