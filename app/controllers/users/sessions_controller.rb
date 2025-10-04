# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  before_action :configure_sign_in_params, only: [ :create ]
  before_action :check_user_status, only: [ :create ]
  skip_before_action :verify_authenticity_token, if: -> { request.format.json? }

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    super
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

  # Check if user account is active before allowing login
  def check_user_status
    # Simplified for now - no additional checks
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
    stored_location_for(resource_or_scope) || root_path
  end

  # Handle CSRF token issues
  def handle_unverified_request
    if request.format.html?
      super
    else
      head :unauthorized
    end
  end
end
