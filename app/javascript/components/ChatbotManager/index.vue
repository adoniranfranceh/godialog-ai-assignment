<template>
  <div>
    <ChatbotList
      v-if="!showForm"
      @new-chatbot="openForm('')"
      @edit-chatbot="openForm"
    />
    <ChatbotForm
      v-else
      :chatbot="selectedChatbot"
      @saved="handleSaved"
      @cancel="closeForm"
    />
  </div>
</template>

<script setup>
import { ref } from 'vue'
import ChatbotList from './ChatbotList/index.vue'
import ChatbotForm from './ChatbotForm/index.vue'

const showForm = ref(false)
const selectedChatbot = ref(null)

const openForm = (bot) => {
  selectedChatbot.value = bot
  showForm.value = true
}
const closeForm = () => showForm.value = false
const handleSaved = () => {
  closeForm()
}
</script>
