require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'
  resources :products
  get "up" => "rails/health#show", as: :rails_health_check

  get '/cart', to: 'carts#show'
  post '/cart', to: 'cart_items#create'
  post '/cart/add_item', to: 'cart_items#update'
  delete '/cart/:product_id', to: 'cart_items#destroy'

  root "rails/health#show"
end
