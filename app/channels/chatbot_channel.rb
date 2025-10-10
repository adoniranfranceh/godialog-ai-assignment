class ChatbotChannel < ApplicationCable::Channel
  def subscribed
    chatbot = Chatbot.find_by(id: params[:chatbot_id])
    reject unless chatbot
    stream_for chatbot
  end

  def unsubscribed
    stop_all_streams
  end

  def receive(data)
    chatbot = Chatbot.find_by(id: params[:chatbot_id])
    return unless chatbot

    message = data["message"]
    user_name = data["user_name"].presence || "Anonymous"

    ChatbotChannel.broadcast_to(chatbot, {
      type: "user_message",
      message: message,
      user_name: user_name,
      timestamp: Time.current.iso8601
    })

    response = process_bot_response(chatbot, message)

    ChatbotChannel.broadcast_to(chatbot, {
      type: "bot_message",
      message: response,
      timestamp: Time.current.iso8601
    })
  end

  private

  def process_bot_response(chatbot, message)
    normalized_message = message.strip.downcase
    chatbot.rules[normalized_message]|| "Sorry, I don't understand!"
  end
end
