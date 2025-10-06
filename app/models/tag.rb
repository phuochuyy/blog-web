class Tag < ApplicationRecord
  # Associations
  has_many :blog_post_tags, dependent: :destroy
  has_many :blog_posts, through: :blog_post_tags

  # Validations
  validates :name, presence: true, uniqueness: true, length: { minimum: 1, maximum: 50 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/, message: "can only contain lowercase letters, numbers, and hyphens" }
  validates :color, format: { with: /\A#[0-9a-fA-F]{6}\z/, message: "must be a valid hex color" }

  # Callbacks
  before_validation :generate_slug, on: :create
  before_validation :normalize_name

  # Scopes
  scope :popular, -> { joins(:blog_posts).group("tags.id").order("COUNT(blog_posts.id) DESC") }
  scope :recent, -> { order(created_at: :desc) }
  scope :alphabetical, -> { order(:name) }

  # Instance methods
  def to_param
    slug
  end

  def blog_posts_count
    blog_posts.published.count
  end

  def display_name
    name.titleize
  end

  private

  def generate_slug
    return if slug.present?

    base_slug = name.parameterize
    self.slug = base_slug

    # Ensure uniqueness
    counter = 1
    while Tag.exists?(slug: self.slug)
      self.slug = "#{base_slug}-#{counter}"
      counter += 1
    end
  end

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end

  # Cache invalidation callbacks
  after_update :expire_cache
  after_destroy :expire_cache

  def expire_cache
    # Expire sidebar cache since tags are part of sidebar
    Rails.cache.delete("sidebar_data")

    # Expire blog post caches that might include tag information
    Rails.cache.delete_matched("blog_posts_index_*")

    Rails.logger.info "Cache expired for tag #{id}"
  end
end
