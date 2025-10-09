class Chatbot < ApplicationRecord
  belongs_to :user

  validates :name, :greeting, presence: true
end
