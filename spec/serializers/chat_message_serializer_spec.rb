require 'rails_helper'

RSpec.describe ChatMessageSerializer, type: :serializer do
  let(:chat_message) do
    instance_double(
      'ChatMessage',
      id: 123,
      content: 'Hello, World!',
      user_name: 'System',
      message_type: 'bot',
      created_at: Time.zone.parse('2025-10-10 10:00:00 UTC')
    )
  end

  subject { described_class.new(chat_message) }

  describe '#as_json' do
    let(:result) { subject.as_json }

    it 'returns a hash with correct attributes' do
      expect(result).to include(
        id: 123,
        message: 'Hello, World!',
        user_name: 'System'
      )
    end

    it 'format the message_type correctly' do
      expect(result[:type]).to eq('bot_message')
    end

    it 'format timestamp ISO8601' do
      expected_timestamp = '2025-10-10T10:00:00Z'
      expect(result[:timestamp]).to eq(expected_timestamp)
    end
  end
end
