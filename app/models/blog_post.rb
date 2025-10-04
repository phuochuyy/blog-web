class BlogPost < ApplicationRecord
  # Associations
  belongs_to :user

  # Rich text and file attachments
  has_rich_text :body
  has_one_attached :meta_image
  has_one_attached :banner_image

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 255 }
  validates :body, presence: true
  validates :meta_title, length: { maximum: 255 }, allow_blank: true
  validates :meta_description, length: { maximum: 500 }, allow_blank: true

  # Scopes for better query performance
  scope :published, -> { where(published: true) }
  scope :draft, -> { where(published: false) }
  scope :recent, -> { order(created_at: :desc) }
  scope :popular, -> { order(view_count: :desc) }
  scope :by_user, ->(user) { where(user: user) }
  scope :search, ->(query) { where("title ILIKE ? OR body ILIKE ?", "%#{query}%", "%#{query}%") }

  # Callbacks
  before_save :set_slug
  before_save :set_meta_defaults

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

  private

  def set_slug
    self.slug = title.parameterize if title_changed?
  end

  def set_meta_defaults
    self.meta_title = title if meta_title.blank?
    self.meta_description = ActionController::Base.helpers.truncate(ActionController::Base.helpers.strip_tags(body.to_s), length: 160) if meta_description.blank?
  end
end
