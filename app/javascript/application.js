import { createApp } from 'vue'

import ChatbotManager from './components/ChatbotManager/index.vue'

document.addEventListener('DOMContentLoaded', () => {
  const el = document.getElementById('chat-app')
  if (el) createApp(ChatbotManager).mount(el)
})
