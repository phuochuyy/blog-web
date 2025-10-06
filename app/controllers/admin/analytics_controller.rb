# frozen_string_literal: true

class Admin::AnalyticsController < ApplicationController
  before_action :require_admin!
  before_action :set_date_range

  def index
    @analytics = AnalyticsService.new(@date_range)
    @dashboard_data = @analytics.dashboard_summary
  end

  def posts
    @analytics = AnalyticsService.new(@date_range)
    @top_posts = @analytics.top_performing_posts(20)
    @popularity_distribution = @analytics.posts_by_popularity_level
    @engagement_distribution = @analytics.posts_by_engagement_level
  end

  def users
    @analytics = AnalyticsService.new(@date_range)
    @top_authors = @analytics.top_authors_by_engagement(20)
    @top_commenters = @analytics.top_commenters(20)
    @user_growth = @analytics.user_growth_trend
    @user_activity = @analytics.user_activity_distribution
  end

  def activity
    @analytics = AnalyticsService.new(@date_range)
    @daily_trend = @analytics.daily_activity_trend
    @weekly_summary = @analytics.weekly_activity_summary
    @average_metrics = @analytics.average_daily_metrics
    @engagement_trends = @analytics.engagement_trends
  end

  def content_performance
    @analytics = AnalyticsService.new(@date_range)
    @category_performance = @analytics.content_performance_by_category
    @top_contributors = @analytics.top_contributors(20)
  end

  def export
    @analytics = AnalyticsService.new(@date_range)

    respond_to do |format|
      format.json do
        send_data @analytics.export_data(:json),
                  filename: "analytics_#{Date.current.strftime('%Y%m%d')}.json",
                  type: "application/json"
      end
      format.csv do
        send_data @analytics.export_data(:csv),
                  filename: "analytics_#{Date.current.strftime('%Y%m%d')}.csv",
                  type: "text/csv"
      end
    end
  end

  private

  def set_date_range
    case params[:period]
    when "week"
      @date_range = 1.week
    when "month"
      @date_range = 1.month
    when "quarter"
      @date_range = 3.months
    when "year"
      @date_range = 1.year
    else
      @date_range = 1.month
    end
  end
end
