class Comment < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :blog_post
  belongs_to :parent, class_name: "Comment", optional: true
  has_many :replies, class_name: "Comment", foreign_key: "parent_id", dependent: :destroy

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

  def approve!
    update!(approved: true)
    NotificationMailer.comment_approved_notification(self).deliver_later
  end

  def reject!(reason = nil)
    update!(approved: false)
    NotificationMailer.comment_rejected_notification(self, reason).deliver_later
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
    # Send email notification to blog post author
    NotificationMailer.new_comment_notification(self).deliver_later

    # Also notify if this is a reply to another comment
    if reply? && parent.user != user && parent.user != blog_post.user
      NotificationMailer.comment_reply_notification(self).deliver_later
    end
  end

  # Complex operations with explicit transactions
  def self.create_with_notifications(attributes)
    ActiveRecord::Base.transaction do
      comment = create!(attributes)

      # Send notifications if needed
      if comment.should_notify?
        NotificationMailer.new_comment_notification(comment).deliver_later

        # Notify parent comment author if this is a reply
        if comment.reply? && comment.parent.user != comment.user && comment.parent.user != comment.blog_post.user
          NotificationMailer.comment_reply_notification(comment).deliver_later
        end
      end

      comment
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create comment: #{e.message}"
    raise e
  end

  def approve_with_notification!
    ActiveRecord::Base.transaction do
      update!(approved: true)
      NotificationMailer.comment_approved_notification(self).deliver_later
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to approve comment: #{e.message}"
    raise e
  end

  def reject_with_notification!(reason = nil)
    ActiveRecord::Base.transaction do
      update!(approved: false)
      NotificationMailer.comment_rejected_notification(self, reason).deliver_later
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to reject comment: #{e.message}"
    raise e
  end

  def delete_with_cleanup
    ActiveRecord::Base.transaction do
      # Delete all replies first
      replies.destroy_all

      # Delete the comment
      destroy!
    end
  rescue ActiveRecord::RecordNotDestroyed => e
    Rails.logger.error "Failed to delete comment: #{e.message}"
    raise e
  end

  # Cache invalidation callbacks
  after_update :expire_cache
  after_destroy :expire_cache

  private

  def expire_cache
    # Expire comment specific cache
    Rails.cache.delete_matched("views/comments/#{id}-*")

    # Expire blog post cache since comments are part of blog post view
    Rails.cache.delete_matched("views/blog_posts/#{blog_post_id}-*")
    Rails.cache.delete_matched("blog_post_#{blog_post_id}_*")

    # Expire parent comment cache if this is a reply
    if parent_id.present?
      Rails.cache.delete_matched("views/comments/#{parent_id}-*")
    end

    Rails.logger.info "Cache expired for comment #{id}"
  end
end
