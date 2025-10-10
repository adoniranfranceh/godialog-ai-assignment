class Chatbot < ApplicationRecord
  belongs_to :user

  has_many :chat_messages, dependent: :destroy

  validates :name, :greeting, presence: true
end
