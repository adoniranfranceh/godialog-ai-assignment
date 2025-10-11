<template>
  <div
    v-if="statusMessage"
    :class="[
      'status-message',
      statusMessage.type === 'success' ? 'status-success' : 'status-error'
    ]"
  >
    <p>{{ statusMessage.text }}</p>
  </div>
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
    @back="closeChat"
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

const statusMessage = ref(null)
const messageTimeout = ref(null)

const displayStatusMessage = (type, text) => {
  if (messageTimeout.value) {
    clearTimeout(messageTimeout.value)
  }
  statusMessage.value = { type, text }

  messageTimeout.value = setTimeout(() => {
    statusMessage.value = null
  }, 3000)
}

const handleSaved = (result) => {

  const chatbotSaved = result.data;
  const isCreation = !chatbotsData.value.some(bot => bot.id === chatbotSaved.id);

  if (!isCreation) {
    const existingIndex = chatbotsData.value.findIndex(bot => bot.id === chatbotSaved.id);
    if (existingIndex !== -1) {
        const updatedList = [...chatbotsData.value];
        updatedList[existingIndex] = chatbotSaved;
        chatbotsData.value = updatedList;
    }
  } else {
    chatbotsData.value = [...chatbotsData.value, chatbotSaved];
  }

  displayStatusMessage('success', result.message);

  closeForm();
}

async function handleDelete(id) {
  if (!confirm('Are you sure you want to delete this chatbot?')) return

  try {
    const response = await fetch(`/api/chatbots/${id}`, { method: 'DELETE' })
    if (!response.ok) throw new Error('Error deleting chatbot.')

    chatbotsData.value = chatbotsData.value.filter(bot => bot.id !== id)
    displayStatusMessage('success', 'Chatbot deleted successfully!');

  } catch (error) {
    console.error('Delete error:', error)
    displayStatusMessage('error', `Failed to delete chatbot: ${error.message}`);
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

<style scoped>
.status-message {
  position: fixed;
  top: 16px;
  left: 16px;
  padding: 12px 12px;
  border-radius: 8px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
  color: white;
  min-width: 250px;
  z-index: 1000;
  transition: opacity 0.3s ease-in-out, transform 0.3s ease-in-out;
  display: flex;
  justify-content: center;

  p {
    margin: 0;
  }
}

.status-success {
  background-color: #4CAF50;
}

.status-error {
  background-color: #F44336;
}

.status-message strong {
  display: block;
  margin-bottom: 4px;
  font-weight: bold;
}
</style>
