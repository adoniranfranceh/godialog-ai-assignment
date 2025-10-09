<template>
  <form @submit.prevent="save">
    <h3>
      {{ isNew ? 'New Chatbot' : 'Edit Chatbot' }}
    </h3>

    <div>
      <input 
        v-model="localChatbot.name" 
        placeholder="Chatbot name" 
        required
      />

      <input 
        v-model="localChatbot.greeting" 
        placeholder="Greeting message" 
        required
      />

      <textarea 
        v-model="rulesInput" 
        placeholder='Rules (JSON - e.g. {"hello": "Hi there!", "bye": "See ya!"})' 
        rows="6"
      ></textarea>
      
      <div>
        <button 
          type="submit"
        >
          Save
        </button>

        <button 
          type="button" 
          @click="$emit('cancel')"
        >
          Cancel
        </button>
      </div>
    </div>
  </form>
</template>

<script setup>
import { ref, watch } from 'vue'

const props = defineProps({
  chatbot: {
    type: [Object, String],
    default: ''
  }
})

const emit = defineEmits(['saved', 'cancel'])

const isNew = props.chatbot === '' || !props.chatbot?.id

const localChatbot = ref(
  isNew
    ? { name: '', greeting: '', rules: {} }
    : { ...props.chatbot }
)

const rulesInput = ref(JSON.stringify(localChatbot.value.rules || {}, null, 2))

watch(
  () => localChatbot.value.rules,
  (newRules) => {
    rulesInput.value = JSON.stringify(newRules || {}, null, 2)
  }
)

const save = async () => {
  try {
    const rulesString = rulesInput.value?.trim() || '{}'

    const normalizedJson = rulesString.replace(/('|\")?([a-zA-Z0-9_]+)('|\")?\s*:/g, '"$2":')

    const parsedRules = JSON.parse(normalizedJson)
    localChatbot.value.rules = parsedRules

    const isEditing = !!localChatbot.value.id
    const url = isEditing
      ? `/api/chatbots/${localChatbot.value.id}`
      : '/api/chatbots'
    const method = isEditing ? 'PATCH' : 'POST'

    const payload = {
      chatbot: {
        name: localChatbot.value.name,
        greeting: localChatbot.value.greeting,
        rules: localChatbot.value.rules
      }
    }

    const response = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    })

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}))
      throw new Error(errorData.error || response.statusText)
    }

    emit('saved')
  } catch (error) {
    console.error('Save error:', error)
    alert(
      `Failed to save chatbot: ${error.message}.\n` +
      'Please check the JSON syntax in the rules field (use double quotes, e.g. {"key": "value"}).'
    )
  }
}
</script>
