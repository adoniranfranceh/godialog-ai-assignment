require "rails_helper"

RSpec.describe ChatbotChannel, type: :channel do
  let(:user) { create(:user, email: "user@example.com") }
  let(:chatbot) { create(:chatbot, user: user) }

  before do
    stub_connection
  end

  describe "#subscribed" do
    context "when chatbot exists" do
      it "confirms the subscription and streams for the chatbot" do
        subscribe(chatbot_id: chatbot.id)
        expect(subscription).to be_confirmed
        expect(subscription).to have_stream_for(chatbot)
      end

      it "creates a system message announcing the join and enqueues greeting" do
        allow(ProcessBotResponseJob).to receive(:perform_later)
        expect {
          subscribe(chatbot_id: chatbot.id)
        }.to change { chatbot.chat_messages.system.count }.by(1)
        expect(ProcessBotResponseJob).to have_received(:perform_later).with(hash_including(chatbot_id: chatbot.id, greeting: true))
      end
    end

    context "when chatbot does not exist" do
      it "rejects the subscription" do
        subscribe(chatbot_id: 999)
        expect(subscription).to be_rejected
      end
    end
  end

  describe "#receive" do
    before { subscribe(chatbot_id: chatbot.id) }

    it "creates a user message and enqueues bot response" do
      allow(ProcessBotResponseJob).to receive(:perform_later)

      expect {
        perform :receive, { "message" => "Hello!" }
      }.to change { chatbot.chat_messages.user.count }.by(1)

      expect(ProcessBotResponseJob).to have_received(:perform_later).with(
        hash_including(chatbot_id: chatbot.id, message_content: "Hello!")
      )
    end

    it "ignores blank messages" do
      expect {
        perform :receive, { "message" => "" }
      }.not_to change(ChatMessage, :count)
    end

    it "ignores messages that exceed max length" do
      long_message = "a" * (ChatbotChannel::MAX_MESSAGE_LENGTH + 1)
      expect {
        perform :receive, { "message" => long_message }
      }.not_to change(ChatMessage, :count)
    end
  end

  describe "#unsubscribed" do
    before { subscribe(chatbot_id: chatbot.id) }

    it "creates a system message announcing user left" do
      expect {
        unsubscribe
      }.to change { chatbot.chat_messages.system.count }.by(1)
    end
  end

  describe "#load_history" do
    before do
      subscribe(chatbot_id: chatbot.id)
      create_list(:chat_message, 25, chatbot: chatbot)
    end

    it "transmits a batch of messages with pagination info" do
      expect(subscription).to receive(:transmit).with(
        hash_including(:type, :messages, :has_more)
      )
      perform :load_history, { "before_id" => chatbot.chat_messages.last.id }
    end
  end

  describe "#valid_message?" do
    it "returns false for blank messages" do
      channel = described_class.new(connection, {})
      expect(channel.send(:valid_message?, "")).to be false
    end

    it "returns false for messages longer than MAX_MESSAGE_LENGTH" do
      channel = described_class.new(connection, {})
      expect(channel.send(:valid_message?, "a" * 2000)).to be false
    end

    it "returns true for normal messages" do
      channel = described_class.new(connection, {})
      expect(channel.send(:valid_message?, "Hello")).to be true
    end
  end
end
