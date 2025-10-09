require 'rails_helper'

describe "PUT /update", type: :request do
  context 'successfuly' do
    it 'when the user is the owner of the chatbot' do
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(user_a, scope: :user)

      put api_chatbot_path(bot_a), params: { chatbot: { name: 'updated bot' } }

      expect(response).to have_http_status(:ok)
      expect(bot_a.reload.name).to eq('updated bot')
    end

    it 'when the admin is not the owner of the chatbot' do
      admin =  create(:user, role: :admin)
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(admin, scope: :user)

      put api_chatbot_path(bot_a), params: { chatbot: { name: 'updated bot' } }

      expect(response).to have_http_status(:ok)
      expect(bot_a.reload.name).to eq('updated bot')
    end
  end

  context 'unsuccessful' do
    it 'when the user is not the owner of the chatbot' do
      user_a = create(:user, role: :user)
      user_b = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      bot_b = create(:chatbot, user: user_b)

      login_as(user_a, scope: :user)
      put api_chatbot_path(bot_b), params: { chatbot: { name: 'updated bot' } }

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:forbidden)
      expect(json_response['error']).to eq('Forbidden. You do not own this chatbot.')
      expect(bot_a.reload.name).not_to eq('updated bot')
    end

    it 'when invalid params' do
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(user_a, scope: :user)

      put api_chatbot_path(bot_a), params: { chatbot: { name: '' } }

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response).to include("Name can't be blank")
    end

    it "when chatbot doesn't exist" do
      user_a = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      login_as(user_a, scope: :user)

      put api_chatbot_path(9999), params: { chatbot: { name: 'updated bot' } }

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:not_found)
      expect(json_response['error']).to eq("Chatbot not found")
    end
  end
end
