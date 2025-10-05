# frozen_string_literal: true

Kaminari.configure do |config|
  # Default per page value
  config.default_per_page = 12
  
  # Max per page value
  config.max_per_page = 100
  
  # Window size for pagination
  config.window = 4
  
  # Outer window size
  config.outer_window = 0
  
  # Left outer window size
  config.left = 0
  
  # Right outer window size
  config.right = 0
  
  # Page method name
  config.page_method_name = :page
  
  # Param name for page
  config.param_name = :page
  
  # Maximum number of pages
  config.max_pages = nil
  
  # Theme (removed as it's not supported in newer versions)
end
