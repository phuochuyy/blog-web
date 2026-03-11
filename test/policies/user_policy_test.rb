# frozen_string_literal: true

require "test_helper"

class UserPolicyTest < ActiveSupport::TestCase
  setup do
    @user = users(:two)
    @admin = users(:admin)
  end

  test "index? only for admin" do
    refute UserPolicy.new(nil, User).index?
    refute UserPolicy.new(@user, User).index?
    assert UserPolicy.new(@admin, User).index?
  end

  test "show? for admin or self" do
    refute UserPolicy.new(nil, @user).show?
    assert UserPolicy.new(@user, @user).show?
    refute UserPolicy.new(users(:one), @user).show?
    assert UserPolicy.new(@admin, @user).show?
  end

  test "update? for admin or self" do
    refute UserPolicy.new(nil, @user).update?
    assert UserPolicy.new(@user, @user).update?
    refute UserPolicy.new(users(:one), @user).update?
    assert UserPolicy.new(@admin, @user).update?
  end

  test "destroy? only for admin and not self" do
    refute UserPolicy.new(@user, @user).destroy?
    refute UserPolicy.new(users(:one), @user).destroy?
    assert UserPolicy.new(@admin, @user).destroy?
    refute UserPolicy.new(@admin, @admin).destroy?
  end

  test "scope: non-admin sees only self" do
    scope = UserPolicy::Scope.new(@user, User.all).resolve
    assert_equal [ @user ], scope.to_a
  end

  test "scope: admin sees all" do
    scope = UserPolicy::Scope.new(@admin, User.all).resolve
    assert_equal User.count, scope.count
  end
end
