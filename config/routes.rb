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

      # Carrito
      get    "cart",                    to: "carts#show"
      post   "cart/items",              to: "carts#add_item"
      delete "cart/items/:item_id",     to: "carts#remove_item"
      delete "cart",                    to: "carts#clear"

      # Pedidos
      resources :orders, only: [:index, :show, :create] do
        member do
          post :pay
          post :cancel
        end
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end