# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Starting seed data creation..."

# Clear existing data (only in development)
if Rails.env.development?
  puts "🧹 Clearing existing data..."
  BlogPost.destroy_all
  User.destroy_all
end

# Create Users
puts "👥 Creating users..."

# Admin user
admin = User.find_or_create_by!(email: "admin@blog.com") do |user|
  user.name = "Admin User"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "admin"
  user.confirmed_at = Time.current
end

# Author users
author1 = User.find_or_create_by!(email: "author1@blog.com") do |user|
  user.name = "Nguyễn Văn An"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author2 = User.find_or_create_by!(email: "author2@blog.com") do |user|
  user.name = "Trần Thị Bình"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author3 = User.find_or_create_by!(email: "author3@blog.com") do |user|
  user.name = "Lê Minh Cường"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

# Reader users
reader1 = User.find_or_create_by!(email: "reader1@blog.com") do |user|
  user.name = "Phạm Thị Dung"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader2 = User.find_or_create_by!(email: "reader2@blog.com") do |user|
  user.name = "Hoàng Văn Em"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

puts "✅ Created #{User.count} users"

# Create Blog Posts
puts "📝 Creating blog posts..."

# Technology posts
tech_posts = [
  {
    title: "Lập trình Ruby on Rails từ cơ bản đến nâng cao",
    body: "<h2>Giới thiệu về Ruby on Rails</h2><p>Ruby on Rails là một framework web mạnh mẽ được xây dựng bằng ngôn ngữ Ruby. Nó tuân theo nguyên tắc 'Convention over Configuration' giúp developers có thể phát triển ứng dụng web một cách nhanh chóng và hiệu quả.</p><h3>Ưu điểm của Rails</h3><ul><li>Phát triển nhanh chóng</li><li>Cộng đồng lớn và hỗ trợ tốt</li><li>Bảo mật cao</li><li>Dễ bảo trì</li></ul><p>Trong bài viết này, chúng ta sẽ tìm hiểu cách xây dựng một ứng dụng blog đơn giản sử dụng Rails.</p>",
    meta_title: "Học Ruby on Rails - Hướng dẫn từ A đến Z",
    meta_description: "Học Ruby on Rails từ cơ bản đến nâng cao. Tìm hiểu cách xây dựng ứng dụng web với Rails framework mạnh mẽ.",
    tags: [ "ruby", "rails", "web development", "programming" ],
    published: true,
    view_count: rand(100..1000)
  },
  {
    title: "JavaScript ES6+ - Những tính năng mới bạn cần biết",
    body: "<h2>JavaScript ES6+ và những cải tiến</h2><p>ES6 (ECMAScript 2015) đã mang đến nhiều tính năng mới giúp JavaScript trở nên mạnh mẽ và dễ sử dụng hơn. Từ arrow functions đến destructuring, async/await đến modules.</p><h3>Các tính năng nổi bật</h3><ul><li>Arrow Functions</li><li>Template Literals</li><li>Destructuring Assignment</li><li>Classes</li><li>Modules</li><li>Async/Await</li></ul><p>Hãy cùng khám phá những tính năng này qua các ví dụ thực tế.</p>",
    meta_title: "JavaScript ES6+ - Tính năng mới và cách sử dụng",
    meta_description: "Tìm hiểu các tính năng mới trong JavaScript ES6+ như arrow functions, destructuring, async/await và cách áp dụng vào dự án thực tế.",
    tags: [ "javascript", "es6", "programming", "web development" ],
    published: true,
    view_count: rand(200..1500)
  },
  {
    title: "Docker cho Developers - Container hóa ứng dụng",
    body: "<h2>Docker là gì và tại sao nên sử dụng?</h2><p>Docker là một platform cho phép bạn đóng gói ứng dụng và các dependencies của nó vào trong một container. Điều này giúp ứng dụng chạy nhất quán trên mọi môi trường.</p><h3>Lợi ích của Docker</h3><ul><li>Consistency across environments</li><li>Easy deployment</li><li>Resource efficiency</li><li>Scalability</li></ul><p>Trong bài viết này, chúng ta sẽ học cách container hóa một ứng dụng Rails.</p>",
    meta_title: "Docker cho Developers - Hướng dẫn container hóa ứng dụng",
    meta_description: "Học Docker từ cơ bản. Tìm hiểu cách container hóa ứng dụng Rails và deploy với Docker.",
    tags: [ "docker", "containers", "deployment", "devops" ],
    published: true,
    view_count: rand(150..800)
  }
]

