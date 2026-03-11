class NotificationMailer < ApplicationMailer
  # Welcome email for new users
  def welcome_email(user)
    @user = user
    @app_name = app_name
    @app_url = app_url

    mail(
      to: @user.email,
      subject: "Welcome to #{@app_name}! 🎉"
    )
  end

  # Notification when someone comments on user's post
  def new_comment_notification(comment)
    @comment = comment
    @blog_post = comment.blog_post
    @commenter = comment.user
    @post_author = @blog_post.user
    @app_name = app_name
    @app_url = app_url
    @post_url = url_for_record(@blog_post)
    @unsubscribe_url = unsubscribe_url(@post_author)

    # Don't send notification if commenter is the post author
    return if @commenter == @post_author

    mail(
      to: @post_author.email,
      subject: "New comment on your post: #{@blog_post.title}"
    )
  end

  # Notification when comment is approved
  def comment_approved_notification(comment)
    @comment = comment
    @blog_post = comment.blog_post
    @commenter = comment.user
    @app_name = app_name
    @app_url = app_url
    @post_url = url_for_record(@blog_post)
    @unsubscribe_url = unsubscribe_url(@commenter)

    mail(
      to: @commenter.email,
      subject: "Your comment has been approved! ✅"
    )
  end

  # Notification when comment is rejected
  def comment_rejected_notification(comment, reason = nil)
    @comment = comment
    @blog_post = comment.blog_post
    @commenter = comment.user
    @reason = reason
    @app_name = app_name
    @app_url = app_url
    @post_url = url_for_record(@blog_post)
    @unsubscribe_url = unsubscribe_url(@commenter)

    mail(
      to: @commenter.email,
      subject: "Comment moderation notice"
    )
  end

  # Notification when someone replies to user's comment
  def comment_reply_notification(reply_comment)
    @reply = reply_comment
    @original_comment = reply_comment.parent
    @blog_post = reply_comment.blog_post
    @replier = reply_comment.user
    @original_commenter = @original_comment.user
    @app_name = app_name
    @app_url = app_url
    @post_url = url_for_record(@blog_post)
    @unsubscribe_url = unsubscribe_url(@original_commenter)

    # Don't send notification if replier is the original commenter
    return if @replier == @original_commenter

    mail(
      to: @original_commenter.email,
      subject: "Someone replied to your comment on: #{@blog_post.title}"
    )
  end

  # Notification when post is published (for authors)
  def post_published_notification(blog_post)
    @blog_post = blog_post
    @author = blog_post.user
    @app_name = app_name
    @app_url = app_url
    @post_url = url_for_record(@blog_post)
    @unsubscribe_url = unsubscribe_url(@author)

    mail(
      to: @author.email,
      subject: "Your post has been published! 🚀"
    )
  end

  # Account deactivated (locked) by admin
  def account_deactivated_notification(user)
    @user = user
    @app_name = app_name
    @app_url = app_url

    mail(
      to: @user.email,
      subject: "Your #{@app_name} account has been deactivated"
    )
  end

  # Account reactivated (unlocked) by admin
  def account_reactivated_notification(user)
    @user = user
    @app_name = app_name
    @app_url = app_url

    mail(
      to: @user.email,
      subject: "Your #{@app_name} account has been reactivated"
    )
  end

  # Weekly digest for active users
  def weekly_digest(user, posts, comments_count)
    @user = user
    @posts = posts
    @comments_count = comments_count
    @app_name = app_name
    @app_url = app_url
    @unsubscribe_url = unsubscribe_url(@user)

    mail(
      to: @user.email,
      subject: "Weekly digest from #{@app_name} 📰"
    )
  end
end
