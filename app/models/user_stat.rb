# frozen_string_literal: true

class UserStat < ApplicationRecord
  # This model represents the user_stats database view
  self.table_name = "user_stats"

  # Since this is a view, we don't want to allow modifications
  def readonly?
    true
  end

  # Associations (these are read-only)
  belongs_to :user, foreign_key: "email", primary_key: "email"

  # Scopes for common queries
  scope :active, -> { where(user_status: [ "active_author", "active_commenter" ]) }
  scope :administrators, -> { where(user_type: "administrator") }
  scope :content_creators, -> { where(user_type: "content_creator") }
  scope :community_members, -> { where(user_type: "community_member") }
  scope :locked, -> { where(user_status: "locked") }
  scope :suspicious, -> { where(user_status: "suspicious") }
  scope :top_authors, -> { order(published_posts: :desc) }
  scope :top_commenters, -> { order(approved_comments: :desc) }
  scope :recent, -> { order(created_at: :desc) }

  # Class methods for analytics
  def self.top_content_creators(limit = 10)
    content_creators.order(published_posts: :desc).limit(limit)
  end

  def self.top_commenters(limit = 10)
    order(approved_comments: :desc).limit(limit)
  end

  def self.most_engaged(limit = 10)
    order(total_likes_given: :desc).limit(limit)
  end

  def self.by_user_type(type)
    where(user_type: type)
  end

  def self.by_user_status(status)
    where(user_status: status)
  end

  def self.created_between(start_date, end_date)
    where(created_at: start_date..end_date)
  end

  def self.with_high_engagement
    where("total_likes_received > ? OR total_views_received > ?", 100, 1000)
  end

  # Instance methods
  def engagement_score
    (total_likes_received * 2) + (total_views_received / 10) + (approved_comments * 3)
  end

  def content_creation_rate
    return 0 if days_since_joined.zero?
    (published_posts.to_f / days_since_joined).round(2)
  end

  def comment_activity_rate
    return 0 if days_since_joined.zero?
    (approved_comments.to_f / days_since_joined).round(2)
  end

  def days_since_joined
    (Time.current - created_at).to_i / 1.day
  end

  def is_active?
    user_status.in?([ "active_author", "active_commenter" ])
  end

  def is_administrator?
    user_type == "administrator"
  end

  def is_content_creator?
    user_type == "content_creator"
  end

  def is_community_member?
    user_type == "community_member"
  end

  def performance_summary
    {
      posts: {
        total: total_posts,
        published: published_posts,
        drafts: draft_posts
      },
      engagement: {
        comments: total_comments,
        approved_comments: approved_comments,
        likes_given: total_likes_given,
        likes_received: total_likes_received,
        views_received: total_views_received
      },
      metrics: {
        engagement_score: engagement_score,
        content_creation_rate: content_creation_rate,
        comment_activity_rate: comment_activity_rate,
        days_since_joined: days_since_joined
      },
      status: {
        type: user_type,
        status: user_status,
        active: is_active?
      }
    }
  end
end
