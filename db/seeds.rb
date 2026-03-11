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

author4 = User.find_or_create_by!(email: "author4@blog.com") do |user|
  user.name = "Phạm Thị Dung"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author5 = User.find_or_create_by!(email: "author5@blog.com") do |user|
  user.name = "Hoàng Văn Em"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author6 = User.find_or_create_by!(email: "author6@blog.com") do |user|
  user.name = "Vũ Thị Phương"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

# Reader users
reader1 = User.find_or_create_by!(email: "reader1@blog.com") do |user|
  user.name = "Đỗ Văn Giang"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader2 = User.find_or_create_by!(email: "reader2@blog.com") do |user|
  user.name = "Bùi Thị Hoa"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader3 = User.find_or_create_by!(email: "reader3@blog.com") do |user|
  user.name = "Ngô Văn Khoa"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader4 = User.find_or_create_by!(email: "reader4@blog.com") do |user|
  user.name = "Lý Thị Lan"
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

# AI & Machine Learning posts
ai_posts = [
  {
    title: "Machine Learning cơ bản - Bắt đầu từ đâu?",
    body: "<h2>Machine Learning cho người mới bắt đầu</h2><p>Machine Learning đang trở thành một trong những lĩnh vực hot nhất trong công nghệ. Nhưng bắt đầu từ đâu khi bạn chưa biết gì về nó?</p><h3>Các bước học Machine Learning</h3><ol><li>Học toán cơ bản (Linear Algebra, Statistics)</li><li>Học Python</li><li>Hiểu các thuật toán cơ bản</li><li>Thực hành với datasets</li><li>Xây dựng projects thực tế</li></ol><p>Bài viết này sẽ hướng dẫn bạn con đường học ML một cách có hệ thống.</p>",
    meta_title: "Machine Learning cơ bản - Hướng dẫn cho người mới bắt đầu",
    meta_description: "Học Machine Learning từ cơ bản. Hướng dẫn chi tiết các bước để bắt đầu với ML và AI.",
    tags: [ "machine learning", "ai", "python", "data science" ],
    published: true,
    view_count: rand(800..3000)
  },
  {
    title: "ChatGPT và AI - Tương lai của lập trình",
    body: "<h2>AI đang thay đổi cách chúng ta code</h2><p>Với sự ra đời của ChatGPT và các AI tools khác, cách chúng ta viết code đang thay đổi nhanh chóng. Lập trình viên cần thích ứng như thế nào?</p><h3>AI Tools cho developers</h3><ul><li>GitHub Copilot</li><li>ChatGPT</li><li>Claude</li><li>CodeWhisperer</li><li>Tabnine</li></ul><p>Hãy cùng khám phá cách AI có thể giúp tăng năng suất lập trình.</p>",
    meta_title: "ChatGPT và AI - Tương lai của lập trình viên",
    meta_description: "Khám phá cách AI đang thay đổi ngành lập trình. Các công cụ AI hữu ích cho developers.",
    tags: [ "ai", "chatgpt", "programming", "productivity" ],
    published: true,
    view_count: rand(1000..4000)
  }
]

