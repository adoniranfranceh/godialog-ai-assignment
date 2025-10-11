require 'rails_helper'

RSpec.describe ChatbotResponseService, type: :service do
  let(:chatbot) do
    instance_double(
      'Chatbot',
      id: 1,
      rules: rules_data,
      updated_at: Time.zone.parse('2025-10-10 10:00:00')
    )
  end

  let(:rules_data) do
    {
      "hello" => "I am your virtual chat assistant.",
      "order" => "Your order will be processed shortly."
    }
  end

  subject(:service) { described_class.new(chatbot) }

  around do |example|
    Rails.cache.clear
    example.run
  end

  describe '#initialize' do
    it 'sets the chatbot instance variable' do
      expect(service.chatbot).to eq(chatbot)
    end
  end

  describe 'Private methods' do
    describe '#normalize_message' do
      it 'strips whitespace, downcases, and removes punctuation' do
        message = "  Hello, what's u name?? !!  "
        normalized = service.send(:normalize_message, message)
        expect(normalized).to eq("hello whats u name")
      end

      it 'returns empty string if only punctuation/spaces' do
        message = "   , . ! ? "
        normalized = service.send(:normalize_message, message)
        expect(normalized).to eq("")
      end

      it 'removes accents' do
        message = "Olá, como você está?"
        expect(service.send(:normalize_message, message)).to eq("ola como voce esta")
      end
    end

    describe '#rules' do
      around do |example|
        original_cache = Rails.cache
        Rails.cache = ActiveSupport::Cache::MemoryStore.new
        example.run
      end

      let(:cache_key) { "chatbot:1:rules:#{chatbot.updated_at.to_i}" }

      it 'fetches rules from cache with correct key' do
        expect(chatbot).to receive(:rules).once.and_return(rules_data)
        expect(Rails.cache).to receive(:fetch).with(
          cache_key,
          hash_including(expires_in: ChatbotResponseService::CACHE_TTL)
        ).and_call_original

        service.send(:rules)
      end

      it 'returns cached rules on subsequent calls without re-fetching rules' do
        expect(chatbot).to receive(:rules).once.and_return(rules_data)
        service.send(:rules)

        expect(chatbot).not_to receive(:rules)
        service.send(:rules)
      end
    end

    describe '#default_response' do
      it 'returns one of the default responses' do
        default_responses = [
          "Sorry, I don't understand!",
          "I'm not sure what you mean. Can you rephrase?",
          "Hmm, I don't have an answer for that yet.",
          "That's interesting! But I need more information."
        ]
        expect(default_responses).to include(service.send(:default_response))
      end
    end
  end

  describe '#generate' do
    before do
      allow(service).to receive(:rules).and_return(rules_data)
    end

    context 'when an exact match is found' do
      it 'returns exact match ignoring case/punctuation' do
        message = "  Hello, what's your name?  "
        expect(service.generate(message)).to eq("I am your virtual chat assistant.")
      end
    end

    context 'when no exact match but partial match exists' do
      it 'returns partial match response' do
        message = "I would like to know about my order, please."
        expect(service.generate(message)).to eq("Your order will be processed shortly.")
      end

      it 'is case and punctuation insensitive' do
        message = "What is the status of my ORDER???"
        expect(service.generate(message)).to eq("Your order will be processed shortly.")
      end
    end

    context 'when no match found' do
      it 'returns one of the default responses' do
        message = "Unanswered questions, completely disconnected."
        default_responses = [
          "Sorry, I don't understand!",
          "I'm not sure what you mean. Can you rephrase?",
          "Hmm, I don't have an answer for that yet.",
          "That's interesting! But I need more information."
        ]
        expect(default_responses).to include(service.generate(message))
      end
    end
  end
end
