class Category < ApplicationRecord
  # Associations
  belongs_to :parent, class_name: "Category", optional: true
  has_many :children, class_name: "Category", foreign_key: "parent_id", dependent: :destroy
  has_many :blog_posts, dependent: :nullify

  # Validations
  validates :name, presence: true, uniqueness: true, length: { minimum: 1, maximum: 100 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/, message: "can only contain lowercase letters, numbers, and hyphens" }
  validates :color, format: { with: /\A#[0-9a-fA-F]{6}\z/, message: "must be a valid hex color" }
  validate :parent_not_self

  # Callbacks
  before_validation :generate_slug, on: :create
  before_validation :normalize_name

  # Scopes
  scope :root_categories, -> { where(parent_id: nil) }
  scope :subcategories, -> { where.not(parent_id: nil) }
  scope :popular, -> { joins(:blog_posts).group("categories.id").order("COUNT(blog_posts.id) DESC") }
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

  def root?
    parent_id.nil?
  end

  def subcategory?
    !root?
  end

  def full_path
    if parent
      "#{parent.full_path} > #{display_name}"
    else
      display_name
    end
  end

  def all_children
    children.flat_map { |child| [ child ] + child.all_children }
  end

  def all_blog_posts
    BlogPost.where(category_id: [ id ] + all_children.map(&:id))
  end

  private

  def generate_slug
    return if slug.present?

    base_slug = name.parameterize
    self.slug = base_slug

    # Ensure uniqueness
    counter = 1
    while Category.exists?(slug: self.slug)
      self.slug = "#{base_slug}-#{counter}"
      counter += 1
    end
  end

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end

  def parent_not_self
    if parent_id.present? && parent_id == id
      errors.add(:parent_id, "cannot be self")
    end
  end

  # Cache invalidation callbacks
  after_update :expire_cache
  after_destroy :expire_cache

  def expire_cache
    # Expire sidebar cache since categories are part of sidebar
    Rails.cache.delete("sidebar_data")

    # Expire blog post caches that might include category information
    Rails.cache.delete_matched("blog_posts_index_*")

    Rails.logger.info "Cache expired for category #{id}"
  end
end
