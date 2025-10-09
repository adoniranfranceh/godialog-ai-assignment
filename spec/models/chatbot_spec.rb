require 'rails_helper'

RSpec.describe Chatbot, type: :model do
  let(:user) { create(:user) }

  describe 'Associations' do
    it 'belongs to a user' do
      association = described_class.reflect_on_association(:user)
      expect(association.macro).to eq :belongs_to
    end
  end

  describe '.valid' do
    let(:valid_chatbot) { build(:chatbot, user:) }

    it 'is invalid without a name' do
      chatbot = build(:chatbot, name: nil, user:)

      expect(chatbot).not_to be_valid
      expect(chatbot.errors[:name]).to include("can't be blank")
    end

    it 'is invalid without a greeting' do 
      chatbot = build(:chatbot, greeting: nil, user:)

      expect(chatbot).not_to be_valid
      expect(chatbot.errors[:greeting]).to include("can't be blank")
    end

    it 'is invalid without a user' do
      chatbot = build(:chatbot, user: nil)

      expect(chatbot).not_to be_valid
      expect(chatbot.errors[:user]).to include('must exist')
    end
  end

  describe 'Rules field (rules:jsonb)' do
    it 'is valid even with an empty hash' do
      chatbot = build(:chatbot, user:, rules: {})

      expect(chatbot).to be_valid
    end

    it 'retrieves complex data in JSONB' do
      rules_data = { "hello" => "Hi!", "bye" => "Goodbye!" }
      chatbot = create(:chatbot, user:, rules: rules_data)

      expect(chatbot.rules).to be_a(Hash)
      expect(chatbot.rules["hello"]).to eq("Hi!")
    end
  end

  it 'must be valid with valid attributes' do
    chatbot = build(:chatbot, user:)
    expect(chatbot).to be_valid
  end
end
