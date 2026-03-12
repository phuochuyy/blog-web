# Simple logging configuration
Rails.application.configure do
  config.log_level = Rails.env.production? ? :info : :debug
end
