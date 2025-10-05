# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    # Guest users can only read published blog posts
    can :read, BlogPost, published: true
    can :read, Comment, approved: true
    can :read, User

    return unless user.present?

    # Authenticated users can read all published content
    can :read, BlogPost, published: true
    can :read, Comment, approved: true
    can :read, User

    # Users can manage their own profile
    can :manage, User, id: user.id

    # Authors can create and manage their own blog posts
    if user.author? || user.admin?
      can :create, BlogPost
      can [ :read, :update, :destroy ], BlogPost, user: user
    end

    # Users can create comments
    can :create, Comment
    can [ :read, :update, :destroy ], Comment, user: user

    # Users can like/unlike blog posts
    can [ :create, :destroy ], Like

    # Admins can do everything
    if user.admin?
      can :manage, :all
    end
  end
end