# Lifestyle posts
lifestyle_posts = [
  {
    title: "10 thói quen tốt cho sức khỏe của developer",
    body: "<h2>Chăm sóc sức khỏe khi làm việc với máy tính</h2><p>Làm việc với máy tính trong thời gian dài có thể ảnh hưởng đến sức khỏe. Dưới đây là 10 thói quen tốt mà mọi developer nên áp dụng.</p><h3>Danh sách thói quen tốt</h3><ol><li>Nghỉ giải lao thường xuyên</li><li>Tập thể dục mắt</li><li>Giữ tư thế ngồi đúng</li><li>Uống đủ nước</li><li>Ăn uống lành mạnh</li><li>Ngủ đủ giấc</li><li>Tập thể dục thường xuyên</li><li>Quản lý stress</li><li>Học hỏi liên tục</li><li>Cân bằng công việc và cuộc sống</li></ol>",
    meta_title: "10 thói quen tốt cho sức khỏe developer",
    meta_description: "Khám phá 10 thói quen tốt giúp developer duy trì sức khỏe và năng suất làm việc cao.",
    tags: [ "health", "lifestyle", "productivity", "developer" ],
    published: true,
    view_count: rand(300..1200)
  },
  {
    title: "Cách quản lý thời gian hiệu quả cho freelancer",
    body: "<h2>Quản lý thời gian - Kỹ năng quan trọng của freelancer</h2><p>Làm freelancer đòi hỏi khả năng quản lý thời gian tốt. Không có sếp hay đồng nghiệp nhắc nhở, bạn phải tự quản lý công việc của mình.</p><h3>Phương pháp quản lý thời gian</h3><ul><li>Pomodoro Technique</li><li>Time blocking</li><li>Task prioritization</li><li>Setting boundaries</li><li>Using productivity tools</li></ul><p>Hãy cùng tìm hiểu chi tiết từng phương pháp và cách áp dụng vào công việc hàng ngày.</p>",
    meta_title: "Quản lý thời gian hiệu quả cho freelancer",
    meta_description: "Học cách quản lý thời gian hiệu quả khi làm freelancer. Các phương pháp và công cụ hữu ích.",
    tags: [ "time management", "freelancing", "productivity", "work-life balance" ],
    published: true,
    view_count: rand(250..900)
  }
]

# Business posts
business_posts = [
  {
    title: "Khởi nghiệp công nghệ - Những điều cần biết",
    body: "<h2>Hành trình khởi nghiệp trong lĩnh vực công nghệ</h2><p>Khởi nghiệp trong lĩnh vực công nghệ có nhiều cơ hội nhưng cũng không ít thách thức. Dưới đây là những điều quan trọng bạn cần biết.</p><h3>Những yếu tố quan trọng</h3><ul><li>Xác định vấn đề cần giải quyết</li><li>Nghiên cứu thị trường</li><li>Xây dựng MVP</li><li>Tìm kiếm funding</li><li>Xây dựng team</li><li>Marketing và sales</li></ul><p>Mỗi bước đều có những thách thức riêng và cần được thực hiện một cách cẩn thận.</p>",
    meta_title: "Khởi nghiệp công nghệ - Hướng dẫn từ A đến Z",
    meta_description: "Tìm hiểu về khởi nghiệp trong lĩnh vực công nghệ. Những điều cần biết và cách vượt qua thách thức.",
    tags: [ "startup", "technology", "entrepreneurship", "business" ],
    published: true,
    view_count: rand(400..1800)
  },
  {
    title: "Remote Work - Tương lai của công việc",
    body: "<h2>Làm việc từ xa - Xu hướng mới</h2><p>Remote work đã trở thành xu hướng không thể đảo ngược, đặc biệt sau đại dịch COVID-19. Nhiều công ty đã chuyển sang mô hình làm việc từ xa hoàn toàn hoặc hybrid.</p><h3>Ưu điểm của Remote Work</h3><ul><li>Linh hoạt về thời gian và địa điểm</li><li>Tiết kiệm chi phí đi lại</li><li>Tăng năng suất làm việc</li><li>Cân bằng cuộc sống tốt hơn</li></ul><h3>Thách thức cần vượt qua</h3><ul><li>Giao tiếp và cộng tác</li><li>Quản lý thời gian</li><li>Môi trường làm việc</li><li>Kết nối với đồng nghiệp</li></ul>",
    meta_title: "Remote Work - Xu hướng và tương lai của công việc",
    meta_description: "Khám phá xu hướng remote work, ưu điểm, thách thức và cách làm việc hiệu quả từ xa.",
    tags: [ "remote work", "work from home", "productivity", "future of work" ],
    published: true,
    view_count: rand(350..1400)
  }
]

