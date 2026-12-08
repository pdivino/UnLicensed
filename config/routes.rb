Rails.application.routes.draw do
  # Admin login and the admin dashboard.
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  # Customer accounts (rubric 3.1.4): sign up, log in, log out, forgot password.
  devise_for :users

  # My account page, where a customer saves their address and province (rubric 3.1.5).
  resource :account, only: [ :show, :edit, :update ]

  root "products#index"

  get "search", to: "products#search", as: :search

  # Cart (kept in the session).
  get "cart", to: "carts#show", as: :cart
  post "cart/add/:id", to: "carts#add", as: :add_to_cart
  patch "cart/update/:id", to: "carts#update", as: :update_cart_item
  delete "cart/remove/:id", to: "carts#remove", as: :remove_cart_item

  # Checkout: fill in the address form, place the order, see the invoice.
  get "checkout", to: "orders#new", as: :checkout
  post "orders", to: "orders#create", as: :orders
  get "orders/:id", to: "orders#show", as: :order

  # Stripe sends the customer back here after they pay (rubric 3.3.1).
  get "orders/:id/paid", to: "orders#paid", as: :paid_order

  resources :products, only: [ :index, :show ]
  resources :categories, only: [ :show ]

  get "up" => "rails/health#show", as: :rails_health_check
end