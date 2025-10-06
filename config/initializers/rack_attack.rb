# frozen_string_literal: true

class Rack::Attack
  # Configure cache store for rate limiting
  Rack::Attack.cache.store = Rails.cache

  # Allow requests from localhost in development
  Rack::Attack.safelist("allow-localhost") do |req|
    "127.0.0.1" == req.ip || "::1" == req.ip if Rails.env.development?
  end

  # Rate limiting for login attempts (relaxed for development)
  Rack::Attack.throttle("logins/ip", limit: Rails.env.development? ? 50 : 5, period: 20.minutes) do |req|
    req.ip if req.path == "/users/sign_in" && req.post?
  end

  # Rate limiting for login attempts by email (relaxed for development)
  Rack::Attack.throttle("logins/email", limit: Rails.env.development? ? 30 : 3, period: 20.minutes) do |req|
    if req.path == "/users/sign_in" && req.post?
      # Extract email from request params
      req.params["user"]["email"] if req.params["user"] && req.params["user"]["email"]
    end
  end

  # Rate limiting for password reset requests
  Rack::Attack.throttle("password_resets/ip", limit: 3, period: 1.hour) do |req|
    req.ip if req.path == "/users/password" && req.post?
  end

  # Rate limiting for registration attempts
  Rack::Attack.throttle("registrations/ip", limit: 3, period: 1.hour) do |req|
    req.ip if req.path == "/users" && req.post?
  end

  # Rate limiting for comment submissions
  Rack::Attack.throttle("comments/ip", limit: 10, period: 1.hour) do |req|
    req.ip if req.path.include?("/comments") && req.post?
  end

  # Rate limiting for general requests (prevent abuse)
  Rack::Attack.throttle("req/ip", limit: 300, period: 5.minutes) do |req|
    req.ip
  end

  # Custom response for blocked requests
  Rack::Attack.blocklisted_responder = lambda do |env|
    [
      429, # status
      { "Content-Type" => "application/json" }, # headers
      [ { error: "Rate limit exceeded. Please try again later." }.to_json ] # body
    ]
  end

  # Log blocked requests
  ActiveSupport::Notifications.subscribe("rack.attack") do |name, start, finish, request_id, payload|
    req = payload[:request]
    Rails.logger.warn "[Rack::Attack] #{req.ip} #{req.request_method} #{req.fullpath} - #{payload[:match_discriminator]}"
  end
end
