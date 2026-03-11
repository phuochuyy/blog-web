class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user&.admin?

      scope.where(id: user&.id)
    end
  end

  def index?
    user&.admin?
  end

  def show?
    user&.admin? || record == user
  end

  def update?
    user&.admin? || record == user
  end

  def edit?
    update?
  end

  def destroy?
    user&.admin? && record != user
  end
end

