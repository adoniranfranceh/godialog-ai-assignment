class ChatMessage < ApplicationRecord
  belongs_to :chatbot

  validates :content, :user_name, :message_type, presence: true

  enum :message_type, { user: 5, bot: 10, system: 15 }

  scope :recent, -> { order(created_at: :desc).limit(50) }
  scope :for_chatbot, ->(chatbot_id) { where(chatbot_id:) }
  scope :before_id, ->(id) { where("id < ?", id) if id.present? }
end
