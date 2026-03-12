# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [ :create ]

  def test
    render "test"
  end

  def create
    super do |resource|
      if resource.persisted?
        flash[:notice] = "Welcome #{resource.display_name}! Your account has been created successfully."
      else
        if resource.errors.any?
          flash[:alert] = "Registration failed. Please check the errors below."
        end
      end
    end
  end

  protected

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
  end

  def after_sign_up_path_for(resource)
    flash[:notice] = "Welcome #{resource.display_name}! Your account has been created successfully."
    root_path
  end
end
