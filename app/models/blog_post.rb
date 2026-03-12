class BlogPost < ApplicationRecord
  # FriendlyId configuration (temporarily disabled)
  # extend FriendlyId
  # friendly_id :title, use: [:slugged, :history]

  # Associations
  belongs_to :user
  belongs_to :category, optional: true
  has_many :comments, dependent: :destroy
  has_many :approved_comments, -> { approved }, class_name: "Comment"
  has_many :likes, dependent: :destroy
  has_many :liking_users, through: :likes, source: :user
  has_many :blog_post_tags, dependent: :destroy
  has_many :tags, through: :blog_post_tags

  # Rich text and file attachments with security validation
  has_rich_text :body
  has_one_attached :meta_image
  has_one_attached :banner_image

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 255 }
  validates :body, presence: true
  validates :meta_title, length: { maximum: 255 }, allow_blank: true
  validates :meta_description, length: { maximum: 500 }, allow_blank: true

  # File upload security validations
  validate :meta_image_content_type
  validate :meta_image_size
  validate :banner_image_content_type
  validate :banner_image_size

  # Scopes for better query performance
  scope :published, -> { where(published: true) }
  scope :draft, -> { where(published: false) }
  scope :recent, -> { order(created_at: :desc) }
  scope :popular, -> { order(view_count: :desc) }
  scope :by_user, ->(user) { where(user: user) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_tag, ->(tag) { joins(:tags).where(tags: { id: tag.id }) }
  # body is in Action Text, not a column; search by title only
  scope :search, ->(query) { where("title ILIKE ?", "%#{query}%") }

  # Ransack configuration
  # body is rich text (Action Text), not a column; search by title and meta only
  def self.ransackable_attributes(auth_object = nil)
    %w[title meta_description meta_title tags created_at updated_at view_count published]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[user category tags]
  end

  # Callbacks
  before_save :set_slug
  before_save :set_meta_defaults
  after_update :notify_author_if_published

  # Instance methods
  def display_title
    meta_title.presence || title
  end

  def display_description
    meta_description.presence || ActionController::Base.helpers.truncate(ActionController::Base.helpers.strip_tags(body.to_s), length: 160)
  end

  def slug
    title.parameterize
  end

  def reading_time
    # Estimate reading time based on word count
    word_count = body.to_s.split.length
    minutes = (word_count / 200.0).ceil
    "#{minutes} min read"
  end

  def increment_view_count!
    increment!(:view_count)
  end

  def liked_by?(user)
    return false unless user
    likes.exists?(user: user)
  end

  def like_count
    likes_count || likes.count
  end

  # FriendlyId methods (temporarily disabled)
  # def should_generate_new_friendly_id?
  #   title_changed? || super
  # end

  private

  def set_slug
    self.slug = title.parameterize if title_changed?
  end

  def set_meta_defaults
    self.meta_title = title if meta_title.blank?
    self.meta_description = ActionController::Base.helpers.truncate(ActionController::Base.helpers.strip_tags(body.to_s), length: 160) if meta_description.blank?
  end

  def meta_image_content_type
    return unless meta_image.attached?

    allowed_types = [ "image/png", "image/jpg", "image/jpeg", "image/gif", "image/webp" ]
    unless allowed_types.include?(meta_image.content_type)
      errors.add(:meta_image, "must be a valid image format (PNG, JPG, JPEG, GIF, WebP)")
    end
  end

  def meta_image_size
    return unless meta_image.attached?

    if meta_image.byte_size > 10.megabytes
      errors.add(:meta_image, "must be less than 10MB")
    end
  end

  def banner_image_content_type
    return unless banner_image.attached?

    allowed_types = [ "image/png", "image/jpg", "image/jpeg", "image/gif", "image/webp" ]
    unless allowed_types.include?(banner_image.content_type)
      errors.add(:banner_image, "must be a valid image format (PNG, JPG, JPEG, GIF, WebP)")
    end
  end

  def banner_image_size
    return unless banner_image.attached?

    if banner_image.byte_size > 10.megabytes
      errors.add(:banner_image, "must be less than 10MB")
    end
  end

  def notify_author_if_published
    # Send notification if post was just published
    if saved_change_to_published? && published?
      NotificationMailer.post_published_notification(self).deliver_later
    end
  end

  # Complex operations with explicit transactions
  def self.create_with_tags_and_category(attributes, tag_names = [], category_id = nil)
    ActiveRecord::Base.transaction do
      # Create the blog post
      blog_post = create!(attributes)

      # Associate category if provided
      if category_id.present?
        category = Category.find(category_id)
        blog_post.update!(category: category)
      end

      # Create and associate tags
      tag_names.each do |tag_name|
        tag = Tag.find_or_create_by!(name: tag_name.strip.downcase) do |t|
          t.slug = tag_name.strip.parameterize
        end
        blog_post.tags << tag unless blog_post.tags.include?(tag)
      end

      # Send notification if published
      if blog_post.published?
        NotificationMailer.post_published_notification(blog_post).deliver_later
      end

      blog_post
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create blog post with tags: #{e.message}"
    raise e
  end

  def update_with_tags_and_category(attributes, tag_names = [], category_id = nil)
    ActiveRecord::Base.transaction do
      # Update the blog post
      update!(attributes)

      # Update category
      if category_id.present?
        category = Category.find(category_id)
        update!(category: category)
      elsif category_id == ""
        update!(category: nil)
      end

      # Update tags
      if tag_names.present?
        # Remove existing tags
        tags.clear

        # Add new tags
        tag_names.each do |tag_name|
          tag = Tag.find_or_create_by!(name: tag_name.strip.downcase) do |t|
            t.slug = tag_name.strip.parameterize
          end
          tags << tag unless tags.include?(tag)
        end
      end

      # Send notification if just published
      if saved_change_to_published? && published?
        NotificationMailer.post_published_notification(self).deliver_later
      end

      self
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to update blog post with tags: #{e.message}"
    raise e
  end

  def delete_with_cleanup
    ActiveRecord::Base.transaction do
      # Delete associated records
      comments.destroy_all
      likes.destroy_all
      blog_post_tags.destroy_all

      # Delete the blog post
      destroy!

      # Clean up orphaned tags (optional)
      Tag.left_joins(:blog_post_tags)
         .where(blog_post_tags: { id: nil })
         .destroy_all
    end
  rescue ActiveRecord::RecordNotDestroyed => e
    Rails.logger.error "Failed to delete blog post: #{e.message}"
    raise e
  end

  # Cache invalidation callbacks
  after_update :expire_cache
  after_destroy :expire_cache

  private

  def expire_cache
    # Expire blog post specific cache
    Rails.cache.delete_matched("views/blog_posts/#{id}-*")

    # Expire blog post index cache
    Rails.cache.delete_matched("blog_posts_index_*")

    # Expire individual blog post cache
    Rails.cache.delete_matched("blog_post_#{id}_*")

    # Expire related caches
    Rails.cache.delete_matched("views/comments/*")

    # Expire sidebar cache
    Rails.cache.delete("sidebar_data")

    Rails.logger.info "Cache expired for blog post #{id}"
  end
end