# Mobile Development posts
mobile_posts = [
  {
    title: "React Native vs Flutter - So sánh chi tiết",
    body: "<h2>Chọn framework nào cho mobile development?</h2><p>React Native và Flutter là hai framework phổ biến nhất cho cross-platform mobile development. Mỗi framework có ưu nhược điểm riêng.</p><h3>So sánh React Native vs Flutter</h3><ul><li>Performance</li><li>Developer Experience</li><li>Community & Ecosystem</li><li>Learning Curve</li><li>Job Market</li></ul><p>Bài viết này sẽ giúp bạn đưa ra quyết định phù hợp.</p>",
    meta_title: "React Native vs Flutter - So sánh chi tiết 2024",
    meta_description: "So sánh React Native và Flutter. Ưu nhược điểm của từng framework cho mobile development.",
    tags: [ "react native", "flutter", "mobile development", "cross-platform" ],
    published: true,
    view_count: rand(600..2500)
  },
  {
    title: "iOS Development với SwiftUI - Hướng dẫn cơ bản",
    body: "<h2>SwiftUI - Tương lai của iOS development</h2><p>SwiftUI là framework mới của Apple cho việc xây dựng giao diện người dùng. Nó đơn giản hóa việc tạo UI so với UIKit truyền thống.</p><h3>Những tính năng nổi bật của SwiftUI</h3><ul><li>Declarative syntax</li><li>Live preview</li><li>Cross-platform (iOS, macOS, watchOS)</li><li>Automatic layout</li><li>Animation dễ dàng</li></ul><p>Hãy cùng tìm hiểu cách bắt đầu với SwiftUI.</p>",
    meta_title: "iOS Development với SwiftUI - Hướng dẫn cơ bản",
    meta_description: "Học SwiftUI từ cơ bản. Hướng dẫn xây dựng ứng dụng iOS với SwiftUI framework.",
    tags: [ "swiftui", "ios", "mobile development", "apple" ],
    published: true,
    view_count: rand(400..1800)
  }
]

# DevOps & Cloud posts
devops_posts = [
  {
    title: "AWS cho người mới bắt đầu - Hướng dẫn từ A đến Z",
    body: "<h2>Amazon Web Services - Cloud computing platform</h2><p>AWS là nền tảng cloud computing lớn nhất thế giới. Với hàng trăm dịch vụ, AWS có thể phục vụ mọi nhu cầu của doanh nghiệp.</p><h3>Các dịch vụ AWS cơ bản</h3><ul><li>EC2 - Virtual servers</li><li>S3 - Object storage</li><li>RDS - Database service</li><li>Lambda - Serverless computing</li><li>CloudFront - CDN</li></ul><p>Bài viết này sẽ giúp bạn hiểu AWS và bắt đầu sử dụng.</p>",
    meta_title: "AWS cho người mới bắt đầu - Hướng dẫn chi tiết",
    meta_description: "Học AWS từ cơ bản. Hướng dẫn sử dụng các dịch vụ AWS phổ biến nhất.",
    tags: [ "aws", "cloud computing", "devops", "infrastructure" ],
    published: true,
    view_count: rand(700..2800)
  },
  {
    title: "Kubernetes - Container orchestration platform",
    body: "<h2>Kubernetes cho microservices</h2><p>Kubernetes là platform mã nguồn mở để quản lý containerized applications. Nó giúp tự động hóa việc deploy, scale và quản lý ứng dụng.</p><h3>Khái niệm cơ bản của Kubernetes</h3><ul><li>Pods</li><li>Services</li><li>Deployments</li><li>ConfigMaps</li><li>Secrets</li></ul><p>Tìm hiểu cách sử dụng Kubernetes để quản lý ứng dụng của bạn.</p>",
    meta_title: "Kubernetes - Container orchestration platform",
    meta_description: "Học Kubernetes từ cơ bản. Hướng dẫn quản lý containerized applications với K8s.",
    tags: [ "kubernetes", "containers", "microservices", "devops" ],
    published: true,
    view_count: rand(500..2000)
  }
]

