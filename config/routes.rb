Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Phone number management
  resources :phone_numbers do
    member do
      patch :consent        # for giving consent to a specific number
    end
    collection do
      post :upload          # for uploading numbers
      post :start_calls     # for starting the autodial process
    end
  end

  # Twilio call endpoints
  post '/twilio/call', to: 'twilio#call', as: :twiml_call
  post '/twilio/status', to: 'twilio#status_callback', as: :twilio_status_callback

  # You can optionally set a root path (for convenience)
  root "phone_numbers#index"
end
