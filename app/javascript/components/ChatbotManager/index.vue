<template>
  <ChatbotList
      v-if="currentView === 'list'"
      :loading="loading"
      :chatbots="chatbotsData"
      @new-chatbot="openForm"
      @edit-chatbot="openForm"
      @open-chat="openChat"
    />

    <ChatbotForm
      v-if="currentView === 'form'"
      :chatbot="selectedChatbot"
      @saved="handleSaved"
      @cancel="currentView = 'list'"
    />

    <ChatInterface
      v-if="currentView === 'chat'"
      :chatbot="selectedChatbot"
      @close="closeChat"
      @back="currentView = 'list'"
    />
</template>

<script setup>
import { ref, onMounted } from 'vue'
import ChatbotList from './ChatbotList/index.vue'
import ChatbotForm from './ChatbotForm/index.vue'
import ChatInterface from '../ChatInterface/index.vue'

const selectedChatbot = ref(null)
const currentView = ref('list')
const loading = ref(true)
const chatbotsData = ref([])

const openChat = (chatbot) => {
  selectedChatbot.value = chatbot
  currentView.value = 'chat'
}

const closeChat = () => {
  fetchChatbots()
  currentView.value = 'list'
}

const openForm = (bot) => {
  selectedChatbot.value = bot
  currentView.value = 'form'
}

const closeForm = () => currentView.value = 'list'
const handleSaved = () => {
  closeForm()
}

async function fetchChatbots() {
  try {
    const response = await fetch('/api/chatbots')
    if (!response.ok) throw new Error('Error searching for chatbots')
    chatbotsData.value = await response.json()
  } catch (error) {
    console.error(error)
  } finally {
    loading.value = false
  }
}

onMounted(fetchChatbots)
</script>
