<template>
  <ChatbotList
      v-if="currentView === 'list'"
      :loading="loading"
      :chatbots="chatbotsData"
      @new-chatbot="openForm"
      @edit-chatbot="openForm"
      @delete-chat="handleDelete"
      @open-chat="openChat"
    />

    <ChatbotForm
      v-if="currentView === 'form'"
      :chatbot="selectedChatbot"
      @saved="handleSaved"
      @cancel="currentView = 'list'"
      @back="closeForm"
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

const handleSaved = (chatbotSaved) => {
  const existingIndex = chatbotsData.value.findIndex(bot => bot.id === chatbotSaved.id);

  if (existingIndex !== -1) {
    const updatedList = [...chatbotsData.value];
    updatedList[existingIndex] = chatbotSaved;
    chatbotsData.value = updatedList;
  } else {
    chatbotsData.value = [...chatbotsData.value, chatbotSaved];
  }

  closeForm();
}

async function handleDelete(id) {
  if (!confirm('Are you sure you want to delete this chatbot?')) return

  try {
    const response = await fetch(`/api/chatbots/${id}`, { method: 'DELETE' })
    if (!response.ok) throw new Error('Error deleting chatbot.')

    chatbotsData.value = chatbotsData.value.filter(bot => bot.id !== id)

  } catch (error) {
    console.error('Delete error:', error)
    alert(`Failed to delete chatbot: ${error.message}`)
  }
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
