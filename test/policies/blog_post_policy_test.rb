# frozen_string_literal: true

require "test_helper"

class BlogPostPolicyTest < ActiveSupport::TestCase
  setup do
    @post = blog_posts(:one)
    @author = users(:one)
    @reader = users(:two)
    @admin = users(:admin)
  end

  test "index? is true for everyone" do
    assert BlogPostPolicy.new(nil, @post).index?
    assert BlogPostPolicy.new(@reader, @post).index?
    assert BlogPostPolicy.new(@author, @post).index?
    assert BlogPostPolicy.new(@admin, @post).index?
  end

  test "show? is true for published post" do
    @post.update!(published: true)
    assert BlogPostPolicy.new(nil, @post).show?
    assert BlogPostPolicy.new(@reader, @post).show?
  end

  test "show? is true for author or admin when draft" do
    @post.update!(published: false)
    refute BlogPostPolicy.new(nil, @post).show?
    refute BlogPostPolicy.new(@reader, @post).show?
    assert BlogPostPolicy.new(@author, @post).show?
    assert BlogPostPolicy.new(@admin, @post).show?
  end

  test "create? only for admin or author" do
    refute BlogPostPolicy.new(nil, BlogPost.new).create?
    refute BlogPostPolicy.new(@reader, BlogPost.new).create?
    assert BlogPostPolicy.new(@author, BlogPost.new).create?
    assert BlogPostPolicy.new(@admin, BlogPost.new).create?
  end

  test "update? only for post author or admin" do
    refute BlogPostPolicy.new(nil, @post).update?
    refute BlogPostPolicy.new(@reader, @post).update?
    assert BlogPostPolicy.new(@author, @post).update?
    assert BlogPostPolicy.new(@admin, @post).update?
  end

  test "destroy? only for post author or admin" do
    refute BlogPostPolicy.new(@reader, @post).destroy?
    assert BlogPostPolicy.new(@author, @post).destroy?
    assert BlogPostPolicy.new(@admin, @post).destroy?
  end

  test "scope: guest sees only published" do
    scope = BlogPostPolicy::Scope.new(nil, BlogPost.all).resolve
    assert_includes scope, blog_posts(:one)
    assert_includes scope, blog_posts(:three)
    # Draft (two) is not in published scope
    assert_not_includes scope, blog_posts(:two)
  end

  test "scope: author sees published and own drafts" do
    scope = BlogPostPolicy::Scope.new(@author, BlogPost.all).resolve
    assert scope.include?(@post)
    assert scope.include?(blog_posts(:two)) # draft by author
  end

  test "scope: admin sees all" do
    scope = BlogPostPolicy::Scope.new(@admin, BlogPost.all).resolve
    assert_equal BlogPost.count, scope.count
  end
end
