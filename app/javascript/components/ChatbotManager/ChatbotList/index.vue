<template>
  <div class="chatbot-list-container">
    
    <ChatbotHeader @new-chatbot="$emit('new-chatbot')" />

    <div v-if="loading" class="loading-state">
      <Icon icon="line-md:loading-twotone-loop" class="loading-icon" />
      <p>Loading chatbots...</p>
    </div>

    <div v-else class="content">
      <ChatbotGrind
        v-if="chatbots.length"
        :chatbots="chatbots"
        @edit-chatbot="$emit('edit-chatbot', $event)"
        @test-chat="$emit('open-chat', $event)"
      />

      <div v-else class="empty-state">
        <Icon icon="mdi:robot-confused-outline" class="empty-icon" />
        <h3>No chatbots yet</h3>
        <p>Create your first chatbot to get started</p>
        <button
          @click="$emit('new-chatbot')"
          class="btn-primary"
        >
          <Icon icon="mdi:plus-circle-outline" class="icon" />
          Create Chatbot
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { Icon } from '@iconify/vue'
import ChatbotHeader from './ChatbotHeader.vue'
import ChatbotGrind from './ChatbotGrid.vue'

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

onMounted(fetchChatbots)
</script>

<style scoped>
.chatbot-list-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 24px;
}

.icon {
  width: 20px;
  height: 20px;
}

.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 64px 24px;
  color: #6b7280;
}

.loading-icon {
  width: 48px;
  height: 48px;
  color: #4f46e5;
  margin-bottom: 16px;
}

.content {
  min-height: 300px;
}

.badge {
  display: flex;
  align-items: center;
  gap: 4px;
  background-color: #d1fae5;
  color: #059669;
  padding: 4px 12px;
  border-radius: 12px;
  font-size: 0.75rem;
  font-weight: 600;
  white-space: nowrap;
  margin-left: 8px;
}

.badge-icon {
  width: 14px;
  height: 14px;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 64px 24px;
  text-align: center;
}

.empty-icon {
  width: 80px;
  height: 80px;
  color: #d1d5db;
  margin-bottom: 16px;
}

.empty-state h3 {
  font-size: 1.25rem;
  font-weight: 600;
  color: #1f2937;
  margin: 0 0 8px 0;
}

.empty-state p {
  color: #6b7280;
  margin: 0 0 24px 0;
  font-size: 0.875rem;
}

.btn-primary {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 24px;
  background-color: #4f46e5;
  color: white;
  border: none;
  border-radius: 8px;
  font-weight: 600;
  font-size: 0.875rem;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-primary:hover {
  background-color: #4338ca;
  box-shadow: 0 4px 6px -1px rgba(79, 70, 229, 0.3);
  transform: translateY(-1px);
}
</style>
