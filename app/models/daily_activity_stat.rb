# frozen_string_literal: true

class DailyActivityStat < ApplicationRecord
  # This model represents the daily_activity_stats database view
  self.table_name = "daily_activity_stats"

  # Since this is a view, we don't want to allow modifications
  def readonly?
    true
  end

  # Scopes for common queries
  scope :recent, -> { order(activity_date: :desc) }
  scope :this_week, -> { where(activity_date: 1.week.ago..Time.current) }
  scope :this_month, -> { where(activity_date: 1.month.ago..Time.current) }
  scope :high_activity, -> { where("posts_published > ? OR comments_created > ?", 5, 20) }
  scope :with_posts, -> { where("posts_created > 0") }
  scope :with_comments, -> { where("comments_created > 0") }
  scope :with_likes, -> { where("likes_given > 0") }

  # Class methods for analytics
  def self.weekly_summary
    this_week.group_by_day(:activity_date).sum(:posts_published)
  end

  def self.monthly_summary
    this_month.group_by_week(:activity_date).sum(:posts_published)
  end

  def self.top_activity_days(limit = 10)
    order(posts_published: :desc, comments_created: :desc).limit(limit)
  end

  def self.activity_trend(days = 30)
    where(activity_date: days.days.ago..Time.current)
      .order(:activity_date)
      .pluck(:activity_date, :posts_published, :comments_created, :likes_given)
  end

  def self.average_daily_activity(days = 30)
    recent.limit(days).average(:posts_published)
  end

  def self.total_engagement(days = 30)
    where(activity_date: days.days.ago..Time.current)
      .sum("total_views + total_likes")
  end

  # Instance methods
  def total_engagement
    total_views + total_likes
  end

  def engagement_rate
    return 0 if posts_published.zero?
    (total_engagement.to_f / posts_published).round(2)
  end

  def activity_score
    (posts_published * 10) + (comments_created * 2) + (likes_given * 1) + (new_users * 5)
  end

  def is_high_activity?
    posts_published > 5 || comments_created > 20 || new_users > 3
  end

  def is_weekend?
    activity_date.saturday? || activity_date.sunday?
  end

  def day_of_week
    activity_date.strftime("%A")
  end

  def performance_summary
    {
      date: activity_date,
      day_of_week: day_of_week,
      is_weekend: is_weekend?,
      content: {
        posts_created: posts_created,
        posts_published: posts_published
      },
      engagement: {
        comments_created: comments_created,
        comments_approved: comments_approved,
        likes_given: likes_given,
        total_views: total_views,
        total_likes: total_likes
      },
      growth: {
        new_users: new_users
      },
      metrics: {
        total_engagement: total_engagement,
        engagement_rate: engagement_rate,
        activity_score: activity_score,
        is_high_activity: is_high_activity?
      }
    }
  end
end
