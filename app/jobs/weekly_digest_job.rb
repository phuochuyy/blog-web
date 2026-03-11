class WeeklyDigestJob < ApplicationJob
  queue_as :default

  def perform
    # Get active users who have been active in the last month
    active_users = User.joins(:blog_posts)
                      .where(blog_posts: { created_at: 1.month.ago..Time.current })
                      .distinct

    # Get recent posts from the last week
    recent_posts = BlogPost.published
                          .where(created_at: 1.week.ago..Time.current)
                          .includes(:user)
                          .order(created_at: :desc)
                          .limit(5)

    # Get comments count from the last week
    comments_count = Comment.where(created_at: 1.week.ago..Time.current).count

    # Send digest to each active user (pass .to_a so job args are serializable)
    posts_array = recent_posts.to_a
    active_users.find_each do |user|
      NotificationMailer.weekly_digest(user, posts_array, comments_count).deliver_later
    end
  end
end
