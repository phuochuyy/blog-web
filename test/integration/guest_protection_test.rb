# frozen_string_literal: true

require "test_helper"

# Guest must be redirected to login when accessing protected routes
class GuestProtectionTest < ActionDispatch::IntegrationTest
  test "guest accessing blog_posts new redirects to login" do
    get new_blog_post_path
    assert_redirected_to new_user_session_path
  end

  test "guest posting to blog_posts create redirects to login" do
    post blog_posts_path, params: { blog_post: { title: "Title", body: "Body" } }
    assert_redirected_to new_user_session_path
  end

  test "guest accessing blog_posts edit redirects to login" do
    post = blog_posts(:one)
    get edit_blog_post_path(post)
    assert_redirected_to new_user_session_path
  end

  test "guest patching blog_posts update redirects to login" do
    post = blog_posts(:one)
    patch blog_post_path(post), params: { blog_post: { title: "Updated" } }
    assert_redirected_to new_user_session_path
  end

  test "guest deleting blog_post redirects to login" do
    post = blog_posts(:one)
    delete blog_post_path(post)
    assert_redirected_to new_user_session_path
  end

  test "guest posting comment redirects to login" do
    post = blog_posts(:one)
    post blog_post_comments_path(post), params: { comment: { content: "Hello" } }
    assert_redirected_to new_user_session_path
  end
end
