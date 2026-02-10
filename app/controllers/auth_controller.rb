# frozen_string_literal: true

# Handles OAuth callbacks (e.g. Google).
class AuthController < ApplicationController
  def failure
    redirect_to sign_in_path, alert: "Authentication failed. Please try again."
  end

  def google_callback
    auth = request.env["omniauth.auth"]
    return redirect_to sign_in_path, alert: "Authentication failed." unless auth

    reserved_username = session[RegistrationsController::SIGNUP_USERNAME_KEY]
    user, _ = OauthUserService.find_or_create_from_oauth(auth, reserved_username: reserved_username)
    session.delete(RegistrationsController::SIGNUP_USERNAME_KEY)
    set_jwt_token(user)
    redirect_to root_path, notice: "Signed in with Google successfully!"
  rescue ArgumentError => e
    redirect_to sign_in_path, alert: e.message
  rescue ActiveRecord::RecordInvalid => e
    redirect_to sign_in_path, alert: "Could not create account: #{e.record.errors.full_messages.to_sentence}"
  end
end
