FactoryBot.define do
  factory :chatbot do
    sequence(:name) { |n| "Bot #{n}" }
    greeting { "Hello! I am a test bot." }
    rules { { "hi" => "Hello there!", "bye" => "See ya!" } }

    association :user
  end
end
