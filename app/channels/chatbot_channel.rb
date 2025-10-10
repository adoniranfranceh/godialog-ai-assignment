class ChatbotChannel < ApplicationCable::Channel
  MAX_MESSAGE_LENGTH = 1000
  HISTORY_PAGE_SIZE = 20

  def subscribed
    @chatbot = find_and_authorize_chatbot
    return reject unless @chatbot

    stream_for @chatbot
    handle_user_joined
  end

  def unsubscribed
    handle_user_left if @chatbot
    stop_all_streams
  end

  def receive(data)
    return unless @chatbot
    return unless valid_message?(data["message"])

    message = create_user_message(data["message"])
    broadcast_message(message)
    enqueue_bot_response(message)
  end

  def load_history(data)
    return unless @chatbot

    messages = fetch_history(data["before_id"])

    transmit({
      type: "history",
      messages: serialize_messages(messages),
      has_more: messages.size == HISTORY_PAGE_SIZE
    })
  end

  private

  def find_and_authorize_chatbot
    chatbot = Chatbot.find_by(id: params[:chatbot_id])
    return nil unless chatbot

    chatbot
  end

  def current_user_email
    @chatbot.user.email
  end

  def handle_user_joined
    create_and_broadcast_system_message("#{current_user_email} joined the chat")
    enqueue_greeting
  end

  def handle_user_left
    create_and_broadcast_system_message("#{current_user_email} left the chat")
  rescue => e
    Rails.logger.error("Error handling user left: #{e.message}")
  end

  def valid_message?(message)
    return false if message.blank?
    return false if message.length > MAX_MESSAGE_LENGTH

    true
  end

  def create_user_message(content)
    @chatbot.chat_messages.create!(
      content: content.strip,
      message_type: "user",
      user_name: current_user_email
    )
  end

  def create_system_message(content)
    @chatbot.chat_messages.create!(
      content: content,
      message_type: "system",
      user_name: "System"
    )
  end

  def broadcast_message(message)
    ChatbotChannel.broadcast_to(@chatbot, serialize_message(message))
  end

  def create_and_broadcast_system_message(content)
    message = create_system_message(content)
    broadcast_message(message)
  end

  def enqueue_bot_response(user_message)
    ProcessBotResponseJob.perform_later(
      chatbot_id: @chatbot.id,
      message_content: user_message.content
    )
  end

  def enqueue_greeting
    ProcessBotResponseJob.perform_later(
      chatbot_id: @chatbot.id,
      greeting: true
    )
  end

  def fetch_history(before_id)
    @chatbot.chat_messages
            .recent
            .before_id(before_id)
            .limit(HISTORY_PAGE_SIZE)
  end

  def serialize_message(message)
    ChatMessageSerializer.new(message).as_json
  end

  def serialize_messages(messages)
    messages.map { |m| serialize_message(m) }
  end
end
