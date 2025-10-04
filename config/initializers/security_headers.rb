# Security headers configuration
Rails.application.configure do
  # Configure security headers middleware
  config.middleware.use Rack::Attack if Rails.env.production?
  
  # Additional security configurations
  config.force_ssl = Rails.env.production?
  
  # Configure session security
  config.session_store :cookie_store, 
    key: '_blog_session',
    secure: Rails.env.production?,
    httponly: true,
    same_site: :lax,
    expire_after: 2.weeks
end

# Custom middleware for additional security headers
class SecurityHeadersMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    status, headers, response = @app.call(env)
    
    # Add additional security headers
    headers['X-Frame-Options'] = 'DENY'
    headers['X-Content-Type-Options'] = 'nosniff'
    headers['X-XSS-Protection'] = '1; mode=block'
    headers['Referrer-Policy'] = 'strict-origin-when-cross-origin'
    headers['Permissions-Policy'] = 'geolocation=(), microphone=(), camera=(), payment=(), usb=(), magnetometer=(), gyroscope=(), accelerometer=()'
    headers['Strict-Transport-Security'] = 'max-age=31536000; includeSubDomains; preload' if Rails.env.production?
    headers['Cross-Origin-Embedder-Policy'] = 'require-corp'
    headers['Cross-Origin-Opener-Policy'] = 'same-origin'
    headers['Cross-Origin-Resource-Policy'] = 'same-origin'
    
    # Remove server information
    headers.delete('Server')
    headers.delete('X-Powered-By')
    
    [status, headers, response]
  end
end

# Add the middleware to the stack
Rails.application.config.middleware.use SecurityHeadersMiddleware
