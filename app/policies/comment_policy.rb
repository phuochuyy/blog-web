class CommentPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user&.admin?

      # Guests see only approved comments; users also see their own.
      base_scope = scope.approved
      return base_scope unless user

      base_scope.or(scope.where(user: user))
    end
  end

  def index?
    true
  end

  def show?
    record.approved? ||
      user&.admin? ||
      record.user == user ||
      record.blog_post.user == user
  end

  def create?
    user.present?
  end

  def new?
    create?
  end

  def update?
    record.can_be_edited_by?(user)
  end

  def edit?
    update?
  end

  def destroy?
    record.can_be_deleted_by?(user)
  end

  # For approve/disapprove actions
  def moderate?
    user&.admin? || record.blog_post.user == user
  end
end