# Design & UX posts
design_posts = [
  {
    title: "UI/UX Design - Nguyên tắc cơ bản cho developers",
    body: "<h2>Design thinking cho lập trình viên</h2><p>Lập trình viên không chỉ cần biết code mà còn cần hiểu về design. Một sản phẩm tốt cần có cả functionality và usability.</p><h3>Nguyên tắc UI/UX cơ bản</h3><ul><li>User-centered design</li><li>Consistency</li><li>Accessibility</li><li>Performance</li><li>Mobile-first</li></ul><p>Hãy cùng tìm hiểu cách áp dụng design thinking vào development.</p>",
    meta_title: "UI/UX Design - Nguyên tắc cơ bản cho developers",
    meta_description: "Học UI/UX design cơ bản. Nguyên tắc thiết kế giao diện cho lập trình viên.",
    tags: [ "ui", "ux", "design", "frontend" ],
    published: true,
    view_count: rand(400..1600)
  },
  {
    title: "Figma cho developers - Từ design đến code",
    body: "<h2>Figma - Công cụ design phổ biến nhất</h2><p>Figma đã trở thành công cụ design được sử dụng rộng rãi nhất. Lập trình viên cần biết cách sử dụng Figma để hiểu design và implement chính xác.</p><h3>Figma features cho developers</h3><ul><li>Inspect mode</li><li>CSS properties</li><li>Assets export</li><li>Prototyping</li><li>Collaboration</li></ul><p>Học cách sử dụng Figma để làm việc hiệu quả với designers.</p>",
    meta_title: "Figma cho developers - Từ design đến code",
    meta_description: "Học sử dụng Figma cho developers. Cách chuyển đổi design thành code hiệu quả.",
    tags: [ "figma", "design", "frontend", "collaboration" ],
    published: true,
    view_count: rand(300..1200)
  }
]

# Career & Learning posts
career_posts = [
  {
    title: "Lộ trình học lập trình web - Từ zero đến hero",
    body: "<h2>Học lập trình web như thế nào?</h2><p>Lập trình web là một trong những kỹ năng được săn đón nhất hiện nay. Nhưng với quá nhiều công nghệ, bắt đầu từ đâu?</p><h3>Lộ trình học web development</h3><ol><li>HTML & CSS cơ bản</li><li>JavaScript fundamentals</li><li>Frontend framework (React/Vue)</li><li>Backend (Node.js/Python/Ruby)</li><li>Database (SQL/NoSQL)</li><li>DevOps & Deployment</li></ol><p>Bài viết này sẽ vạch ra con đường học tập rõ ràng cho bạn.</p>",
    meta_title: "Lộ trình học lập trình web - Từ zero đến hero",
    meta_description: "Hướng dẫn học lập trình web từ cơ bản đến nâng cao. Lộ trình chi tiết cho người mới bắt đầu.",
    tags: [ "web development", "learning", "career", "programming" ],
    published: true,
    view_count: rand(900..3500)
  },
  {
    title: "Phỏng vấn lập trình viên - Cách chuẩn bị và vượt qua",
    body: "<h2>Chuẩn bị cho phỏng vấn lập trình</h2><p>Phỏng vấn lập trình viên thường bao gồm nhiều phần: technical questions, coding challenges, system design. Làm thế nào để chuẩn bị tốt nhất?</p><h3>Các loại câu hỏi phỏng vấn</h3><ul><li>Algorithm & Data Structures</li><li>System Design</li><li>Behavioral Questions</li><li>Technical Deep Dive</li><li>Code Review</li></ul><p>Hãy cùng tìm hiểu cách chuẩn bị cho từng loại câu hỏi.</p>",
    meta_title: "Phỏng vấn lập trình viên - Cách chuẩn bị và vượt qua",
    meta_description: "Hướng dẫn chuẩn bị phỏng vấn lập trình viên. Các loại câu hỏi và cách trả lời hiệu quả.",
    tags: [ "interview", "career", "programming", "preparation" ],
    published: true,
    view_count: rand(600..2400)
  }
]

