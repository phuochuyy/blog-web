require_relative "boot"

require "rails/all"
require "friendly_id"
require "devise"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Blog
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #

    # Time zone configuration
    config.time_zone = "Asia/Ho_Chi_Minh"

    # Locale configuration
    config.i18n.default_locale = :en
    config.i18n.available_locales = [ :en, :vi ]

    # Eager load paths for better performance
    config.eager_load_paths << Rails.root.join("lib")

    # Enable fragment caching by default
    config.action_controller.perform_caching = true

    # Configure default cache store
    config.cache_store = :memory_store

    # Enable gzip compression
    config.middleware.use Rack::Deflater

    # Enable rate limiting with rack-attack
    config.middleware.use Rack::Attack

    # Configure Action Mailer
    config.action_mailer.perform_deliveries = true
    config.action_mailer.raise_delivery_errors = false

    # Configure Active Storage
    config.active_storage.variant_processor = :mini_magick

    # Configure Active Job
    config.active_job.queue_adapter = :async

    # Security configurations
    config.force_ssl = false # Will be enabled in production
    config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

    # Content Security Policy
    config.content_security_policy do |policy|
      policy.default_src :self, :https
      policy.font_src    :self, :https, :data
      policy.img_src     :self, :https, :data
      policy.object_src  :none
      policy.script_src  :self, :https, :unsafe_inline
      policy.style_src   :self, :https, :unsafe_inline
      policy.connect_src :self, :https
      policy.frame_src   :none
    end

    # Generate non-digested assets for better caching
    config.assets.digest = true
    config.assets.version = "1.0"

    # Configure generators
    config.generators do |g|
      g.assets false
      g.helper false
      g.test_framework :test_unit, fixture: false
    end
  end
end
