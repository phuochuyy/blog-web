# Asset pipeline configuration for better performance
Rails.application.configure do
  # Enable asset compression
  config.assets.compress = true
  config.assets.css_compressor = :sass
  config.assets.js_compressor = :terser
  
  # Configure asset caching
  config.assets.cache_store = :memory_store
  config.assets.version = '1.0'
  
  # Precompile additional assets
  config.assets.precompile += %w[
    application.css
    application.js
    admin.css
    admin.js
    *.png
    *.jpg
    *.jpeg
    *.gif
    *.svg
    *.ico
    *.woff
    *.woff2
    *.ttf
    *.eot
  ]
  
  # Configure asset host for CDN (uncomment and configure for production)
  # config.asset_host = "https://cdn.example.com"
  
  # Enable asset debugging in development
  config.assets.debug = Rails.env.development?
  
  # Enable asset logging
  config.assets.logger = Rails.logger
  
  # Configure asset fallbacks
  config.assets.fallbacks = {
    'application.js' => 'application.js',
    'application.css' => 'application.css'
  }
end

# Configure Rack::Deflater for gzip compression
Rails.application.config.middleware.use Rack::Deflater, 
  if: ->(env, status, headers, body) {
    # Only compress text-based content
    content_type = headers['Content-Type'] || ''
    content_type.include?('text/') || 
    content_type.include?('application/json') ||
    content_type.include?('application/javascript') ||
    content_type.include?('application/css')
  },
  include: %w[text/html text/plain text/css text/javascript application/javascript application/json],
  if: ->(env, status, headers, body) { status == 200 && headers['Content-Encoding'].nil? }