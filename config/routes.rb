Rails.application.routes.draw do
  devise_for :users,
    controllers: {
      sessions: "users/sessions",
      registrations: "users/registrations"
    }

  namespace :api do
    namespace :v1 do
      resources :products do
        resources :reviews, only: [:index, :create, :destroy]
      end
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

      # Cupones
      post "coupons/validate", to: "coupons#validate"

      # Lista de deseos
      get    "wishlist",                  to: "wishlists#show"
      post   "wishlist/items",            to: "wishlists#add_item"
      delete "wishlist/items/:item_id",   to: "wishlists#remove_item"

      # Devoluciones (comprador)
      get  "returns",                    to: "returns#index"
      post "orders/:order_id/returns",   to: "returns#create"

      # Vendor
      namespace :vendor do
        resources :returns, only: [:index, :update]
        resources :orders, only: [:index, :update]
      end

      # Admin
      namespace :admin do
        resources :users, only: [:index, :destroy]
        resources :products, only: [:index, :update]
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end