<template>
  <div>
    <h2>Chat Simulation</h2>
    <div v-for="(msg, index) in messages" :key="index">
      <strong>{{ msg.user }}:</strong> {{ msg.content }}
    </div>

    <div>
      <input
        v-model="input"
        @keyup.enter="sendMessage"
        placeholder="Type a message..."
      />

      <button @click="sendMessage">
        Send
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'

const input = ref('')
const messages = ref([{ user: 'Bot', content: 'Hello! Type something..' }])

function sendMessage() {
  if (!input.value.trim()) return
  messages.value.push({ user: 'You', content: input.value })
  input.value = ''
}
</script>
