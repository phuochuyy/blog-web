class Like < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :blog_post

  # Validations
  validates :user_id, presence: true
  validates :blog_post_id, presence: true
  validates :user_id, uniqueness: { scope: :blog_post_id, message: "has already liked this post" }

  # Scopes
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  after_create :increment_blog_post_likes
  after_destroy :decrement_blog_post_likes

  private

  def increment_blog_post_likes
    blog_post.increment!(:likes_count) if blog_post.respond_to?(:likes_count)
  end

  def decrement_blog_post_likes
    blog_post.decrement!(:likes_count) if blog_post.respond_to?(:likes_count)
  end
end
