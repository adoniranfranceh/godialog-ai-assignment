FactoryBot.define do
  factory :chat_message do
    chatbot { nil }
    user_name { "guest@friend.com" }
    content { "Hello!" }
    message_type { :user }
  end
end
