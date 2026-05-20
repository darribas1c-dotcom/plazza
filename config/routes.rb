Rails.application.routes.draw do
  devise_for :users,
    controllers: {
      sessions: "users/sessions",
      registrations: "users/registrations"
    }

  namespace :api do
    namespace :v1 do
      resources :products
      resources :categories
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end