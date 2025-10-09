<template>
  <div class="form-group">
    <label for="rules">
      <Icon icon="mdi:code-json" class="label-icon" />
      Rules (JSON)
      <JsonValidationBadge :error="jsonError" :has-content="!!rulesString" />
    </label>
    <div 
      ref="editorContainer" 
      class="code-editor"
      :class="{ 'has-error': jsonError }"
    ></div>
    <JsonErrorMessage v-if="jsonError" :error="jsonError" />
    <div class="help-text">
      <Icon icon="mdi:information-outline" class="help-icon" />
      Example: {"hello": "Hi there!", "bye": "Goodbye!"}
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, watch } from 'vue'
import { Icon } from '@iconify/vue'
import { EditorView, basicSetup } from 'codemirror'
import { json, jsonParseLinter } from '@codemirror/lang-json'
import { linter, lintGutter } from '@codemirror/lint'
import { oneDark } from '@codemirror/theme-one-dark'
import JsonValidationBadge from './JsonValidationBadge.vue'
import JsonErrorMessage from './JsonErrorMessage.vue'

const props = defineProps({
  modelValue: {
    type: Object,
    default: () => ({})
  }
})

const emit = defineEmits(['update:modelValue', 'error'])

const editorContainer = ref(null)
const rulesString = ref(JSON.stringify(props.modelValue, null, 2))
const jsonError = ref('')
let editorView = null

const validateJSON = (value) => {
  try {
    if (!value.trim()) {
      jsonError.value = ''
      emit('error', '')
      return true
    }
    const parsed = JSON.parse(value)
    jsonError.value = ''
    emit('error', '')
    emit('update:modelValue', parsed)
    return true
  } catch (error) {
    jsonError.value = error.message
    emit('error', error.message)
    return false
  }
}

onMounted(() => {
  if (!editorContainer.value) return

  editorView = new EditorView({
    doc: rulesString.value,
    extensions: [
      basicSetup,
      json(),
      linter(jsonParseLinter()),
      lintGutter(),
      oneDark,
      EditorView.updateListener.of((update) => {
        if (update.docChanged) {
          const value = update.state.doc.toString()
          rulesString.value = value
          validateJSON(value)
        }
      }),
      EditorView.theme({
        '&': {
          fontSize: '14px',
          border: '1px solid #d1d5db',
          borderRadius: '8px',
          overflow: 'hidden'
        },
        '.cm-content': {
          fontFamily: '"Fira Code", "Consolas", monospace',
          minHeight: '150px',
          padding: '8px 0'
        },
        '.cm-gutters': {
          borderRight: '1px solid #374151'
        }
      })
    ],
    parent: editorContainer.value
  })
})

onUnmounted(() => {
  if (editorView) {
    editorView.destroy()
  }
})

watch(() => props.modelValue, (newValue) => {
  const newString = JSON.stringify(newValue, null, 2)
  if (newString !== rulesString.value && editorView) {
    editorView.dispatch({
      changes: {
        from: 0,
        to: editorView.state.doc.length,
        insert: newString
      }
    })
  }
}, { deep: true })
</script>

<style scoped>
.form-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-weight: 600;
  color: #374151;
  font-size: 0.875rem;
}

.label-icon {
  width: 16px;
  height: 16px;
  color: #6b7280;
}

.code-editor {
  border-radius: 8px;
  overflow: hidden;
  transition: border-color 0.2s;
}

.code-editor.has-error {
  border: 2px solid #dc2626;
}

.help-text {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 0.75rem;
  color: #6b7280;
  font-family: monospace;
}

.help-icon {
  width: 14px;
  height: 14px;
  flex-shrink: 0;
}
</style>
