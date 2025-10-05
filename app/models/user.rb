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

  # Validations
  validates :name, presence: { message: "can't be blank" },
                   length: { minimum: 2, maximum: 50, message: "must be between 2 and 50 characters" },
                   format: { with: /\A[a-zA-ZÀ-ỹ\s]+\z/, message: "can only contain letters and spaces" }
  validates :email, presence: { message: "can't be blank" },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: "is invalid" },
                    uniqueness: { case_sensitive: false, message: "has already been taken" }
  validates :password, presence: { message: "can't be blank" },
                       length: { minimum: 6, message: "must be at least 6 characters" },
                       confirmation: { message: "confirmation doesn't match" }
  validates :role, presence: { message: "can't be blank" },
                   inclusion: { in: %w[admin author reader], message: "is not valid" }

  # Set default role
  before_validation :set_default_role, on: :create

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

  # Display name
  def display_name
    name.present? ? name : email.split("@").first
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

  def account_locked?
    locked_at.present?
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

  # Custom validation for password strength
  # validate :password_strength_validation, if: :password_required?

  private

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
end
