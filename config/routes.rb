Rails.application.routes.draw do
  devise_for :users
  root "home#index"

   namespace :api do
    resources :chatbots, only: %i[index show create update destroy]
  end
end
