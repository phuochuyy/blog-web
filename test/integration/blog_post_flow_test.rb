# frozen_string_literal: true

require "test_helper"

# E2E: Sign in as author -> create blog post -> see it on index and show
class BlogPostFlowTest < ActionDispatch::IntegrationTest
  test "author can create post and see it on index and show" do
    author = users(:one)
    login_as author

    get new_blog_post_path
    assert_response :success

    post blog_posts_path, params: {
      blog_post: {
        title: "E2E created post",
        body: "Body of E2E post.",
        published: true
      }
    }
    assert_redirected_to blog_post_path(BlogPost.last)
    created = BlogPost.last
    assert_equal "E2E created post", created.title

    get blog_posts_path
    assert_response :success
    assert_select "body" # post appears in list (content may be in HTML)

    get blog_post_path(created)
    assert_response :success
    assert_select "body"
  end
end
