# Define an application-wide content security policy
# For further information see the following documentation
# https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Security-Policy

Rails.application.configure do
  config.content_security_policy do |policy|
    # Default policy for all resources
    policy.default_src :self, :https
    
    # Font sources
    policy.font_src    :self, :https, :data, "fonts.googleapis.com", "fonts.gstatic.com"
    
    # Image sources
    policy.img_src     :self, :https, :data, :blob
    
    # Object sources (disable for security)
    policy.object_src  :none
    
    # Script sources
    policy.script_src  :self, :https, :unsafe_inline, :unsafe_eval
    
    # Style sources
    policy.style_src   :self, :https, :unsafe_inline, "fonts.googleapis.com"
    
    # Connect sources (for AJAX, WebSocket, etc.)
    policy.connect_src :self, :https, :wss, :ws
    
    # Frame sources (disable for security)
    policy.frame_src   :none
    
    # Media sources
    policy.media_src   :self, :https, :data
    
    # Manifest sources
    policy.manifest_src :self
    
    # Worker sources
    policy.worker_src  :self, :blob
    
    # Base URI
    policy.base_uri    :self
    
    # Form action
    policy.form_action :self
    
    # Frame ancestors
    policy.frame_ancestors :none
    
    # Upgrade insecure requests
    policy.upgrade_insecure_requests true
  end

  # Generate session nonces for permitted importmap and inline scripts
  config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w(script-src style-src)

  # Report CSP violations to a specified URI
  # For further information see the following documentation:
  # https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Security-Policy-Report-Only
  # config.content_security_policy_report_only = true
end