# frozen_string_literal: true

class BlogPostStat < ApplicationRecord
  # This model represents the blog_post_stats database view
  self.table_name = "blog_post_stats"

  # Since this is a view, we don't want to allow modifications
  def readonly?
    true
  end

  # Associations (these are read-only)
  belongs_to :author, class_name: "User", foreign_key: "author_email", primary_key: "email"
  belongs_to :category, class_name: "Category", foreign_key: "category_name", primary_key: "name"

  # Scopes for common queries
  scope :published, -> { where(published: true) }
  scope :draft, -> { where(published: false) }
  scope :viral, -> { where(popularity_level: "viral") }
  scope :popular, -> { where(popularity_level: "popular") }
  scope :trending, -> { where(popularity_level: "trending") }
  scope :high_engagement, -> { where(engagement_level: "high_engagement") }
  scope :medium_engagement, -> { where(engagement_level: "medium_engagement") }
  scope :recent, -> { order(created_at: :desc) }
  scope :most_viewed, -> { order(view_count: :desc) }
  scope :most_liked, -> { order(likes_count: :desc) }
  scope :most_commented, -> { order(comments_count: :desc) }

  # Class methods for analytics
  def self.top_performers(limit = 10)
    published.order(engagement_score: :desc).limit(limit)
  end

  def self.by_popularity_level(level)
    where(popularity_level: level)
  end

  def self.by_engagement_level(level)
    where(engagement_level: level)
  end

  def self.by_author(author_name)
    where(author_name: author_name)
  end

  def self.by_category(category_name)
    where(category_name: category_name)
  end

  def self.created_between(start_date, end_date)
    where(created_at: start_date..end_date)
  end

  # Instance methods
  def engagement_score
    view_count + (likes_count * 5) + (comments_count * 3)
  end

  def engagement_rate
    return 0 if view_count.zero?
    ((likes_count + comments_count).to_f / view_count * 100).round(2)
  end

  def reading_time_estimate
    # Estimate based on view_count and engagement
    base_time = 3 # minutes
    engagement_bonus = (engagement_score / 1000.0).round(1)
    [ base_time + engagement_bonus, 1 ].max
  end

  def performance_summary
    {
      views: view_count,
      likes: likes_count,
      comments: comments_count,
      engagement_score: engagement_score,
      engagement_rate: "#{engagement_rate}%",
      popularity: popularity_level,
      engagement: engagement_level
    }
  end
end
