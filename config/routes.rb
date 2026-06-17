Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  get "up" => "rails/health#show", as: :rails_health_check

  resources :users do
    resources :subscriptions, only: [ :index, :create ]
  end

  resources :subscriptions, only: [ :show, :destroy ]
end
