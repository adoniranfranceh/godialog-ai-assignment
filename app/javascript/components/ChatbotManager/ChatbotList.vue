<template>
  <div>
    <div>
      <h2>My Chatbots</h2>
      <button
        @click="$emit('new-chatbot')"
      >
        New Chatbot
      </button>
    </div>

    <div v-if="loading">Loading...</div>

    <div v-else>
      <div
        v-if="chatbots.length"
      >
        <div
          v-for="bot in chatbots"
          :key="bot.id"
        >
          <div>
            <h3>{{ bot.name }}</h3>
            <p>{{ bot.greeting }}</p>
          </div>

          <div>
            <button
              @click="$emit('edit-chatbot', bot)"
            >
              Edit
            </button>
            <button
              @click="deleteChatbot(bot.id)"
            >
              Delete
            </button>
          </div>
        </div>
      </div>

      <div v-else>No chatbots found.</div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const chatbots = ref([])
const loading = ref(true)

async function fetchChatbots() {
  try {
    const response = await fetch('/api/chatbots')
    if (!response.ok) throw new Error('Error searching for chatbots')
    chatbots.value = await response.json()
  } catch (error) {
    console.error(error)
  } finally {
    loading.value = false
  }
}

async function deleteChatbot(id) {
  if (!confirm('Are you sure you want to delete this chatbot?')) return

  const response = await fetch(`/api/chatbots/${id}`, { method: 'DELETE' })
  if (response.ok) {
    chatbots.value = chatbots.value.filter(bot => bot.id !== id)
  } else {
    alert('Error deleting chatbot.')
  }
}

onMounted(fetchChatbots)
</script>
