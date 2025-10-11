require 'rails_helper'

RSpec.describe ProcessBotResponseJob, type: :job do
  include ActiveJob::TestHelper

  let(:chatbot) do
    instance_double(
      'Chatbot',
      id: 7,
      name: 'BotTest',
      greeting: 'Hello!!!',
      chat_messages: double('Association', create!: bot_message)
    )
  end

  let(:bot_message) do
    instance_double('ChatMessage', id: 600, content: 'Mocked response.')
  end

  let(:serializer) { instance_double('ChatMessageSerializer', as_json: { id: 600, type: 'bot_message' }) }

  before do
    allow(subject).to receive(:simulate_typing_delay)
    allow(Chatbot).to receive(:find_by).with(id: 7).and_return(chatbot)
    allow(ChatMessageSerializer).to receive(:new).with(bot_message).and_return(serializer)
  end

  after { clear_enqueued_jobs }

  context 'when is a welcome message' do
    let(:perform_job) { described_class.perform_now(chatbot_id: 7, greeting: true) }

    it 'calls #generate_greeting and persists the message' do
      expect(ChatbotResponseService).not_to receive(:new)

      expect(chatbot.chat_messages).to receive(:create!).with(
        content: chatbot.greeting,
        message_type: 'bot',
        user_name: 'BotTest'
      ).and_return(bot_message)

      perform_job
    end

    it 'broadcasting the message to the correct channel' do
      expect(ChatbotChannel).to receive(:broadcast_to).with(chatbot, serializer.as_json)
      perform_job
    end
  end

  context 'when it is a reply to a user message' do
    let(:user_message) { 'I want a promotion.' }
    let(:bot_response) { "Sure, here's your promotion." }
    let(:response_service) { instance_double('ChatbotResponseService', generate: bot_response) }

    before do
      allow(ChatbotResponseService).to receive(:new).with(chatbot).and_return(response_service)
    end

    let(:perform_job) { described_class.perform_now(chatbot_id: 7, message_content: user_message) }

    it 'calls the ChatbotResponseService with the message content' do
      expect(ChatbotResponseService).to receive(:new).with(chatbot).and_return(response_service)
      expect(response_service).to receive(:generate).with(user_message).and_return(bot_response)

      perform_job
    end

    it 'the service response persists' do
      expect(chatbot.chat_messages).to receive(:create!).with(
        content: bot_response,
        message_type: 'bot',
        user_name: 'BotTest'
      ).and_return(bot_message)

      perform_job
    end

    it 'broadcasts the bot response' do
      expect(ChatbotChannel).to receive(:broadcast_to).with(chatbot, serializer.as_json)
      perform_job
    end
  end
end
