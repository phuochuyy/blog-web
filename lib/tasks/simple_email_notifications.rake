namespace :simple_notifications do
  desc "Test simple email notifications"
  task :test_emails => :environment do
    puts "Testing simple email notifications..."
    
    # Test welcome email
    user = User.first
    if user
      puts "Sending welcome email to #{user.email}..."
      SimpleNotificationMailer.welcome_email(user).deliver_now
      puts "Welcome email sent!"
    end
    
    # Test comment notification
    comment = Comment.first
    if comment
      puts "Sending comment notification..."
      SimpleNotificationMailer.new_comment_notification(comment).deliver_now
      puts "Comment notification sent!"
    end
    
    puts "Simple email testing completed!"
  end
end
