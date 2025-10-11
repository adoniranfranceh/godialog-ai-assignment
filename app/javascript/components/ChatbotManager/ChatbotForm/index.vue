<template>
  <BackButton :disable="isSubmitting" @back="$emit('back')" />
  <form @submit.prevent="handleSubmit" class="chatbot-form">
    <FormHeader :is-new="isNew" />

    <div class="form-content">
      <FormInput
        id="name"
        v-model="formData.name"
        label="Chatbot Name"
        placeholder="Enter chatbot name"
        required
      />

      <FormInput
        id="greeting"
        v-model="formData.greeting"
        label="Greeting Message"
        placeholder="Enter greeting message"
        required
      />

      <JsonEditor
        v-model="formData.rules"
        @error="handleJsonError"
      />

      <FormActions
        :is-submitting="isSubmitting"
        :has-error="!!jsonError"
        @cancel="$emit('cancel')"
      />
    </div>
  </form>
</template>

<script setup>
import { ref, computed } from 'vue'
import FormHeader from './FormHeader.vue'
import FormInput from './FormInput.vue'
import JsonEditor from './JsonEditor.vue'
import FormActions from './FormActions.vue'
import { useChatbotApi } from '../../../composables/useChatbotApi'
import BackButton from '../../ui/BackButton.vue'

const props = defineProps({
  chatbot: {
    type: [Object, String],
    default: ''
  }
})

const emit = defineEmits(['saved', 'cancel', 'back']);

const isNew = computed(() => props.chatbot === '' || !props.chatbot?.id)

const formData = ref({
  id: props.chatbot?.id,
  name: props.chatbot?.name || '',
  greeting: props.chatbot?.greeting || '',
  rules: props.chatbot?.rules || {}
})

const jsonError = ref('')
const isSubmitting = ref(false)

const { saveChatbot } = useChatbotApi()

const handleJsonError = (error) => {
  jsonError.value = error
}

const handleSubmit = async () => {
  if (jsonError.value) return

  isSubmitting.value = true

  const wasNew = isNew.value;

  try {
    const dataSaved = await saveChatbot(formData.value)

    const successMessage = wasNew
      ? 'Chatbot created successfully!'
      : 'Chatbot updated successfully!';

    emit('saved', { data: dataSaved, message: successMessage });

  } catch (error) {
    console.error('Save error:', error)
    alert(`Failed to save chatbot: ${error.message}`);
  } finally {
    isSubmitting.value = false
  }
}
</script>

<style scoped>
.chatbot-form {
  margin: 20px auto;
  padding: 24px;
  border: 1px solid #e5e7eb;
  border-radius: 12px;
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  background-color: white;
  max-width: 700px;
  width: 100%;
}

.form-content {
  display: flex;
  flex-direction: column;
  gap: 20px;
}
</style>
