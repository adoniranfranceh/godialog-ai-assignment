<template>
  <ChatbotList
      v-if="currentView === 'list'"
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
      @close="currentView = 'list'"
      @back="currentView = 'list'"
    />
</template>

<script setup>
import { ref } from 'vue'
import ChatbotList from './ChatbotList/index.vue'
import ChatbotForm from './ChatbotForm/index.vue'
import ChatInterface from '../ChatInterface/index.vue'

const showForm = ref(false)
const selectedChatbot = ref(null)
const currentView = ref('list')

const openChat = (chatbot) => {
  selectedChatbot.value = chatbot
  currentView.value = 'chat'
}

const openForm = (bot) => {
  selectedChatbot.value = bot
  currentView.value = 'form'
}
const closeForm = () => currentView.value = 'list'
const handleSaved = () => {
  closeForm()
}
</script>
