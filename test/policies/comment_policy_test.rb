# frozen_string_literal: true

require "test_helper"

class CommentPolicyTest < ActiveSupport::TestCase
  setup do
    @blog_post = blog_posts(:one)
    @comment = comments(:one)
    @author = users(:one)   # post author
    @reader = users(:two)   # comment author
    @admin = users(:admin)
  end

  test "index? is true" do
    assert CommentPolicy.new(nil, @comment).index?
  end

  test "show? true for approved comment or owner or post author or admin" do
    @comment.update!(approved: true)
    assert CommentPolicy.new(nil, @comment).show?
    assert CommentPolicy.new(@reader, @comment).show?
    assert CommentPolicy.new(@author, @comment).show?
    assert CommentPolicy.new(@admin, @comment).show?
  end

  test "show? true for comment author when not approved" do
    @comment.update!(approved: false)
    refute CommentPolicy.new(nil, @comment).show?
    assert CommentPolicy.new(@reader, @comment).show?
    assert CommentPolicy.new(@author, @comment).show?
    assert CommentPolicy.new(@admin, @comment).show?
  end

  test "create? requires signed-in user" do
    refute CommentPolicy.new(nil, Comment.new).create?
    assert CommentPolicy.new(@reader, Comment.new).create?
  end

  test "update? only for comment author or admin" do
    refute CommentPolicy.new(nil, @comment).update?
    refute CommentPolicy.new(@author, @comment).update? # post author cannot edit others' comments
    assert CommentPolicy.new(@reader, @comment).update?
    assert CommentPolicy.new(@admin, @comment).update?
  end

  test "destroy? for comment author or admin only" do
    refute CommentPolicy.new(nil, @comment).destroy?
    assert CommentPolicy.new(@reader, @comment).destroy?  # comment author
    refute CommentPolicy.new(@author, @comment).destroy?  # post author cannot delete others' comments
    assert CommentPolicy.new(@admin, @comment).destroy?
  end

  test "moderate? only for admin or post author" do
    refute CommentPolicy.new(nil, @comment).moderate?
    refute CommentPolicy.new(@reader, @comment).moderate?
    assert CommentPolicy.new(@author, @comment).moderate?
    assert CommentPolicy.new(@admin, @comment).moderate?
  end
end
