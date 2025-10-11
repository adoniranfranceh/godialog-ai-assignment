<template>
  <div class="card-actions">
    <button @click="$emit('test-chat')" class="btn-test">
      <Icon icon="mdi:message-text" class="icon" />
      Test
    </button>
    <button
      @click="$emit('edit-chatbot')"
      class="btn-edit"
    >
      <Icon icon="mdi:pencil-outline" class="icon" />
      Edit
    </button>
    <button
      @click="$emit('delete-chat')"
      class="btn-delete"
    >
      <Icon icon="mdi:delete-outline" class="icon" />
      Delete
    </button>
  </div>
</template>

<script setup>
import { Icon } from '@iconify/vue';
</script>

<style scoped>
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
</style>
