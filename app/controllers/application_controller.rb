class ApplicationController < ActionController::Base
  include ExceptionHandler

  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_security_headers
  before_action :set_cache_headers
  before_action :set_meta_tags

  helper_method :current_user_admin?
  helper_method :current_user_author?
  helper_method :current_user_reader?
  helper_method :policy
  helper_method :policy_scope
  helper_method :page_title
  helper_method :meta_description

  def authorize(record, query = nil)
    query ||= "#{action_name}?"
    policy_instance = policy(record)
    return if policy_instance.public_send(query)

    user_not_authorized
  end

  def policy(record)
    policy_klass = policy_class_for(record)
    policy_klass.new(current_user, record)
  end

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
    redirect_to(request.referer || root_path, alert: t("application.alert.unauthorized"))
  end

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
      redirect_to root_path, alert: t("application.alert.unauthorized")
    end
  end

  def require_author_or_admin!
    unless user_signed_in? && (current_user.author? || current_user.admin?)
      redirect_to root_path, alert: t("application.alert.unauthorized")
    end
  end

  def require_user!
    unless user_signed_in?
      redirect_to new_user_session_path, alert: t("application.alert.sign_in_required")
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
    if request.format.html?
      if user_signed_in?
        response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, private"
        response.headers["Pragma"] = "no-cache"
        response.headers["Expires"] = "0"
      else
        response.headers["Cache-Control"] = "public, max-age=300, must-revalidate"
      end
    elsif request.format.json?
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

  def self.expire_sidebar_cache
    Rails.cache.delete("sidebar_data")
    Rails.logger.info "Sidebar cache expired"
  end
end
