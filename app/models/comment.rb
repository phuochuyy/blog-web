class Comment < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :blog_post
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: 'parent_id', dependent: :destroy

  # Validations
  validates :content, presence: true, length: { minimum: 1, maximum: 1000 }
  validates :user_id, presence: true
  validates :blog_post_id, presence: true

  # Scopes
  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }
  scope :recent, -> { order(created_at: :desc) }
  scope :top_level, -> { where(parent_id: nil) }
  scope :replies, -> { where.not(parent_id: nil) }

  # Callbacks
  before_save :set_default_approval
  after_create :notify_blog_author, if: :should_notify?

  # Instance methods
  def approved?
    approved == true
  end

  def pending?
    approved == false
  end

  def reply?
    parent_id.present?
  end

  def top_level?
    parent_id.nil?
  end

  def depth
    return 0 if top_level?
    parent.depth + 1
  end

  def can_be_edited_by?(user)
    return false unless user
    user == self.user || user.admin?
  end

  def can_be_deleted_by?(user)
    return false unless user
    user == self.user || user.admin? || user == blog_post.user
  end

  private

  def set_default_approval
    # Auto-approve comments from admin users
    self.approved = true if user&.admin?
  end

  def should_notify?
    # Notify if it's a top-level comment and not from the blog post author
    top_level? && user != blog_post.user
  end

  def notify_blog_author
    # TODO: Implement email notification
    # CommentMailer.new_comment_notification(self).deliver_later
  end
end
