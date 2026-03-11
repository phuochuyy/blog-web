# frozen_string_literal: true

require "test_helper"

class CommentTest < ActiveSupport::TestCase
  setup do
    @blog_post = blog_posts(:one)
    @user = users(:two)
  end

  test "valid with content user and blog_post" do
    comment = Comment.new(blog_post: @blog_post, user: @user, content: "Valid content.")
    assert comment.valid?
  end

  test "invalid without content" do
    comment = Comment.new(blog_post: @blog_post, user: @user, content: "")
    refute comment.valid?
    assert_includes comment.errors[:content], "can't be blank"
  end

  test "invalid with content over 1000 chars" do
    comment = Comment.new(blog_post: @blog_post, user: @user, content: "a" * 1001)
    refute comment.valid?
  end

  test "approved scope returns only approved" do
    approved = Comment.approved
    assert approved.all?(&:approved?)
    assert_includes approved, comments(:one)
  end

  test "top_level scope returns only parent_id nil" do
    top = Comment.top_level
    assert top.all?(&:top_level?)
    assert_includes top, comments(:one)
    assert_not_includes top, comments(:reply_one)
  end

  test "recent orders by created_at desc" do
    ordered = Comment.recent.limit(3)
    timestamps = ordered.pluck(:created_at)
    assert_equal timestamps, timestamps.sort.reverse
  end

  test "can_be_edited_by? true for comment author or admin" do
    comment = comments(:one)
    assert comment.can_be_edited_by?(users(:two))
    assert comment.can_be_edited_by?(users(:admin))
    refute comment.can_be_edited_by?(users(:one))
    refute comment.can_be_edited_by?(nil)
  end

  test "can_be_deleted_by? true for comment author or admin only" do
    comment = comments(:one)
    assert comment.can_be_deleted_by?(users(:two))   # comment author
    assert comment.can_be_deleted_by?(users(:admin))
    refute comment.can_be_deleted_by?(users(:one))   # post author cannot delete others' comments
    refute comment.can_be_deleted_by?(nil)
  end

  test "approve! sets approved and persists" do
    comment = comments(:two)
    comment.approve!
    assert comment.reload.approved?
  end

  test "reject! sets not approved" do
    comment = comments(:one)
    comment.reject!("Spam")
    refute comment.reload.approved?
  end

  test "reply association" do
    parent = comments(:one)
    reply = comments(:reply_one)
    assert_equal parent, reply.parent
    assert_includes parent.replies, reply
  end
end
