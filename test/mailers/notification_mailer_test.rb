# frozen_string_literal: true

require "test_helper"

class NotificationMailerTest < ActionMailer::TestCase
  setup do
    @user = users(:one)
    @blog_post = blog_posts(:one)
    @comment = comments(:one)
  end

  test "welcome_email" do
    mail = NotificationMailer.welcome_email(@user)
    assert_equal "Welcome to Blog! 🎉", mail.subject
    assert_equal [ @user.email ], mail.to
    assert_match @user.name, mail.body.encoded
  end

  test "new_comment_notification" do
    mail = NotificationMailer.new_comment_notification(@comment)
    assert_equal "New comment on your post: #{@blog_post.title}", mail.subject
    assert_equal [ @blog_post.user.email ], mail.to
  end

  test "comment_approved_notification" do
    mail = NotificationMailer.comment_approved_notification(@comment)
    assert_equal "Your comment has been approved! ✅", mail.subject
    assert_equal [ @comment.user.email ], mail.to
  end

  test "comment_rejected_notification" do
    mail = NotificationMailer.comment_rejected_notification(@comment, "Spam")
    assert_equal "Comment moderation notice", mail.subject
    assert_equal [ @comment.user.email ], mail.to
  end

  test "post_published_notification" do
    mail = NotificationMailer.post_published_notification(@blog_post)
    assert_equal "Your post has been published! 🚀", mail.subject
    assert_equal [ @blog_post.user.email ], mail.to
  end

  test "weekly_digest" do
    posts = BlogPost.published.limit(2)
    mail = NotificationMailer.weekly_digest(@user, posts, 5)
    assert_equal "Weekly digest from Blog 📰", mail.subject
    assert_equal [ @user.email ], mail.to
  end

  test "account_deactivated_notification" do
    mail = NotificationMailer.account_deactivated_notification(@user)
    assert_equal "Your Blog account has been deactivated", mail.subject
    assert_equal [ @user.email ], mail.to
    assert_match @user.display_name, mail.body.encoded
  end

  test "account_reactivated_notification" do
    mail = NotificationMailer.account_reactivated_notification(@user)
    assert_equal "Your Blog account has been reactivated", mail.subject
    assert_equal [ @user.email ], mail.to
    assert_match @user.display_name, mail.body.encoded
  end
end
