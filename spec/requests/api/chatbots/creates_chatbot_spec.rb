require 'rails_helper'

describe "POST /create", type: :request do
  let(:valid_params) do
    {
      chatbot: {
        name: "New Bot",
        greeting: "Hello",
        rules: { "q" => "a" }
      }
    }
  end

  context 'successfuly' do
    it 'when creates a new chatbot with valid params' do
      user_a = create(:user, role: :user)
      login_as(user_a, scope: :user)

      post api_chatbots_path, params: valid_params

      json_response = JSON.parse(response.body)
      expect(Chatbot.count).to eq(1)
      expect(response).to have_http_status(:created)
      expect(json_response['name']).to eq("New Bot")
      expect(json_response['greeting']).to eq("Hello")
      expect(json_response['rules']).to eq("q" => "a")

      expect(Chatbot.last.user).to eq(user_a)
    end
  end

  context 'unsuccessful' do
    it 'when not logged in' do
      user_a = create(:user, role: :user)

      post api_chatbots_path, params: valid_params

      expect(Chatbot.count).to eq(0)
      expect(response).to have_http_status(:redirect)
    end

    it 'when invalid params' do
      invalid_params = {
        chatbot: {
          name: nil,
          greeting: "Just the test without name",
          rules: { "q" => "a" }
        }
      }
      user_a = create(:user, role: :user)
      login_as(user_a, scope: :user)

      post api_chatbots_path, params: invalid_params

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response).to include("Name can't be blank")
    end
  end
end