# Create blog posts
all_posts = tech_posts + lifestyle_posts + business_posts + tutorial_posts + ai_posts + mobile_posts + devops_posts + design_posts + career_posts
authors = [ author1, author2, author3, author4, author5, author6 ]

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

  # Create and associate tags (skip when tag.id == blog_post.id due to check_blog_post_tags_no_duplicate)
  post_data[:tags].each do |tag_name|
    tag = Tag.find_or_create_by!(name: tag_name)
    next if blog_post.tags.include?(tag) || tag.id == blog_post.id
    blog_post.tags << tag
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
  },
  {
    title: "Draft: Blockchain và Cryptocurrency",
    body: "<h2>Blockchain technology</h2><p>Nội dung đang được soạn thảo...</p>",
    user: author3,
    published: false
  },
  {
    title: "Draft: Microservices Architecture",
    body: "<h2>Microservices cho enterprise</h2><p>Nội dung đang được phát triển...</p>",
    user: author4,
    published: false
  },
  {
    title: "Draft: GraphQL vs REST API",
    body: "<h2>So sánh GraphQL và REST</h2><p>Nội dung đang được soạn thảo...</p>",
    user: author5,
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

# Create comments for published posts
puts "💬 Creating comments..."

published_posts = BlogPost.published.limit(5)
readers = [ reader1, reader2, reader3, reader4 ]

comment_templates = [
  "Bài viết rất hay và hữu ích! Cảm ơn tác giả đã chia sẻ.",
  "Tôi đã học được nhiều điều từ bài viết này. Rất chi tiết và dễ hiểu.",
  "Có thể bạn có thể viết thêm về chủ đề này không? Tôi rất quan tâm.",
  "Bài viết tốt nhưng có một số điểm tôi muốn thảo luận thêm.",
  "Cảm ơn bạn đã chia sẻ kinh nghiệm. Điều này rất hữu ích cho người mới như tôi.",
  "Tôi đã thử áp dụng và kết quả rất tốt. Cảm ơn tác giả!",
  "Bài viết hay nhưng có thể cần cập nhật thêm một số thông tin mới nhất.",
  "Rất chi tiết và dễ hiểu. Tôi sẽ bookmark bài viết này.",
  "Có thể bạn có thể recommend thêm tài liệu học tập không?",
  "Bài viết rất thực tế và có thể áp dụng ngay. Cảm ơn!"
]

published_posts.each do |post|
  # Create 2-4 comments per post
  rand(2..4).times do
    reader = readers.sample
    comment_text = comment_templates.sample

    Comment.find_or_create_by!(
      blog_post: post,
      user: reader,
      content: comment_text
    ) do |comment|
      comment.created_at = rand(post.created_at..Time.current)
    end
  end
end

# Create some replies to comments
puts "💬 Creating comment replies..."

Comment.limit(10).each do |parent_comment|
  if rand(1..3) == 1 # 33% chance of having a reply
    author = parent_comment.blog_post.user
    reply_texts = [
      "Cảm ơn bạn đã comment! Tôi rất vui vì bài viết hữu ích cho bạn.",
      "Bạn có thể chia sẻ thêm về trải nghiệm của mình không?",
      "Tôi sẽ cố gắng viết thêm về chủ đề này trong tương lai.",
      "Cảm ơn feedback của bạn. Tôi sẽ cải thiện trong các bài viết tiếp theo.",
      "Bạn có câu hỏi gì khác về chủ đề này không?"
    ]

    Comment.find_or_create_by!(
      blog_post: parent_comment.blog_post,
      user: author,
      content: reply_texts.sample,
      parent: parent_comment
    ) do |comment|
      comment.created_at = rand(parent_comment.created_at..Time.current)
    end
  end
end

puts "✅ Created #{BlogPost.count} blog posts"
puts "📊 Published posts: #{BlogPost.published.count}"
puts "📝 Draft posts: #{BlogPost.draft.count}"
puts "💬 Comments: #{Comment.count}"

# Summary
puts "\n🎉 Seed data creation completed!"
puts "👥 Users: #{User.count}"
puts "📝 Blog Posts: #{BlogPost.count}"
puts "📊 Published: #{BlogPost.published.count}"
puts "📝 Drafts: #{BlogPost.draft.count}"
puts "💬 Comments: #{Comment.count}"
puts "🏷️ Tags: #{Tag.count}"
puts "\n🔑 Login credentials:"
puts "Admin: admin@blog.com / Password123!"
puts "Authors: author1@blog.com, author2@blog.com, author3@blog.com, author4@blog.com, author5@blog.com, author6@blog.com / Password123!"
puts "Readers: reader1@blog.com, reader2@blog.com, reader3@blog.com, reader4@blog.com / Password123!"
