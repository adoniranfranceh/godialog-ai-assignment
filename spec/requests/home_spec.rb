require 'rails_helper'

describe "User access home", type: :request do
  context 'successfuly' do
    it 'when the user is logged' do
      user = create(:user, role: :user)
      login_as(user, scope: :user)

      get root_path

      expect(response).to have_http_status(:ok)
    end
  end

  context 'unsuccessful' do
    it 'when the user is not logged' do
      user = create(:user, role: :user)

      get root_path

      expect(response).to have_http_status(:redirect)
    end
  end
end
