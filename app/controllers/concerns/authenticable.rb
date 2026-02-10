# frozen_string_literal: true

# Authentication concern for JWT token-based authentication
module Authenticable
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :signed_in?
  end

  private

  # Get the current authenticated user from JWT token
  def current_user
    @current_user ||= begin
      token = jwt_token_from_cookie
      return nil unless token

      payload = JwtService.decode(token)
      return nil unless payload

      User.find_by(id: payload[:user_id])
    rescue ActiveRecord::RecordNotFound
      nil
    end
  end

  # Check if user is signed in
  def signed_in?
    current_user.present?
  end

  # Require authentication - redirect to sign in if not authenticated
  # Use as: before_action :require_authentication
  def require_authentication
    return if signed_in?

    redirect_to sign_in_path, alert: "Please sign in to continue"
  end

  # Get JWT token from HTTP-only cookie
  def jwt_token_from_cookie
    cookies.encrypted[:jwt_token]
  end

  # Set JWT token in HTTP-only cookie
  def set_jwt_token(user)
    payload = { user_id: user.id, email: user.email }
    token = JwtService.encode(payload, expires_in: 7.days)

    cookies.encrypted[:jwt_token] = {
      value: token,
      httponly: true,
      secure: Rails.env.production?,
      same_site: :lax,
      expires: 7.days.from_now
    }
  end

  # Clear JWT token cookie
  def clear_jwt_token
    cookies.delete(:jwt_token)
  end
end
