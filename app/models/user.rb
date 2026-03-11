class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_many :blog_posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :liked_posts, through: :likes, source: :blog_post

  # Profile attachments with security validation
  has_one_attached :avatar

  # Validations
  validates :name, presence: { message: "can't be blank" },
                   length: { minimum: 2, maximum: 50, message: "must be between 2 and 50 characters" },
                   format: { with: /\A[a-zA-ZÀ-ỹ\s0-9]+\z/, message: "can only contain letters, numbers and spaces" }
  validates :email, presence: { message: "can't be blank" },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: "is invalid" },
                    uniqueness: { case_sensitive: false, message: "has already been taken" }
  validates :password, presence: { message: "can't be blank" },
                       length: { minimum: 6, message: "must be at least 6 characters" },
                       confirmation: { message: "confirmation doesn't match" }
  validates :role, presence: { message: "can't be blank" },
                   inclusion: { in: %w[admin author reader], message: "is not valid" }

  # Profile validations
  validates :bio, length: { maximum: 500, message: "must be less than 500 characters" }
  validates :location, length: { maximum: 100, message: "must be less than 100 characters" }
  validates :website, format: { with: URI.regexp(%w[http https]), message: "must be a valid URL" }, allow_blank: true
  validates :twitter, format: { with: /\A@?[a-zA-Z0-9_]+\z/, message: "must be a valid Twitter handle" }, allow_blank: true
  validates :linkedin, format: { with: /\A[a-zA-Z0-9-]+\z/, message: "must be a valid LinkedIn username" }, allow_blank: true
  validates :github, format: { with: /\A[a-zA-Z0-9-]+\z/, message: "must be a valid GitHub username" }, allow_blank: true

  # Avatar validation for security
  validate :avatar_content_type
  validate :avatar_size

  # Set default role
  before_validation :set_default_role, on: :create

  # Send welcome email after user creation
  after_create :send_welcome_email

  # Security callbacks
  before_save :normalize_email
  before_save :normalize_name

  # Enums for roles
  ROLES = %w[admin author reader].freeze

  # Role methods
  def admin?
    role == "admin"
  end

  def author?
    role == "author"
  end

  def reader?
    role == "reader"
  end

  # Permission methods
  def can_create_posts?
    admin? || author?
  end

  def can_edit_post?(post)
    admin? || (author? && post.user == self)
  end

  def can_delete_post?(post)
    admin? || (author? && post.user == self)
  end

  def can_manage_users?
    admin?
  end

  def can_view_admin_panel?
    admin?
  end

  def can_edit_user?(user)
    admin? || self == user
  end

  def can_delete_user?(user)
    admin? && self != user
  end

  # Lock status (public for controller/views)
  def account_locked?
    locked_at.present?
  end

  # Display name
  def display_name
    name.present? ? name : email.split("@").first
  end

  # Profile methods
  def avatar_url
    if avatar.attached?
      Rails.application.routes.url_helpers.rails_blob_path(avatar, only_path: true)
    else
      "https://ui-avatars.com/api/?name=#{display_name}&background=4f46e5&color=fff&size=200"
    end
  rescue StandardError
    # In test or when no request context (e.g. mailer), route helpers may raise (e.g. "Must be called with mount point")
    avatar.attached? ? "/rails/active_storage/blobs/#{avatar.key}" : "https://ui-avatars.com/api/?name=#{display_name}&background=4f46e5&color=fff&size=200"
  end

  def full_bio
    bio.present? ? bio : "No bio available yet."
  end

  def social_links
    {
      website: website,
      twitter: twitter.present? ? "https://twitter.com/#{twitter.gsub('@', '')}" : nil,
      linkedin: linkedin.present? ? "https://linkedin.com/in/#{linkedin}" : nil,
      github: github.present? ? "https://github.com/#{github}" : nil
    }.compact
  end

  def published_posts_count
    blog_posts.published.count
  end

  def total_likes_received
    blog_posts.joins(:likes).count
  end

  def total_comments_count
    comments.approved.count
  end

  private

  def set_default_role
    self.role ||= "reader"
  end

  def normalize_email
    self.email = email.downcase.strip if email.present?
  end

  def normalize_name
    self.name = name.strip.titleize if name.present?
  end

  # Security methods
  def password_strong?
    password.present? && password.length >= 8 &&
    password.match?(/[a-z]/) && password.match?(/[A-Z]/) &&
    password.match?(/\d/) && password.match?(/[^a-zA-Z\d]/)
  end

  def failed_attempts_exceeded?
    failed_attempts >= 5
  end

  # Override Devise methods for better security
  def send_confirmation_instructions
    if !confirmed? && confirmation_token.present?
      super
    end
  end

  def send_reset_password_instructions
    if confirmed? || !confirmation_required?
      super
    end
  end

  # Custom validation for password strength (optional - can be enabled for stronger passwords)
  # validate :password_strength_validation, if: :password_required?

  private

  def send_welcome_email
    NotificationMailer.welcome_email(self).deliver_later
  end

  def password_strength_validation
    return unless password.present?

    unless password.match?(/[a-z]/)
      errors.add(:password, "must contain at least one lowercase letter")
    end

    unless password.match?(/[A-Z]/)
      errors.add(:password, "must contain at least one uppercase letter")
    end

    unless password.match?(/\d/)
      errors.add(:password, "must contain at least one number")
    end

    unless password.match?(/[^a-zA-Z\d]/)
      errors.add(:password, "must contain at least one special character")
    end
  end

  def avatar_content_type
    return unless avatar.attached?

    allowed_types = [ "image/png", "image/jpg", "image/jpeg", "image/gif", "image/webp" ]
    unless allowed_types.include?(avatar.content_type)
      errors.add(:avatar, "must be a valid image format (PNG, JPG, JPEG, GIF, WebP)")
    end
  end

  def avatar_size
    return unless avatar.attached?

    if avatar.byte_size > 5.megabytes
      errors.add(:avatar, "must be less than 5MB")
    end
  end

  # Complex operations with explicit transactions
  def self.create_with_profile(attributes, profile_attributes = {})
    ActiveRecord::Base.transaction do
      user = create!(attributes)

      # Update profile attributes if provided
      if profile_attributes.present?
        user.update!(profile_attributes)
      end

      # Send welcome email
      NotificationMailer.welcome_email(user).deliver_later

      user
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create user with profile: #{e.message}"
    raise e
  end

  def update_profile_with_validation(attributes)
    ActiveRecord::Base.transaction do
      # Validate before updating
      assign_attributes(attributes)

      if valid?
        save!

        # Send notification if email changed
        if saved_change_to_email?
          NotificationMailer.email_changed_notification(self).deliver_later
        end

        self
      else
        raise ActiveRecord::RecordInvalid.new(self)
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to update user profile: #{e.message}"
    raise e
  end

  def deactivate_with_cleanup
    ActiveRecord::Base.transaction do
      # Soft delete: mark as inactive instead of hard delete
      update!(locked_at: Time.current)

      # Gửi email thông báo khóa tài khoản (job đã queue có thể vẫn gửi, không hủy)
      # Send deactivation email
      NotificationMailer.account_deactivated_notification(self).deliver_later
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to deactivate user: #{e.message}"
    raise e
  end

  def reactivate_account
    ActiveRecord::Base.transaction do
      update!(locked_at: nil, failed_attempts: 0)
      NotificationMailer.account_reactivated_notification(self).deliver_later
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to reactivate user: #{e.message}"
    raise e
  end
end
