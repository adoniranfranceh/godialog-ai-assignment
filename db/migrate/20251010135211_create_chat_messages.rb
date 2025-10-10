class CreateChatMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_messages do |t|
      t.references :chatbot, null: false, foreign_key: true
      t.string :user_name, null: false
      t.text :content, null: false
      t.integer :message_type, null: false

      t.timestamps
    end
  end
end
