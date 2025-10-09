import { createApp } from 'vue'
import ChatApp from './components/ChatApp.vue'

document.addEventListener('DOMContentLoaded', () => {
  const el = document.getElementById('chat-app')
  if (el) createApp(ChatApp).mount(el)
})
