<template>
  <div class="chatbot-grid">
    <div
      v-for="bot in chatbots"
      :key="bot.id"
      class="chatbot-card"
    >
      <div class="card-content">
        <div class="card-header">
          <div class="title-with-icon">
            <Icon icon="mdi:robot-outline" class="bot-icon" />
            <h3>{{ bot.name }}</h3>
          </div>
        </div>
        <p class="greeting">
          <Icon icon="mdi:message-text-outline" class="greeting-icon" />
          {{ bot.greeting }}
        </p>
        <div class="rules-info" v-if="bot.rules && Object.keys(bot.rules).length">
          <Icon icon="mdi:book-outline" class="rules-icon" />
          {{ Object.keys(bot.rules).length }} rule{{ Object.keys(bot.rules).length > 1 ? 's' : '' }}
        </div>
      </div>
  
      <div class="card-actions">
        <button @click="$emit('test-chat', bot)" class="btn-test">
          <Icon icon="mdi:message-text" class="icon" />
          Test
        </button>
        <button
          @click="$emit('edit-chatbot', bot)"
          class="btn-edit"
        >
          <Icon icon="mdi:pencil-outline" class="icon" />
          Edit
        </button>
        <button
          @click="deleteChatbot(bot.id)"
          class="btn-delete"
        >
          <Icon icon="mdi:delete-outline" class="icon" />
          Delete
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue';

defineProps({
  chatbots: Array
})

async function deleteChatbot(id) {
  if (!confirm('Are you sure you want to delete this chatbot?')) return

  const response = await fetch(`/api/chatbots/${id}`, { method: 'DELETE' })
  if (response.ok) {
    chatbots.value = chatbots.value.filter(bot => bot.id !== id)
  } else {
    alert('Error deleting chatbot.')
  }
}
</script>

<style scoped>
.chatbot-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 24px;
}

.chatbot-card {
  background-color: white;
  border: 1px solid #e5e7eb;
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.2s;
  box-shadow: 0 1px 3px 0 rgba(0, 0, 0, 0.1);
}

.chatbot-card:hover {
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  transform: translateY(-2px);
  border-color: #4f46e5;
}

.card-content {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: start;
  margin-bottom: 12px;
}

.card-header h3 {
  font-size: 1.25rem;
  font-weight: 600;
  color: #1f2937;
  margin: 0;
  word-break: break-word;
}

.title-with-icon {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
}

.bot-icon {
  width: 24px;
  height: 24px;
  color: #4f46e5;
  flex-shrink: 0;
}

.greeting {
  display: flex;
  align-items: start;
  gap: 8px;
  color: #6b7280;
  font-size: 0.875rem;
  line-height: 1.5;
  margin: 0 0 12px 0;
}

.greeting-icon {
  width: 18px;
  height: 18px;
  flex-shrink: 0;
  margin-top: 2px;
  color: #9ca3af;
}

.rules-info {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #4f46e5;
  font-size: 0.75rem;
  font-weight: 500;
}

.rules-icon {
  width: 16px;
  height: 16px;
}

.card-actions {
  display: flex;
  border-top: 1px solid #e5e7eb;
  background-color: #f9fafb;
}

.card-actions button {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 12px;
  border: none;
  background: transparent;
  font-weight: 500;
  font-size: 0.875rem;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-test {
  color: #7c3aed;
  border-right: 1px solid #e5e7eb;
}

.btn-test:hover {
  background-color: #f5f3ff;
  color: #6d28d9;
}

.btn-edit {
  color: #4f46e5;
  border-right: 1px solid #e5e7eb;
}

.btn-edit:hover {
  background-color: #eef2ff;
  color: #4338ca;
}

.icon {
  width: 20px;
  height: 20px;
}

.btn-delete {
  color: #dc2626;
}

.btn-delete:hover {
  background-color: #fef2f2;
  color: #b91c1c;
}

@media (max-width: 768px) {
  .chatbot-grid {
    grid-template-columns: 1fr;
  }
}
</style>
