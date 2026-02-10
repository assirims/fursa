Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Authentication routes
  get "sign_in", to: "sessions#new", as: :sign_in
  # Google OAuth: init is /auth/google_oauth2 (OmniAuth), callback/failure below
  get "auth/google_oauth2/callback", to: "auth#google_callback"
  get "auth/failure", to: "auth#failure"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy", as: :sign_out

  get "sign_up", to: "registrations#new", as: :sign_up
  post "sign_up/username", to: "registrations#validate_username", as: :validate_signup_username
  get "sign_up/details", to: "registrations#details", as: :sign_up_details
  post "sign_up", to: "registrations#create"

  # Password reset
  get "password_reset", to: "password_resets#new", as: :new_password_reset
  post "password_reset", to: "password_resets#create", as: :create_password_reset
  get "password_reset/confirm", to: "password_resets#confirm", as: :password_reset_confirm
  get "password_reset/:token/edit", to: "password_resets#edit", as: :edit_password_reset
  patch "password_reset/:token", to: "password_resets#update", as: :password_reset
  put "password_reset/:token", to: "password_resets#update"

  # Cookie consent
  post "cookie_consent/accept", to: "cookie_consents#accept", as: :accept_cookies
  post "cookie_consent/reject", to: "cookie_consents#reject", as: :reject_cookies

  # Defines the root path route ("/")
  root "home#index"
end