# Tutorial posts
tutorial_posts = [
  {
    title: "Hướng dẫn setup môi trường phát triển Rails",
    body: "<h2>Setup môi trường phát triển Rails hoàn chỉnh</h2><p>Việc setup môi trường phát triển đúng cách là bước đầu tiên quan trọng trong việc học Rails. Bài viết này sẽ hướng dẫn bạn từng bước một cách chi tiết.</p><h3>Các bước setup</h3><ol><li>Cài đặt Ruby</li><li>Cài đặt Rails</li><li>Setup database</li><li>Cài đặt editor/IDE</li><li>Setup version control</li><li>Test môi trường</li></ol><p>Mỗi bước đều có hướng dẫn chi tiết và các lưu ý quan trọng.</p>",
    meta_title: "Setup môi trường phát triển Rails - Hướng dẫn chi tiết",
    meta_description: "Hướng dẫn setup môi trường phát triển Rails từ A đến Z. Cài đặt Ruby, Rails, database và các công cụ cần thiết.",
    tags: [ "rails", "setup", "development environment", "tutorial" ],
    published: true,
    view_count: rand(500..2000)
  },
  {
    title: "Git và GitHub - Hướng dẫn cho người mới bắt đầu",
    body: "<h2>Version Control với Git và GitHub</h2><p>Git là một hệ thống quản lý phiên bản phân tán, được sử dụng rộng rãi trong phát triển phần mềm. GitHub là nền tảng lưu trữ code phổ biến nhất.</p><h3>Những lệnh Git cơ bản</h3><ul><li>git init</li><li>git add</li><li>git commit</li><li>git push</li><li>git pull</li><li>git branch</li><li>git merge</li></ul><p>Chúng ta sẽ tìm hiểu từng lệnh với ví dụ thực tế.</p>",
    meta_title: "Git và GitHub - Hướng dẫn cho người mới bắt đầu",
    meta_description: "Học Git và GitHub từ cơ bản. Hướng dẫn các lệnh Git quan trọng và cách sử dụng GitHub hiệu quả.",
    tags: [ "git", "github", "version control", "tutorial" ],
    published: true,
    view_count: rand(600..2500)
  }
]

# Create blog posts
all_posts = tech_posts + lifestyle_posts + business_posts + tutorial_posts
authors = [ author1, author2, author3 ]

all_posts.each_with_index do |post_data, index|
  author = authors[index % authors.length]

  blog_post = BlogPost.find_or_create_by!(title: post_data[:title]) do |post|
    post.user = author
    post.body = post_data[:body]
    post.meta_title = post_data[:meta_title]
    post.meta_description = post_data[:meta_description]
    post.published = post_data[:published]
    post.view_count = post_data[:view_count]
    post.created_at = rand(30.days.ago..Time.current)
  end

  # Create and associate tags
  post_data[:tags].each do |tag_name|
    tag = Tag.find_or_create_by!(name: tag_name)
    blog_post.tags << tag unless blog_post.tags.include?(tag)
  end
end

# Create some draft posts
draft_posts = [
  {
    title: "Bài viết đang soạn thảo - React vs Vue.js",
    body: "<h2>So sánh React và Vue.js</h2><p>Đây là bài viết đang được soạn thảo...</p>",
    user: author1,
    published: false
  },
  {
    title: "Draft: Machine Learning cơ bản",
    body: "<h2>Machine Learning cho người mới bắt đầu</h2><p>Nội dung đang được phát triển...</p>",
    user: author2,
    published: false
  }
]

draft_posts.each do |post_data|
  BlogPost.find_or_create_by!(title: post_data[:title]) do |post|
    post.user = post_data[:user]
    post.body = post_data[:body]
    post.published = post_data[:published]
    post.created_at = rand(7.days.ago..Time.current)
  end
end

puts "✅ Created #{BlogPost.count} blog posts"
puts "📊 Published posts: #{BlogPost.published.count}"
puts "📝 Draft posts: #{BlogPost.draft.count}"

# Summary
puts "\n🎉 Seed data creation completed!"
puts "👥 Users: #{User.count}"
puts "📝 Blog Posts: #{BlogPost.count}"
puts "📊 Published: #{BlogPost.published.count}"
puts "📝 Drafts: #{BlogPost.draft.count}"
puts "\n🔑 Login credentials:"
puts "Admin: admin@blog.com / password123"
puts "Authors: author1@blog.com, author2@blog.com, author3@blog.com / password123"
puts "Readers: reader1@blog.com, reader2@blog.com / password123"
