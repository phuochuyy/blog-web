require "test_helper"

class BlogPostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @blog_post = blog_posts(:one)
    @user = users(:one) # author user
    @admin_user = users(:two) # admin user
  end

  test "should get index" do
    get blog_posts_url
    assert_response :success
  end

  test "should get new when authenticated as author" do
    sign_in @user
    get new_blog_post_url
    assert_response :success
  end

  test "should redirect to login when not authenticated for new" do
    get new_blog_post_url
    assert_redirected_to new_user_session_url
  end

  test "should create blog_post when authenticated" do
    sign_in @user
    assert_difference("BlogPost.count") do
      post blog_posts_url, params: { blog_post: { meta_description: @blog_post.meta_description, meta_title: @blog_post.meta_title, tags: @blog_post.tags, title: @blog_post.title } }
    end

    assert_redirected_to blog_post_url(BlogPost.last)
  end

  test "should show blog_post" do
    get blog_post_url(@blog_post)
    assert_response :success
  end

  test "should get edit when authorized" do
    sign_in @user
    get edit_blog_post_url(@blog_post)
    assert_response :success
  end

  test "should redirect to login when not authenticated for edit" do
    get edit_blog_post_url(@blog_post)
    assert_redirected_to new_user_session_url
  end

  test "should update blog_post when authorized" do
    sign_in @user
    patch blog_post_url(@blog_post), params: { blog_post: { meta_description: @blog_post.meta_description, meta_title: @blog_post.meta_title, tags: @blog_post.tags, title: @blog_post.title } }
    assert_redirected_to blog_post_url(@blog_post)
  end

  test "should destroy blog_post when authorized" do
    sign_in @user
    assert_difference("BlogPost.count", -1) do
      delete blog_post_url(@blog_post)
    end

    assert_redirected_to blog_posts_url
  end
end
