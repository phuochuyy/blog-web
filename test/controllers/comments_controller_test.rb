# frozen_string_literal: true

require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @blog_post = blog_posts(:one)
    @comment = comments(:one)
    @author = users(:one)       # author of @blog_post
    @reader = users(:two)       # author of @comment
    @admin = users(:admin)
  end

  test "new as signed-in user returns success" do
    login_as @reader
    get new_blog_post_comment_path(@blog_post)
    assert_response :success
  end

  test "create with valid params creates comment and redirects" do
    login_as @reader
    assert_difference "Comment.count", 1 do
      post blog_post_comments_path(@blog_post), params: {
        comment: { content: "A new comment from reader." }
      }
    end
    assert_redirected_to blog_post_path(@blog_post)
  end

  test "create with invalid params renders new with 422" do
    login_as @reader
    post blog_post_comments_path(@blog_post), params: {
      comment: { content: "" }
    }
    assert_response :unprocessable_entity
  end

  test "create as guest redirects to login" do
    post blog_post_comments_path(@blog_post), params: {
      comment: { content: "Hello" }
    }
    assert_redirected_to new_user_session_path
  end

  test "edit as comment author returns success" do
    login_as @reader
    get edit_blog_post_comment_path(@blog_post, @comment)
    assert_response :success
  end

  test "edit as non-author is forbidden" do
    # Comment author is reader (two). Sign in as post author (one) - they cannot edit reader's comment.
    login_as @author
    get edit_blog_post_comment_path(@blog_post, @comment)
    assert_redirected_to root_path
    assert flash[:alert].present?
  end

  test "update as comment author succeeds" do
    login_as @reader
    patch blog_post_comment_path(@blog_post, @comment), params: {
      comment: { content: "Updated content" }
    }
    assert_redirected_to blog_post_path(@blog_post)
    assert_equal "Updated content", @comment.reload.content
  end

  test "update as non-author is forbidden" do
    login_as @author
    patch blog_post_comment_path(@blog_post, @comment), params: {
      comment: { content: "Hacked" }
    }
    assert_redirected_to root_path
    assert_not_equal "Hacked", @comment.reload.content
  end

  test "destroy as comment author deletes comment" do
    login_as @reader
    # @comment (one) has a reply (reply_one), so dependent: :destroy removes both
    assert_difference "Comment.count", -2 do
      delete blog_post_comment_path(@blog_post, @comment)
    end
    assert_redirected_to blog_post_path(@blog_post)
  end

  test "destroy as non-author is forbidden" do
    login_as @author
    assert_no_difference "Comment.count" do
      delete blog_post_comment_path(@blog_post, @comment)
    end
    assert_redirected_to root_path
  end

  test "approve as post author succeeds" do
    pending_comment = comments(:two)
    refute pending_comment.approved?
    login_as @author
    patch approve_blog_post_comment_path(@blog_post, pending_comment)
    assert_redirected_to blog_post_path(@blog_post)
    assert pending_comment.reload.approved?
  end

  test "approve as reader is forbidden" do
    pending_comment = comments(:two)
    login_as @reader
    patch approve_blog_post_comment_path(@blog_post, pending_comment)
    assert_redirected_to root_path
    refute pending_comment.reload.approved?
  end

  test "disapprove as post author succeeds" do
    login_as @author
    patch disapprove_blog_post_comment_path(@blog_post, @comment), params: { reason: "Spam" }
    assert_redirected_to blog_post_path(@blog_post)
    refute @comment.reload.approved?
  end

  test "disapprove as reader is forbidden" do
    login_as @reader
    patch disapprove_blog_post_comment_path(@blog_post, @comment)
    assert_redirected_to root_path
  end
end
