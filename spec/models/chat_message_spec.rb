require 'rails_helper'

RSpec.describe ChatMessage, type: :model do
  let!(:chatbot) { create(:chatbot) }
  let(:valid_attributes) { { chatbot:, content: "Test message", user_name: "John Doe", message_type: :user } }

  describe 'Associations' do
    it 'belongs to a chatbot' do
      association = described_class.reflect_on_association(:chatbot)

      expect(association.macro).to eq :belongs_to
    end
  end

  describe '.valid' do
    it 'is valid with valid attributes' do
      message = build(:chat_message, **valid_attributes)

      expect(message).to be_valid
    end

    it 'is invalid without content' do
      message = build(:chat_message, **valid_attributes, content: nil)

      expect(message).not_to be_valid
      expect(message.errors[:content]).to include("can't be blank")
    end

    it 'is invalid without a user_name' do
      message = build(:chat_message, **valid_attributes, user_name: nil)

      expect(message).not_to be_valid
      expect(message.errors[:user_name]).to include("can't be blank")
    end

    it 'is invalid without a message_type' do
      message = build(:chat_message, **valid_attributes, message_type: nil)

      expect(message).not_to be_valid
      expect(message.errors[:message_type]).to include("can't be blank")
    end

    it 'is invalid without a chatbot' do
      message = build(:chat_message, **valid_attributes, chatbot: nil)

      expect(message).not_to be_valid
      expect(message.errors[:chatbot]).to include('must exist')
    end
  end

  describe 'Enum message_type' do
    it 'defines message_type correctly with custom values' do
      expect(ChatMessage.message_types).to eq({ "user" => 5, "bot" => 10, "system" => 15 })
    end

    it 'allows setting message_type via symbol' do
      message = create(:chat_message, message_type: :bot, chatbot:)

      expect(message.bot?).to be true
      expect(message.message_type).to eq('bot')
    end
  end

  describe 'Scopes' do
    let(:other_chatbot) { create(:chatbot) }

    before do
      @msg1 = create(:chat_message, chatbot:)
      @msg2 = create(:chat_message, chatbot:)
      @msg3 = create(:chat_message, chatbot:)

      create(:chat_message, chatbot: other_chatbot)

      60.times { create(:chat_message, chatbot:) }
    end

    describe '.recent' do
      it 'returns the 50 most recent messages' do
        expect(ChatMessage.recent.count).to eq(50)
        expect(ChatMessage.recent.first).to be_present
      end
    end

    describe '.before_id' do
      it 'returns messages with ID less than the given ID' do
        result = ChatMessage.before_id(@msg3.id)

        expect(result).to include(@msg1, @msg2)
        expect(result).not_to include(@msg3)
      end

      it 'returns all messages when ID is nil' do
        expect(ChatMessage.before_id(nil).count).to eq(ChatMessage.count)
      end
    end
  end
end
