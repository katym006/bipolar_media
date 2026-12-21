Rails.application.routes.draw do
  if Rails.env.development?
    constraints ->(request) { request.local? && %w[localhost 127.0.0.1 [::1]].include?(request.host) } do
      mount LetterOpenerWeb::Engine, at: "/letter_opener"
    end
  end

  devise_for :users, controllers: { registrations: "users/registrations" }
  resource :account, only: %i[show edit update]
  resource :registration_verification, only: %i[show create]

  namespace :admin do
    root to: "dashboard#show"
    patch "articles/:id/publish", to: "dashboard#publish_article", as: :publish_article
    patch "tests/:id/publish", to: "dashboard#publish_test", as: :publish_test
  end

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :articles, only: :index
      resource :mini_session, only: :show
      resources :mood_entries, only: %i[index create]
    end
  end

  resources :mood_entries
  resources :articles
  resources :screening_tests do
    member do
      get :take
      post :complete
    end
  end
  resources :specialists
  resources :newsletter_subscriptions, only: :create
  get "about", to: "home#about", as: :about
  get "style-guide", to: "home#style_guide", as: :style_guide
  get "styleguide", to: redirect("/style-guide")
  root "home#index"
end
