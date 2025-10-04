// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"

// Configure Turbo to disable prefetch on hover for better performance
document.addEventListener("turbo:load", function() {
  // Disable prefetch on hover to prevent unnecessary requests
  // Use data-turbo-prefetch="false" on individual links instead of setPrefetchMethod
  // which doesn't exist in current Turbo version
  
  // Alternative: Disable prefetch globally by setting data-turbo-prefetch="false" 
  // on the body tag or specific containers
  // document.body.setAttribute('data-turbo-prefetch', 'false');
})
