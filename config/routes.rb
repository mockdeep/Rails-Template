# frozen_string_literal: true

Rails.application.routes.draw do
  root to: "welcome#index"

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest, defaults: { format: :json }
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resource :account, only: [:new, :create, :show, :update, :remove, :destroy]
  resource :session, only: [:new, :create, :destroy]
  resource :push_subscription, only: [:create, :destroy] do
    post :sync
  end

  constraints AdminConstraint.new do
    mount MissionControl::Jobs::Engine, at: "jobs"
  end
end
