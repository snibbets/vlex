Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "accounts#index"

  resources :products, only: %i[index new create show]

  resources :accounts do
    resources :users, only: %i[index new create]
    resources :subscriptions, only: %i[index new create]
    resources :license_assignments, only: %i[index create destroy] do
      collection do
        post :bulk_assign
        delete :bulk_unassign
      end
    end
  end
end
