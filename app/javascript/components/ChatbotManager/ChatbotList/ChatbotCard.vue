<template>
  <div class="chatbot-card">
    <div class="card-content">
      <div class="card-header">
        <div class="title-with-icon">
          <Icon icon="mdi:robot-outline" class="bot-icon" />
          <h3>{{ chatbot.name }}</h3>
        </div>
      </div>
      <p class="greeting">
        <Icon icon="mdi:message-text-outline" class="greeting-icon" />
        {{ chatbot.greeting }}
      </p>
      <div class="rules-info" v-if="chatbot.rules && Object.keys(chatbot.rules).length">
        <Icon icon="mdi:book-outline" class="rules-icon" />
        {{ Object.keys(chatbot.rules).length }} rule{{ Object.keys(chatbot.rules).length > 1 ? 's' : '' }}
      </div>
    </div>

    <ChatbotCardActions
      @test-chat="$emit('test-chat')"
      @edit-chatbot="$emit('edit-chatbot')"
      @delete-chat="$emit('delete-chat')"
    />
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue';
import ChatbotCardActions from './ChatbotCardActions.vue';

defineProps({
  chatbot: {
    type: Object,
    required: true
  }
});
</script>

<style scoped>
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
</style>
