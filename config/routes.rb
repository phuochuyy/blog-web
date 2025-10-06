Rails.application.routes.draw do
  # Admin routes
  namespace :admin do
    get "dashboard", to: "dashboard#index"
  end
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  # Test route - REMOVED: Not needed in production
  # devise_scope :user do
  #   get "/test-form", to: "users/registrations#test"
  # end
  resources :users, only: [ :index, :show, :edit, :update, :destroy ] do
    member do
      get :profile, to: "user_profiles#show"
      get "profile/edit", to: "user_profiles#edit"
      patch :profile, to: "user_profiles#update"
    end
  end

  # RSS Feeds
  get "feeds/posts", to: "feeds#posts", defaults: { format: :rss }
  get "feeds/comments", to: "feeds#comments", defaults: { format: :rss }
  get "feeds/author/:id", to: "feeds#author", defaults: { format: :rss }, as: :feeds_author

  resources :blog_posts do
    collection do
      get :search
    end

    resources :comments, except: [ :index ] do
      member do
        patch :approve
        patch :disapprove
      end
    end

    resource :like, only: [ :create, :destroy ]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  root "blog_posts#index"
end
