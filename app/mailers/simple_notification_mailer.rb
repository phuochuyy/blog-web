class SimpleNotificationMailer < ApplicationMailer
  # Welcome email for new users
  def welcome_email(user)
    @user = user
    @app_name = "Blog"
    
    mail(
      to: @user.email,
      subject: "Welcome to #{@app_name}! 🎉"
    )
  end

  # Notification when someone comments on user post
  def new_comment_notification(comment)
    @comment = comment
    @blog_post = comment.blog_post
    @commenter = comment.user
    @post_author = @blog_post.user
    @app_name = "Blog"
    
    # Dont send notification if commenter is the post author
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
    @app_name = "Blog"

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
    @app_name = "Blog"

    mail(
      to: @commenter.email,
      subject: "Comment moderation notice"
    )
  end

  # Notification when someone replies to user comment
  def comment_reply_notification(reply_comment)
    @reply = reply_comment
    @original_comment = reply_comment.parent
    @blog_post = reply_comment.blog_post
    @replier = reply_comment.user
    @original_commenter = @original_comment.user
    @app_name = "Blog"
    
    # Dont send notification if replier is the original commenter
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
    @app_name = "Blog"

    mail(
      to: @author.email,
      subject: "Your post has been published! 🚀"
    )
  end

  # Weekly digest for active users
  def weekly_digest(user, posts, comments_count)
    @user = user
    @posts = posts
    @comments_count = comments_count
    @app_name = "Blog"

    mail(
      to: @user.email,
      subject: "Weekly digest from #{@app_name} 📰"
    )
  end
end
