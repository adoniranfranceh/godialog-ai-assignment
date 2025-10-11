<template>
  <div class="chatbot-grid">
    <ChatbotCard
      v-for="chatbot in chatbots"
      :chatbot="chatbot"
      :key="chatbot.id"
      class="chatbot-card"
      @edit-chatbot="$emit('edit-chatbot', chatbot)"
      @test-chat="$emit('test-chat', chatbot)"
      @delete-chat="$emit('delete-chat', chatbot.id)"
    />
  </div>
</template>

<script setup>
import ChatbotCard from './ChatbotCard.vue';

defineProps({
  chatbots: Array
})
</script>

<style scoped>
.chatbot-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 24px;
}

@media (max-width: 768px) {
  .chatbot-grid {
    grid-template-columns: 1fr;
  }
}
</style>
