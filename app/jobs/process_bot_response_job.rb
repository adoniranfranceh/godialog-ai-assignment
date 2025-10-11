class ProcessBotResponseJob < ApplicationJob
  queue_as :chatbot_responses

  retry_on StandardError, attempts: 3

  def perform(chatbot_id:, greeting: false, message_content: nil)
    chatbot = Chatbot.find_by(id: chatbot_id)

    return unless chatbot

    response = if greeting
      generate_greeting(chatbot)
    else
      generate_response(chatbot, message_content)
    end

    simulate_typing_delay

    bot_message = create_bot_message(chatbot, response)
    broadcast_response(chatbot, bot_message)
  end

  private

  def generate_greeting(chatbot)
    chatbot.greeting.presence
  end

  def generate_response(chatbot, message)
    ChatbotResponseService.new(chatbot).generate(message)
  end

  def simulate_typing_delay
    sleep(rand(0.5..1.5))
  end

  def create_bot_message(chatbot, response)
    chatbot.chat_messages.create!(
      content: response,
      message_type: "bot",
      user_name: chatbot.name,
    )
  end

  def broadcast_response(chatbot, bot_message)
    ChatbotChannel.broadcast_to(
      chatbot,
      ChatMessageSerializer.new(bot_message).as_json
    )
  end
end
