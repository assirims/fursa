# frozen_string_literal: true

# Handles "forgot password" flow: request reset, show reset form, update password.
# Security: always show success on create (don't reveal if email exists).
class PasswordResetsController < ApplicationController
  def new
  end

  def create
    email = params[:email]&.downcase&.strip
    user = User.find_by(email:)

    if user
      token = PasswordResetService.generate_token_for(user)
      UserMailer.password_reset(user:, token:).deliver_now
    end

    # Always redirect to confirmation page - don't reveal whether email exists
    redirect_to password_reset_confirm_path, flash: { password_reset_email: email }
  end

  def confirm
    @email = flash[:password_reset_email]
    redirect_to new_password_reset_path, alert: "Please enter your email to receive reset instructions." if @email.blank?
  end

  def edit
    @user = PasswordResetService.find_user_by_token(params[:token])

    if @user.nil?
      redirect_to new_password_reset_path, alert: "Invalid or expired reset link. Please request a new one."
      return
    end
  end

  def update
    @user = PasswordResetService.find_user_by_token(params[:token])

    if @user.nil?
      redirect_to new_password_reset_path, alert: "Invalid or expired reset link. Please request a new one."
      return
    end

    @user.assign_attributes(password_reset_params)

    if @user.save
      PasswordResetService.invalidate_reset_token(@user)
      redirect_to sign_in_path, notice: "Password updated. Please sign in with your new password."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def password_reset_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
