ENV["RAILS_ENV"] ||= "test"

require_relative "../config/environment"
abort("The Rails environment is running in production mode!") if Rails.env.production?

require "rails/test_help"

class ActiveSupport::TestCase
  # Run tests in parallel; use 1 worker if Devise sign_in fails with "Could not find a valid mapping"
  parallelize(workers: 1) if respond_to?(:parallelize)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all if respond_to?(:fixtures)

  # Add more helper methods to be used by all tests here...
end

# For integration and system tests: Devise sign_in/sign_out and route path helpers
class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  # Path helpers as strings so tests don't depend on route helper loading in test env
  def blog_posts_path = "/blog_posts"
  def new_blog_post_path = "/blog_posts/new"
  def blog_post_path(post) = "/blog_posts/#{post.is_a?(BlogPost) ? post.id : post}"
  def edit_blog_post_path(post) = "/blog_posts/#{post.is_a?(BlogPost) ? post.id : post}/edit"
  def new_blog_post_comment_path(blog_post) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments/new"
  def blog_post_comments_path(blog_post) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments"
  def blog_post_comment_path(blog_post, comment) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments/#{comment.is_a?(Comment) ? comment.id : comment}"
  def edit_blog_post_comment_path(blog_post, comment) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments/#{comment.is_a?(Comment) ? comment.id : comment}/edit"
  def approve_blog_post_comment_path(blog_post, comment) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments/#{comment.is_a?(Comment) ? comment.id : comment}/approve"
  def disapprove_blog_post_comment_path(blog_post, comment) = "/blog_posts/#{blog_post.is_a?(BlogPost) ? blog_post.id : blog_post}/comments/#{comment.is_a?(Comment) ? comment.id : comment}/disapprove"
  def new_user_session_path = "/users/sign_in"
  def root_path = "/"

  # Login via POST so Warden mapping is not required (fixture password: password123).
  # Accepts scope: for compatibility with Devise::Test::IntegrationHelpers#sign_in (sign_in calls login_as(resource, scope: nil)).
  def login_as(user, password: "password123", scope: nil)
    post "/users/sign_in", params: { user: { email: user.email, password: password } }
    follow_redirect! if response.redirect?
  end
end

