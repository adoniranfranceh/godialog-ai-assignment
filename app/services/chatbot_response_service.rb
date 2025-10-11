class ChatbotResponseService
  attr_reader :chatbot

  CACHE_TTL = 5.minutes

  def initialize(chatbot)
    @chatbot = chatbot
  end

  def generate(message)
    normalized = normalize_message(message)

    response = find_exact_match(normalized)
    return response if response

    response = find_partial_match(normalized)
    return response if response

    default_response
  end

  private

  def normalize_message(message)
    I18n.transliterate(message.strip.downcase)
        .gsub(/[^\w\s]/, "")
        .squeeze(" ")
        .strip
  end

  def find_exact_match(normalized)
    rules[normalized]
  end

  def find_partial_match(normalized)
    rules.to_h.find { |key, _| normalized.include?(key.to_s) }&.last
  end

  def rules
    Rails.cache.fetch(cache_key, expires_in: CACHE_TTL) do
      chatbot.rules || {}
    end
  end

  def cache_key
    "chatbot:#{chatbot.id}:rules:#{chatbot.updated_at.to_i}"
  end

  def default_response
    [
      "Sorry, I don't understand!",
      "I'm not sure what you mean. Can you rephrase?",
      "Hmm, I don't have an answer for that yet.",
      "That's interesting! But I need more information."
    ].sample
  end
end
