# Logging configuration for better monitoring and debugging
Rails.application.configure do
  # Configure log level
  config.log_level = Rails.env.production? ? :info : :debug
  
  # Configure log format
  config.log_formatter = proc do |severity, datetime, progname, msg|
    "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
  end
  
  # Configure log tags
  config.log_tags = [
    :request_id,
    :remote_ip,
    ->(request) { "user:#{request.env['warden'].user&.id || 'anonymous'}" }
  ]
  
  # Configure log rotation
  if Rails.env.production?
    config.logger = ActiveSupport::Logger.new(
      Rails.root.join('log', "#{Rails.env}.log"),
      'daily',
      10.megabytes
    )
  end
end

# Custom logger for performance monitoring
class PerformanceLogger
  def self.log_request(request, response, duration)
    Rails.logger.info "PERFORMANCE: #{request.method} #{request.path} - #{response.status} - #{duration.round(2)}ms"
  end
  
  def self.log_database_query(query, duration)
    Rails.logger.debug "DB_QUERY: #{query} - #{duration.round(2)}ms"
  end
  
  def self.log_cache_hit(key)
    Rails.logger.debug "CACHE_HIT: #{key}"
  end
  
  def self.log_cache_miss(key)
    Rails.logger.debug "CACHE_MISS: #{key}"
  end
end

# Middleware for performance logging
class PerformanceLoggingMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    start_time = Time.current
    status, headers, response = @app.call(env)
    duration = (Time.current - start_time) * 1000
    
    request = ActionDispatch::Request.new(env)
    PerformanceLogger.log_request(request, ActionDispatch::Response.new(status, headers, response), duration)
    
    [status, headers, response]
  end
end

# Add performance logging middleware
Rails.application.config.middleware.use PerformanceLoggingMiddleware
