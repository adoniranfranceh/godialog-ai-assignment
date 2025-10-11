class ChatMessageSerializer
  attr_reader :message

  def initialize(message)
    @message = message
  end

  def as_json
    {
      id: message.id,
      type: message_type,
      content: message.content,
      user_name: message.user_name,
      timestamp: message.created_at.iso8601
    }
  end

  private

  def message_type
    "#{message.message_type}_message"
  end
end
