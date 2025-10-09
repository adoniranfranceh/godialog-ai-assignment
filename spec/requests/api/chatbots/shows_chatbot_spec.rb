require 'rails_helper'

describe "GET /show", type: :request do
  context 'successfuly' do
    it 'when the user is the owner of the chatbot' do
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(user_a, scope: :user)

      get api_chatbot_path(bot_a)

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(json_response).to eq(bot_a.as_json)
    end

    it 'when the admin is not the owner of the chatbot' do
      admin =  create(:user, role: :admin)
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(admin, scope: :user)

      get api_chatbot_path(bot_a)

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(json_response).to eq(bot_a.as_json)
    end
  end

  context 'unsuccessful' do
    it 'when the user is not the owner of the chatbot' do
      user_a = create(:user, role: :user)
      user_b = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      bot_b = create(:chatbot, user: user_b)

      login_as(user_a, scope: :user)
      get api_chatbot_path(bot_b)

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:forbidden)
      expect(json_response['error']).to eq('Forbidden. You do not own this chatbot.')
    end

    it "when chatbot doesn't exist" do
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(user_a, scope: :user)

      get api_chatbot_path(9999)

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:not_found)
      expect(json_response['error']).to eq("Chatbot not found")
    end
  end
end
