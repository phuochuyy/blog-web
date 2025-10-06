namespace :notifications do
  desc "Send weekly digest to active users"
  task weekly_digest: :environment do
    puts "Sending weekly digest emails..."
    WeeklyDigestJob.perform_later
    puts "Weekly digest job queued successfully!"
  end

  desc "Test email notifications"
  task test_emails: :environment do
    puts "Testing email notifications..."
    
    # Test welcome email
    user = User.first
    if user
      puts "Sending welcome email to #{user.email}..."
      NotificationMailer.welcome_email(user).deliver_now
      puts "Welcome email sent!"
    end
    
    # Test comment notification
    comment = Comment.first
    if comment
      puts "Sending comment notification..."
      NotificationMailer.new_comment_notification(comment).deliver_now
      puts "Comment notification sent!"
    end
    
    puts "Email testing completed!"
  end
end
