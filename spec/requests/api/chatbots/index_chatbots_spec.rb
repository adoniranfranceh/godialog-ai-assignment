require 'rails_helper'

describe "GET /index", type: :request do
  context 'when logged in as Admin' do
    it 'returns all chatbots' do
      admin = create(:user, role: :admin)
      user_a = create(:user, role: :user)
      user_b = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      bot_b = create(:chatbot, user: user_b)
      login_as(admin, scope: :user)

      get api_chatbots_path

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(json_response.size).to eq(2)
    end
  end

  context 'when logged in as standard user' do
    it "returns only the logged-in user's chatbots" do
      user_a = create(:user, role: :user)
      user_b = create(:user, role: :user)
      bot_a = create(:chatbot, user: user_a)
      bot_b = create(:chatbot, user: user_b)

      login_as(user_a, scope: :user)

      get api_chatbots_path

      json_response = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(json_response.size).to eq(user_a.chatbots.count)
      expect(json_response.map { |b| b['id'] }).to include(bot_a.id)
      expect(json_response.map { |b| b['id'] }).not_to include(bot_b.id)
    end
  end

  context 'when not logged in' do
    it 'redirects to login' do
      get api_chatbots_path

      expect(response).to have_http_status(:redirect)
    end
  end
end
