class ApplicationMailer < ActionMailer::Base
  default from: -> { Rails.application.credentials.dig(:smtp, :from) || "noreply@blog.com" }
  layout "mailer"

  # Add default URL options for email links (host for _url helpers)
  default_url_options[:host] = Rails.application.credentials.dig(:smtp, :host) || "localhost:3000"
  default_url_options[:port] = Rails.application.credentials.dig(:smtp, :port) if Rails.application.credentials.dig(:smtp, :port)

  # Ensure default_url_options is available (e.g. test env uses config.action_mailer.default_url_options)
  def default_url_options
    opts = (Rails.application.config.action_mailer.default_url_options || {}).dup
    opts[:host] ||= Rails.application.credentials.dig(:smtp, :host) || "localhost"
    opts[:port] ||= 3000 if opts[:host].to_s == "localhost"
    opts
  end

  # Helper methods for email styling (url_for_record used in mail views for links)
  helper_method :app_name, :app_url, :unsubscribe_url, :url_for_record

  private

  def app_name
    "Blog"
  end

  def app_url
    opts = default_url_options
    "http://#{opts[:host]}#{":#{opts[:port]}" if opts[:port]}/"
  end

  def unsubscribe_url(_user = nil)
    "#{app_url}users/edit"
  end

  # Build full URL for a record (e.g. BlogPost) without relying on route helpers in mailer context.
  # Exposed as helper_method for use in mail views.
  def url_for_record(record)
    opts = default_url_options
    base = "http://#{opts[:host]}#{":#{opts[:port]}" if opts[:port]}"
    path = case record
           when BlogPost then "/blog_posts/#{record.id}"
           else "/"
           end
    "#{base}#{path}"
  end
end
