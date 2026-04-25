# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :employees
      get "salary_insights", to: "salary_insights#show"
    end
  end
end
