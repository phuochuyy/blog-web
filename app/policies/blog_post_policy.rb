class BlogPostPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user&.admin?

      # Guests and regular users see only published posts;
      # authors additionally see their own posts (drafts included).
      base_scope = scope.published
      return base_scope unless user

      base_scope.or(scope.where(user: user))
    end
  end

  def index?
    true
  end

  def show?
    record.published? || user&.admin? || record.user == user
  end

  def new?
    create?
  end

  def create?
    user&.can_create_posts?
  end

  def edit?
    update?
  end

  def update?
    user&.can_edit_post?(record)
  end

  def destroy?
    user&.can_delete_post?(record)
  end
end

