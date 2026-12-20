# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  before_action :configure_sign_in_params, only: [ :create ]
  before_action :check_user_status, only: [ :create ]

  def create
    email = params.dig(:user, :email)&.downcase
    if email.present?
      user = User.find_by(email: email)
      if user&.account_locked?
        flash[:alert] = "Your account is locked. Please contact an administrator."
        redirect_to new_user_session_path and return
      end
    end
    super do |resource|
      if resource.persisted?
        flash[:notice] = "Welcome back, #{resource.display_name}! You have been successfully logged in."
      end
    end
  end

  def destroy
    super
  end

  protected

  def configure_sign_in_params
    devise_parameter_sanitizer.permit(:sign_in, keys: [ :email, :password, :remember_me ])
  end

  def check_user_status
  end

  def after_sign_out_path_for(resource_or_scope)
    flash.clear
    flash[:notice] = "You have been successfully logged out."
    root_path
  end

  def after_sign_in_path_for(resource_or_scope)
    flash.clear
    flash[:notice] = "Welcome back, #{resource_or_scope.display_name}! You have been successfully logged in."
    stored_location_for(resource_or_scope) || root_path
  end

  def handle_unverified_request
    super
  end
end
