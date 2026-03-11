# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  before_action :configure_sign_in_params, only: [ :create ]
  before_action :check_user_status, only: [ :create ]
  # CSRF protection enabled for all requests - no bypass for JSON
  # Use proper API authentication instead of bypassing CSRF

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    email = params.dig(:user, :email)&.downcase
    if email.present?
      user = User.find_by(email: email)
      if user&.account_locked?
        flash[:alert] = "Tài khoản đã bị khóa. Liên hệ quản trị viên."
        redirect_to new_user_session_path and return
      end
    end
    super do |resource|
      if resource.persisted?
        flash[:notice] = "Welcome back, #{resource.display_name}! You have been successfully logged in."
      end
    end
  end

  # DELETE /resource/sign_out
  def destroy
    super
  end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_in_params
    devise_parameter_sanitizer.permit(:sign_in, keys: [ :email, :password, :remember_me ])
  end

  # Check if user account is active (locked users are blocked in create)
  def check_user_status
  end

  # The path used after sign out.
  def after_sign_out_path_for(resource_or_scope)
    # Clear the flash messages to prevent old messages from showing
    flash.clear
    flash[:notice] = "You have been successfully logged out."
    root_path
  end

  # The path used after sign in.
  def after_sign_in_path_for(resource_or_scope)
    # Clear any existing flash messages to prevent duplicates
    flash.clear
    # Add success message for login
    flash[:notice] = "Welcome back, #{resource_or_scope.display_name}! You have been successfully logged in."
    stored_location_for(resource_or_scope) || root_path
  end

  # Handle CSRF token issues - require CSRF for all requests
  def handle_unverified_request
    super
  end
end
