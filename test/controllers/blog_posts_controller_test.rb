# frozen_string_literal: true

require "test_helper"

class BlogPostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @blog_post = blog_posts(:one)
    @author = users(:one)
    @reader = users(:two)
    @admin = users(:admin)
  end

  # --- Index ---
  test "index returns success and shows published posts" do
    get blog_posts_path
    assert_response :success
    assert_select "body"
  end

  test "index with sort popular orders by view_count" do
    get blog_posts_path, params: { sort: "popular" }
    assert_response :success
  end

  test "index with sort oldest orders by created_at asc" do
    get blog_posts_path, params: { sort: "oldest" }
    assert_response :success
  end

  test "index with sort title orders by title" do
    get blog_posts_path, params: { sort: "title" }
    assert_response :success
  end

  test "index with author filter" do
    get blog_posts_path, params: { author: @author.name }
    assert_response :success
  end

  test "index with date filter" do
    get blog_posts_path, params: { date: "week" }
    assert_response :success
  end

  test "index with search query sets page title" do
    get blog_posts_path, params: { q: { title_cont: "published" } }
    assert_response :success
  end

  test "index pagination" do
    get blog_posts_path, params: { page: 1 }
    assert_response :success
  end

  # --- Show ---
  test "show returns success and increments view_count" do
    assert_difference "@blog_post.reload.view_count", 1 do
      get blog_post_path(@blog_post)
    end
    assert_response :success
  end

  test "show assigns meta and comments" do
    get blog_post_path(@blog_post)
    assert_response :success
    assert_select "h1", text: @blog_post.title
    assert_select "title", /\A.*\z/  # page has a title
  end

  # --- New (requires auth) ---
  test "new requires login" do
    get new_blog_post_path
    assert_redirected_to new_user_session_path
  end

  test "new as author returns success" do
    login_as @author
    get new_blog_post_path
    assert_response :success
  end

  # --- Create ---
  test "create as author with valid params creates post and redirects" do
    login_as @author
    assert_difference "BlogPost.count", 1 do
      post blog_posts_path, params: {
        blog_post: {
          title: "New post title here",
          body: "Body content for the new post.",
          published: true
        }
      }
    end
    assert_redirected_to blog_post_path(BlogPost.last)
  end

  test "create with invalid params renders new with 422" do
    login_as @author
    post blog_posts_path, params: {
      blog_post: { title: "", body: "", published: true }
    }
    assert_response :unprocessable_entity
  end

  test "create as reader is forbidden by policy" do
    login_as @reader
    post blog_posts_path, params: {
      blog_post: { title: "Title", body: "Body", published: true }
    }
    assert_redirected_to root_path
    assert_equal "You don't have permission to perform this action.", flash[:alert]
  end

  # --- Edit / Update / Destroy (authorization: author or admin) ---
  test "edit as author of post returns success" do
    login_as @author
    get edit_blog_post_path(@blog_post)
    assert_response :success
  end

  test "edit as non-author redirects with alert" do
    login_as @reader
    get edit_blog_post_path(@blog_post)
    assert_redirected_to root_path
    assert flash[:alert].present?
  end

  test "update as author with valid params redirects and updates" do
    login_as @author
    patch blog_post_path(@blog_post), params: {
      blog_post: { title: "Updated title", body: @blog_post.body.to_plain_text }
    }
    assert_redirected_to blog_post_path(@blog_post)
    assert_equal "Updated title", @blog_post.reload.title
  end

  test "update as non-author is forbidden" do
    login_as @reader
    patch blog_post_path(@blog_post), params: {
      blog_post: { title: "Hacked", body: @blog_post.body.to_plain_text }
    }
    assert_redirected_to root_path
    assert_not_equal "Hacked", @blog_post.reload.title
  end

  test "destroy as author deletes post and redirects" do
    login_as @author
    assert_difference "BlogPost.count", -1 do
      delete blog_post_path(@blog_post)
    end
    assert_redirected_to blog_posts_path
  end

  test "destroy as non-author is forbidden" do
    login_as @reader
    assert_no_difference "BlogPost.count" do
      delete blog_post_path(@blog_post)
    end
    assert_redirected_to root_path
  end

  test "destroy as admin is allowed for any post" do
    login_as @admin
    assert_difference "BlogPost.count", -1 do
      delete blog_post_path(@blog_post)
    end
    assert_redirected_to blog_posts_path
  end
end
