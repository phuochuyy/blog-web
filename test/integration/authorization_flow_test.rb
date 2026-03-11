# frozen_string_literal: true

require "test_helper"

# E2E: Guest cannot create/edit/delete; reader cannot delete others' post; admin can manage
class AuthorizationFlowTest < ActionDispatch::IntegrationTest
  test "guest cannot create post" do
    get new_blog_post_path
    assert_redirected_to new_user_session_path

    post blog_posts_path, params: { blog_post: { title: "No", body: "No", published: true } }
    assert_redirected_to new_user_session_path
  end

  test "reader cannot delete another users post" do
    post = blog_posts(:one)
    login_as users(:two)
    delete blog_post_path(post)
    assert_redirected_to root_path
    assert BlogPost.exists?(post.id)
  end

  test "admin can delete any post" do
    post = blog_posts(:one)
    login_as users(:admin)
    assert_difference "BlogPost.count", -1 do
      delete blog_post_path(post)
    end
    assert_redirected_to blog_posts_path
  end
end
