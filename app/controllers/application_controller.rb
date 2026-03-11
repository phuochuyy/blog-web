class ApplicationController < ActionController::Base
  # include ExceptionHandler # Uncomment if needed for error handling

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # CSRF protection is enabled for all controllers including Devise
  # skip_before_action :verify_authenticity_token, if: :devise_controller?

  # Devise authentication
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Security headers and performance optimizations
  before_action :set_security_headers
  before_action :set_cache_headers
  before_action :set_meta_tags

  # Authorization helpers (policy-based, no gem)
  helper_method :current_user_admin?
  helper_method :current_user_author?
  helper_method :current_user_reader?
  helper_method :policy
  helper_method :policy_scope
  helper_method :page_title
  helper_method :meta_description

  # Authorize record for current action; call from controllers.
  # Example: authorize @blog_post  # uses BlogPostPolicy#update? in update action
  def authorize(record, query = nil)
    query ||= "#{action_name}?"
    policy_instance = policy(record)
    return if policy_instance.public_send(query)

    user_not_authorized
  end

  # Return policy instance for record (for controller or view).
  # Example: policy(@blog_post).update?
  def policy(record)
    policy_klass = policy_class_for(record)
    policy_klass.new(current_user, record)
  end

  # Return scope resolved by policy (e.g. for index).
  # Example: policy_scope(BlogPost)
  def policy_scope(scope)
    policy_klass = policy_class_for(scope)
    policy_klass::Scope.new(current_user, scope).resolve
  end

  def policy_class_for(record_or_scope)
    name = record_or_scope.is_a?(Class) ? record_or_scope.name : record_or_scope.class.name
    "#{name}Policy".constantize
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :name ])
  end

  def user_not_authorized
    redirect_to(request.referer || root_path, alert: "You don't have permission to perform this action.")
  end

  # Authorization methods
  def current_user_admin?
    user_signed_in? && current_user.admin?
  end

  def current_user_author?
    user_signed_in? && current_user.author?
  end

  def current_user_reader?
    user_signed_in? && current_user.reader?
  end

  def require_admin!
    unless current_user_admin?
      redirect_to root_path, alert: "You don't have permission to access this page."
    end
  end

  def require_author_or_admin!
    unless user_signed_in? && (current_user.author? || current_user.admin?)
      redirect_to root_path, alert: "You don't have permission to access this page."
    end
  end

  def require_user!
    unless user_signed_in?
      redirect_to new_user_session_path, alert: "Please sign in to continue."
    end
  end

  private

  def set_security_headers
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-XSS-Protection"] = "1; mode=block"
    response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
    response.headers["Permissions-Policy"] = "geolocation=(), microphone=(), camera=()"
  end

  def set_cache_headers
    # Set appropriate cache headers for different content types
    if request.format.html?
      # Don't cache pages for authenticated users to prevent logout issues
      if user_signed_in?
        response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, private"
        response.headers["Pragma"] = "no-cache"
        response.headers["Expires"] = "0"
      else
        # HTML pages should be cached for a short time for guests
        response.headers["Cache-Control"] = "public, max-age=300, must-revalidate"
      end
    elsif request.format.json?
      # API responses should be cached for a medium time
      response.headers["Cache-Control"] = "public, max-age=600, must-revalidate"
    end
  end

  def set_meta_tags
    @page_title = page_title
    @meta_description = meta_description
    @canonical_url = request.url
  end

  def page_title
    @page_title || "Blog - Simple Blogging Platform"
  end

  def meta_description
    @meta_description || "Simple and clean blogging platform. Share your thoughts and read amazing articles."
  end

  # Cached sidebar data for better performance
  def self.cached_sidebar_data
    Rails.cache.fetch("sidebar_data", expires_in: 1.hour) do
      {
        recent_posts: BlogPost.published.includes(:user, :category).limit(5),
        popular_tags: Tag.joins(:blog_posts)
                         .where(blog_posts: { published: true })
                         .group("tags.id, tags.name, tags.slug")
                         .order("COUNT(blog_posts.id) DESC")
                         .limit(10)
                         .pluck(:name, :slug),
        categories: Category.includes(:blog_posts).where(blog_posts: { published: true }).distinct,
        popular_posts: BlogPost.published
                               .includes(:user, :category)
                               .order(view_count: :desc)
                               .limit(5)
      }
    end
  end

  # Cache invalidation for sidebar data
  def self.expire_sidebar_cache
    Rails.cache.delete("sidebar_data")
    Rails.logger.info "Sidebar cache expired"
  end
end
