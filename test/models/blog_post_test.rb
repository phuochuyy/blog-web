# frozen_string_literal: true

require "test_helper"

class BlogPostTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
  end

  test "valid with title body and user" do
    post = BlogPost.new(user: @user, title: "Valid title", body: "Body content here.", published: true)
    assert post.valid?
  end

  test "invalid without title" do
    post = blog_posts(:one).dup
    post.title = ""
    post.body = "Body" if post.body.blank?
    refute post.valid?
    assert_includes post.errors[:title], "can't be blank"
  end

  test "invalid without body" do
    post = BlogPost.new(user: @user, title: "Title", body: "", published: true)
    refute post.valid?
    assert_includes post.errors[:body], "can't be blank"
  end

  test "published scope returns only published" do
    published = BlogPost.published
    assert published.all?(&:published?)
    assert_includes published, blog_posts(:one)
    assert_not_includes published, blog_posts(:two)
  end

  test "draft scope returns only drafts" do
    drafts = BlogPost.draft
    assert drafts.all? { |p| !p.published? }
    assert_includes drafts, blog_posts(:two)
  end

  test "increment_view_count! increases view_count by 1" do
    post = blog_posts(:one)
    initial = post.view_count
    post.increment_view_count!
    assert_equal initial + 1, post.reload.view_count
  end

  test "recent orders by created_at desc" do
    ordered = BlogPost.published.recent.limit(3)
    timestamps = ordered.pluck(:created_at)
    assert_equal timestamps, timestamps.sort.reverse
  end

  test "popular orders by view_count desc" do
    ordered = BlogPost.published.popular.limit(3)
    counts = ordered.pluck(:view_count)
    assert_equal counts, counts.sort.reverse
  end
end
