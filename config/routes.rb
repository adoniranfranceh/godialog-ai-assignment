Rails.application.routes.draw do
  mount ActionCable.server => "/cable"
  devise_for :users
  root "home#index"

   namespace :api do
    resources :chatbots, only: %i[index show create update destroy]
  end
end
