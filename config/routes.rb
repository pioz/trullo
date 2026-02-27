Rails.application.routes.draw do
  root "projects#index"

  # Auth
  get  "/auth/:provider/callback", to: "sessions#create"
  get  "/auth/failure",            to: "sessions#failure"
  delete "/logout",                to: "sessions#destroy", as: :logout

  # Invitations (token-based, public)
  get "invitations/:token/accept", to: "invitations#accept", as: :accept_invitation

  resources :projects do
    resources :tasks, except: [:index] do
      resources :comments, only: %i[create destroy]
      member do
        patch :move
        patch :advance
      end
    end
    resources :invitations, only: %i[new create destroy]
  end

  # JSON API (used by the MCP server)
  namespace :api do
    namespace :v1 do
      resources :projects, only: [:index] do
        resources :tasks, only: %i[index create] do
          resources :comments, only: [:create]
        end
      end
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
