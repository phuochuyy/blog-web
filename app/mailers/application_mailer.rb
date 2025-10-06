class ApplicationMailer < ActionMailer::Base
  default from: -> { Rails.application.credentials.dig(:smtp, :from) || "noreply@blog.com" }
  layout "mailer"

  # Add default URL options for email links
  default_url_options[:host] = Rails.application.credentials.dig(:smtp, :host) || "localhost:3001"

  # Ensure default_url_options is available
  def default_url_options
    { host: Rails.application.credentials.dig(:smtp, :host) || "localhost:3001" }
  end

  # Helper methods for email styling
  helper_method :app_name, :app_url, :unsubscribe_url

  private

  def app_name
    "Blog"
  end

  def app_url
    Rails.application.routes.url_helpers.root_path
  end

  def unsubscribe_url(user)
    Rails.application.routes.url_helpers.edit_user_registration_path(user)
  end
end
