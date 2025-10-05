class BlogPostTag < ApplicationRecord
  # Associations
  belongs_to :blog_post
  belongs_to :tag

  # Validations
  validates :blog_post_id, uniqueness: { scope: :tag_id, message: "already has this tag" }
end
