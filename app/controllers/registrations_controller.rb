# frozen_string_literal: true

class RegistrationsController < ApplicationController
  SIGNUP_USERNAME_KEY = "signup_username"

  def new
    redirect_to root_path, notice: "You are already signed in" if signed_in?
    @user = User.new(username: session[SIGNUP_USERNAME_KEY])
  end

  def validate_username
    username = params[:username].to_s.strip
    normalized = UsernameAvailabilityService.normalize(username)
    @user = User.new(username: normalized)

    if normalized.blank?
      flash.now[:alert] = "Username can't be blank"
      return render :new, status: :unprocessable_entity
    end

    unless User.valid_username_format?(normalized)
      flash.now[:alert] = "Username can only contain letters, numbers, and underscores"
      return render :new, status: :unprocessable_entity
    end

    unless UsernameAvailabilityService.available?(normalized)
      flash.now[:alert] = "This username is already taken. Please choose another."
      return render :new, status: :unprocessable_entity
    end

    session[SIGNUP_USERNAME_KEY] = normalized
    redirect_to sign_up_details_path
  end

  def details
    redirect_to sign_up_path unless session[SIGNUP_USERNAME_KEY].present?
    redirect_to root_path, notice: "You are already signed in" if signed_in?

    @user = User.new(username: session[SIGNUP_USERNAME_KEY])
  end

  def create
    username = session[SIGNUP_USERNAME_KEY]
    if username.blank?
      redirect_to sign_up_path, alert: "Please choose your username first" and return
    end

    # Re-check availability (guards against race condition between steps)
    unless UsernameAvailabilityService.available?(username)
      session.delete(SIGNUP_USERNAME_KEY)
      redirect_to sign_up_path, alert: "This username was taken. Please choose another." and return
    end

    @user = User.new(user_params.merge(username: username))

    if @user.save
      session.delete(SIGNUP_USERNAME_KEY)
      set_jwt_token(@user)
      redirect_to root_path, notice: "Account created successfully!"
    else
      render :details, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :name, :password, :password_confirmation)
  end
end
