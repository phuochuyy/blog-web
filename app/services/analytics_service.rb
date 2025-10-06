# frozen_string_literal: true

class AnalyticsService
  def initialize(date_range = 30.days)
    @date_range = date_range
    @start_date = date_range.ago
    @end_date = Time.current
  end

  # Blog Post Analytics
  def top_performing_posts(limit = 10)
    BlogPostStat.published
                .where(created_at: @start_date..@end_date)
                .order(engagement_score: :desc)
                .limit(limit)
  end

  def posts_by_popularity_level
    BlogPostStat.published
                .where(created_at: @start_date..@end_date)
                .group(:popularity_level)
                .count
  end

  def posts_by_engagement_level
    BlogPostStat.published
                .where(created_at: @start_date..@end_date)
                .group(:engagement_level)
                .count
  end

  def top_authors_by_engagement(limit = 10)
    UserStat.content_creators
            .where(created_at: @start_date..@end_date)
            .order(engagement_score: :desc)
            .limit(limit)
  end

  def top_commenters(limit = 10)
    UserStat.where(created_at: @start_date..@end_date)
            .order(approved_comments: :desc)
            .limit(limit)
  end

  # Daily Activity Analytics
  def daily_activity_trend
    DailyActivityStat.where(activity_date: @start_date..@end_date)
                     .order(:activity_date)
                     .pluck(:activity_date, :posts_published, :comments_created, :likes_given)
  end

  def weekly_activity_summary
    DailyActivityStat.where(activity_date: @start_date..@end_date)
                     .group("DATE_TRUNC('week', activity_date)")
                     .sum(:posts_published)
  end

  def average_daily_metrics
    stats = DailyActivityStat.where(activity_date: @start_date..@end_date)

    {
      posts_published: stats.average(:posts_published)&.round(2) || 0,
      comments_created: stats.average(:comments_created)&.round(2) || 0,
      likes_given: stats.average(:likes_given)&.round(2) || 0,
      new_users: stats.average(:new_users)&.round(2) || 0,
      total_views: stats.average(:total_views)&.round(2) || 0
    }
  end

  # Content Performance Analytics
  def content_performance_by_category
    BlogPostStat.published
                .where(created_at: @start_date..@end_date)
                .where.not(category_name: nil)
                .group(:category_name)
                .group("popularity_level")
                .count
  end

  def engagement_trends
    DailyActivityStat.where(activity_date: @start_date..@end_date)
                     .group("DATE(activity_date)")
                     .sum("total_views + total_likes")
  end

  # User Analytics
  def user_growth_trend
    UserStat.where(created_at: @start_date..@end_date)
            .group("DATE(created_at)")
            .count
  end

  def user_activity_distribution
    UserStat.where(created_at: @start_date..@end_date)
            .group(:user_status)
            .count
  end

  def top_contributors(limit = 10)
    UserStat.where(created_at: @start_date..@end_date)
            .order("published_posts DESC, approved_comments DESC")
            .limit(limit)
  end

  # Comprehensive Dashboard Data
  def dashboard_summary
    {
      period: {
        start_date: @start_date,
        end_date: @end_date,
        days: @date_range.to_i / 1.day
      },
      content: {
        total_posts: BlogPostStat.published.where(created_at: @start_date..@end_date).count,
        total_comments: DailyActivityStat.where(activity_date: @start_date..@end_date).sum(:comments_created),
        total_likes: DailyActivityStat.where(activity_date: @start_date..@end_date).sum(:likes_given),
        total_views: DailyActivityStat.where(activity_date: @start_date..@end_date).sum(:total_views)
      },
      users: {
        new_users: DailyActivityStat.where(activity_date: @start_date..@end_date).sum(:new_users),
        active_authors: UserStat.active.where(created_at: @start_date..@end_date).count,
        top_contributors: top_contributors(5)
      },
      engagement: {
        top_posts: top_performing_posts(5),
        top_commenters: top_commenters(5),
        daily_trend: daily_activity_trend.last(7) # Last 7 days
      },
      performance: {
        average_daily: average_daily_metrics,
        popularity_distribution: posts_by_popularity_level,
        engagement_distribution: posts_by_engagement_level
      }
    }
  end

  # Export data for reports
  def export_data(format = :json)
    data = dashboard_summary

    case format
    when :json
      data.to_json
    when :csv
      # Convert to CSV format (simplified)
      CSV.generate do |csv|
        csv << [ "Metric", "Value" ]
        data[:content].each { |k, v| csv << [ k.to_s.humanize, v ] }
        data[:users].each { |k, v| csv << [ k.to_s.humanize, v ] }
      end
    else
      data
    end
  end

  private

  def engagement_score(posts, likes, comments)
    posts + (likes * 5) + (comments * 3)
  end
end
