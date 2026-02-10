# frozen_string_literal: true

class SessionsController < ApplicationController
  skip_before_action :require_authentication, only: [:new, :create]

  def new
    redirect_to root_path, notice: "You are already signed in" if signed_in?
    @user = User.new
  end

  def create
    user = User.find_by(email: params[:email]&.downcase&.strip)

    if user&.authenticate(params[:password])
      set_jwt_token(user)
      redirect_to root_path, notice: "Welcome back!"
    else
      flash.now[:alert] = "Invalid email or password"
      @user = User.new(email: params[:email])
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    clear_jwt_token
    redirect_to root_path, notice: "Signed out successfully"
  end
end
