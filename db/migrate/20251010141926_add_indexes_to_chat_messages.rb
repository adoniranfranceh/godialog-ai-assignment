class AddIndexesToChatMessages < ActiveRecord::Migration[8.0]
  def change
    add_index :chat_messages, [ :chatbot_id, :created_at ]
    add_index :chat_messages, [ :chatbot_id, :id ], order: { id: :desc }
  end
end
