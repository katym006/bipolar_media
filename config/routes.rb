Rails.application.routes.draw do
  devise_for :users

  namespace :admin do
    root to: "dashboard#show"
  end

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :mood_entries, only: :create
    end
  end

  resources :mood_entries
  resources :articles
  resources :screening_tests
  resources :specialists
  resources :newsletter_subscriptions, only: :create
  get "about", to: "home#about", as: :about
  root "home#index"
end
