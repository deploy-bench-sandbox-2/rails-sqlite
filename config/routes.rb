Rails.application.routes.draw do
  get "health" => "health#show"
  resources :entries, only: %i[index create]
  root "entries#index"
end
