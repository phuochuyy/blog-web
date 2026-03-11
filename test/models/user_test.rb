# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valid with required attributes" do
    user = User.new(
      email: "valid@example.com",
      name: "Valid Name",
      password: "password123",
      password_confirmation: "password123",
      role: "reader"
    )
    assert user.valid?
  end

  test "invalid without name" do
    user = User.new(
      email: "other@example.com",
      name: "",
      password: "password123",
      password_confirmation: "password123",
      role: "reader"
    )
    refute user.valid?
    assert user.errors[:name].present?
  end

  test "invalid without email" do
    user = User.new(name: "Name", password: "password123", password_confirmation: "password123", role: "reader")
    refute user.valid?
    assert user.errors[:email].present?
  end

  test "invalid with bad role" do
    user = User.new(
      email: "a@b.com",
      name: "Name",
      password: "password123",
      password_confirmation: "password123",
      role: "superuser"
    )
    refute user.valid?
    assert user.errors[:role].present?
  end

  test "role methods" do
    assert users(:admin).admin?
    refute users(:admin).author?
    assert users(:one).author?
    refute users(:one).admin?
    assert users(:two).reader?
  end

  test "can_create_posts? for admin and author" do
    assert users(:admin).can_create_posts?
    assert users(:one).can_create_posts?
    refute users(:two).can_create_posts?
  end

  test "can_edit_post? for post author or admin" do
    post = blog_posts(:one)
    assert users(:one).can_edit_post?(post)
    assert users(:admin).can_edit_post?(post)
    refute users(:two).can_edit_post?(post)
  end
end
