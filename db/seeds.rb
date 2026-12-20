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
  user.name = "Andrew Nguyen"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author2 = User.find_or_create_by!(email: "author2@blog.com") do |user|
  user.name = "Bella Tran"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author3 = User.find_or_create_by!(email: "author3@blog.com") do |user|
  user.name = "Chris Le"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author4 = User.find_or_create_by!(email: "author4@blog.com") do |user|
  user.name = "Diana Pham"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author5 = User.find_or_create_by!(email: "author5@blog.com") do |user|
  user.name = "Ethan Hoang"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

author6 = User.find_or_create_by!(email: "author6@blog.com") do |user|
  user.name = "Fiona Vu"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "author"
  user.confirmed_at = Time.current
end

# Reader users
reader1 = User.find_or_create_by!(email: "reader1@blog.com") do |user|
  user.name = "George Do"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader2 = User.find_or_create_by!(email: "reader2@blog.com") do |user|
  user.name = "Hannah Bui"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader3 = User.find_or_create_by!(email: "reader3@blog.com") do |user|
  user.name = "Kevin Ngo"
  user.password = "Password123!"
  user.password_confirmation = "Password123!"
  user.role = "reader"
  user.confirmed_at = Time.current
end

reader4 = User.find_or_create_by!(email: "reader4@blog.com") do |user|
  user.name = "Laura Ly"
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
    title: "Ruby on Rails from Basics to Advanced",
    body: "<h2>Introduction to Ruby on Rails</h2><p>Ruby on Rails is a powerful web framework written in Ruby. It follows the 'Convention over Configuration' principle, which helps developers build web applications quickly and efficiently.</p><h3>Why Rails</h3><ul><li>Fast development</li><li>A large, helpful community</li><li>Strong security defaults</li><li>Easy to maintain</li></ul><p>In this post we build a simple blog application with Rails.</p>",
    meta_title: "Learn Ruby on Rails - A Complete Guide",
    meta_description: "Learn Ruby on Rails from the basics to advanced topics, and build web applications with this powerful framework.",
    tags: [ "ruby", "rails", "web development", "programming" ],
    published: true,
    view_count: rand(100..1000)
  },
  {
    title: "JavaScript ES6+: New Features You Should Know",
    body: "<h2>JavaScript ES6+ and Its Improvements</h2><p>ES6 (ECMAScript 2015) brought many features that make JavaScript more powerful and easier to use, from arrow functions and destructuring to async/await and modules.</p><h3>Highlights</h3><ul><li>Arrow Functions</li><li>Template Literals</li><li>Destructuring Assignment</li><li>Classes</li><li>Modules</li><li>Async/Await</li></ul><p>Let's explore these features with real examples.</p>",
    meta_title: "JavaScript ES6+ - New Features and How to Use Them",
    meta_description: "Learn the new features of JavaScript ES6+ such as arrow functions, destructuring and async/await, and how to use them in real projects.",
    tags: [ "javascript", "es6", "programming", "web development" ],
    published: true,
    view_count: rand(200..1500)
  },
  {
    title: "Docker for Developers: Containerizing Your Application",
    body: "<h2>What Docker Is and Why to Use It</h2><p>Docker is a platform that packages an application and its dependencies into a container, so the application runs the same way in every environment.</p><h3>Benefits of Docker</h3><ul><li>Consistency across environments</li><li>Easy deployment</li><li>Resource efficiency</li><li>Scalability</li></ul><p>In this post we containerize a Rails application.</p>",
    meta_title: "Docker for Developers - Containerizing Applications",
    meta_description: "Learn Docker from the basics: containerize a Rails application and deploy it with Docker.",
    tags: [ "docker", "containers", "deployment", "devops" ],
    published: true,
    view_count: rand(150..800)
  }
]

# Lifestyle posts
lifestyle_posts = [
  {
    title: "10 Healthy Habits for Developers",
    body: "<h2>Staying Healthy While Working at a Computer</h2><p>Long hours at a computer can affect your health. Here are 10 habits every developer should adopt.</p><h3>The habits</h3><ol><li>Take regular breaks</li><li>Rest your eyes</li><li>Keep a good posture</li><li>Drink enough water</li><li>Eat well</li><li>Get enough sleep</li><li>Exercise regularly</li><li>Manage stress</li><li>Keep learning</li><li>Balance work and life</li></ol>",
    meta_title: "10 Healthy Habits for Developers",
    meta_description: "Discover 10 habits that help developers stay healthy and productive.",
    tags: [ "health", "lifestyle", "productivity", "developer" ],
    published: true,
    view_count: rand(300..1200)
  },
  {
    title: "Effective Time Management for Freelancers",
    body: "<h2>Time Management: A Key Freelancer Skill</h2><p>Freelancing takes good time management. With no boss or colleagues to remind you, you have to manage your own work.</p><h3>Methods</h3><ul><li>Pomodoro Technique</li><li>Time blocking</li><li>Task prioritization</li><li>Setting boundaries</li><li>Using productivity tools</li></ul><p>Let's look at each method and how to apply it every day.</p>",
    meta_title: "Effective Time Management for Freelancers",
    meta_description: "Learn how to manage your time as a freelancer, with useful methods and tools.",
    tags: [ "time management", "freelancing", "productivity", "work-life balance" ],
    published: true,
    view_count: rand(250..900)
  }
]

# Business posts
business_posts = [
  {
    title: "Starting a Tech Company: What You Need to Know",
    body: "<h2>The Tech Startup Journey</h2><p>Starting a company in technology brings many opportunities and many challenges. Here is what matters most.</p><h3>Key factors</h3><ul><li>Define the problem to solve</li><li>Research the market</li><li>Build an MVP</li><li>Find funding</li><li>Build a team</li><li>Marketing and sales</li></ul><p>Each step has its own challenges and needs careful work.</p>",
    meta_title: "Starting a Tech Company - A Complete Guide",
    meta_description: "Learn about starting a technology company: what you need to know and how to overcome the challenges.",
    tags: [ "startup", "technology", "entrepreneurship", "business" ],
    published: true,
    view_count: rand(400..1800)
  },
  {
    title: "Remote Work: The Future of Work",
    body: "<h2>Working Remotely: A Lasting Trend</h2><p>Remote work has become a lasting trend, especially since the COVID-19 pandemic. Many companies have moved to fully remote or hybrid work.</p><h3>Advantages</h3><ul><li>Flexible time and place</li><li>No commute costs</li><li>Higher productivity</li><li>Better work-life balance</li></ul><h3>Challenges</h3><ul><li>Communication and collaboration</li><li>Time management</li><li>The workspace</li><li>Staying connected with colleagues</li></ul>",
    meta_title: "Remote Work - Trends and the Future of Work",
    meta_description: "Explore the remote work trend: its advantages, its challenges and how to work well remotely.",
    tags: [ "remote work", "work from home", "productivity", "future of work" ],
    published: true,
    view_count: rand(350..1400)
  }
]

# Tutorial posts
tutorial_posts = [
  {
    title: "Setting Up a Rails Development Environment",
    body: "<h2>A Complete Rails Development Setup</h2><p>A good development environment is the first important step in learning Rails. This post walks you through it step by step.</p><h3>Steps</h3><ol><li>Install Ruby</li><li>Install Rails</li><li>Set up the database</li><li>Install an editor or IDE</li><li>Set up version control</li><li>Test the environment</li></ol><p>Each step comes with detailed instructions and tips.</p>",
    meta_title: "Setting Up a Rails Development Environment - Step by Step",
    meta_description: "Set up a Rails development environment from scratch: Ruby, Rails, a database and the tools you need.",
    tags: [ "rails", "setup", "development environment", "tutorial" ],
    published: true,
    view_count: rand(500..2000)
  },
  {
    title: "Git and GitHub: A Beginner's Guide",
    body: "<h2>Version Control with Git and GitHub</h2><p>Git is a distributed version control system used throughout software development. GitHub is the most popular place to host code.</p><h3>Basic Git commands</h3><ul><li>git init</li><li>git add</li><li>git commit</li><li>git push</li><li>git pull</li><li>git branch</li><li>git merge</li></ul><p>We go through each command with real examples.</p>",
    meta_title: "Git and GitHub - A Beginner's Guide",
    meta_description: "Learn Git and GitHub from the basics: the essential Git commands and how to use GitHub well.",
    tags: [ "git", "github", "version control", "tutorial" ],
    published: true,
    view_count: rand(600..2500)
  }
]

# AI & Machine Learning posts
ai_posts = [
  {
    title: "Machine Learning Basics: Where to Start?",
    body: "<h2>Machine Learning for Beginners</h2><p>Machine learning is one of the hottest fields in technology. But where do you start when you know nothing about it?</p><h3>Steps to learn machine learning</h3><ol><li>Learn the basic math (linear algebra, statistics)</li><li>Learn Python</li><li>Understand the basic algorithms</li><li>Practice with datasets</li><li>Build real projects</li></ol><p>This post lays out a structured path for learning ML.</p>",
    meta_title: "Machine Learning Basics - A Beginner's Guide",
    meta_description: "Learn machine learning from the basics, with detailed steps to get started with ML and AI.",
    tags: [ "machine learning", "ai", "python", "data science" ],
    published: true,
    view_count: rand(800..3000)
  },
  {
    title: "ChatGPT and AI: The Future of Programming",
    body: "<h2>AI Is Changing How We Code</h2><p>With ChatGPT and other AI tools, the way we write code is changing fast. How should developers adapt?</p><h3>AI tools for developers</h3><ul><li>GitHub Copilot</li><li>ChatGPT</li><li>Gemini</li><li>CodeWhisperer</li><li>Tabnine</li></ul><p>Let's explore how AI can make programming more productive.</p>",
    meta_title: "ChatGPT and AI - The Future of Developers",
    meta_description: "Discover how AI is changing programming, and the AI tools that help developers.",
    tags: [ "ai", "chatgpt", "programming", "productivity" ],
    published: true,
    view_count: rand(1000..4000)
  }
]

# Mobile Development posts
mobile_posts = [
  {
    title: "React Native vs Flutter: A Detailed Comparison",
    body: "<h2>Which Framework for Mobile Development?</h2><p>React Native and Flutter are the two most popular frameworks for cross-platform mobile development. Each has its own strengths and weaknesses.</p><h3>Comparing React Native and Flutter</h3><ul><li>Performance</li><li>Developer Experience</li><li>Community & Ecosystem</li><li>Learning Curve</li><li>Job Market</li></ul><p>This post helps you make the right choice.</p>",
    meta_title: "React Native vs Flutter - A Detailed Comparison 2024",
    meta_description: "Compare React Native and Flutter: the strengths and weaknesses of each for mobile development.",
    tags: [ "react native", "flutter", "mobile development", "cross-platform" ],
    published: true,
    view_count: rand(600..2500)
  },
  {
    title: "iOS Development with SwiftUI: The Basics",
    body: "<h2>SwiftUI: The Future of iOS Development</h2><p>SwiftUI is Apple's framework for building user interfaces. It makes building a UI simpler than the traditional UIKit.</p><h3>SwiftUI highlights</h3><ul><li>Declarative syntax</li><li>Live preview</li><li>Cross-platform (iOS, macOS, watchOS)</li><li>Automatic layout</li><li>Easy animation</li></ul><p>Let's see how to get started with SwiftUI.</p>",
    meta_title: "iOS Development with SwiftUI - The Basics",
    meta_description: "Learn SwiftUI from the basics and build iOS apps with the SwiftUI framework.",
    tags: [ "swiftui", "ios", "mobile development", "apple" ],
    published: true,
    view_count: rand(400..1800)
  }
]

# DevOps & Cloud posts
devops_posts = [
  {
    title: "AWS for Beginners: A Complete Guide",
    body: "<h2>Amazon Web Services: A Cloud Computing Platform</h2><p>AWS is the largest cloud computing platform in the world. With hundreds of services, it covers almost every business need.</p><h3>Core AWS services</h3><ul><li>EC2 - Virtual servers</li><li>S3 - Object storage</li><li>RDS - Database service</li><li>Lambda - Serverless computing</li><li>CloudFront - CDN</li></ul><p>This post helps you understand AWS and start using it.</p>",
    meta_title: "AWS for Beginners - A Detailed Guide",
    meta_description: "Learn AWS from the basics and how to use its most popular services.",
    tags: [ "aws", "cloud computing", "devops", "infrastructure" ],
    published: true,
    view_count: rand(700..2800)
  },
  {
    title: "Kubernetes: Container Orchestration Platform",
    body: "<h2>Kubernetes for Microservices</h2><p>Kubernetes is an open-source platform for managing containerized applications. It automates deploying, scaling and managing applications.</p><h3>Kubernetes basics</h3><ul><li>Pods</li><li>Services</li><li>Deployments</li><li>ConfigMaps</li><li>Secrets</li></ul><p>Learn how to manage your applications with Kubernetes.</p>",
    meta_title: "Kubernetes - Container Orchestration Platform",
    meta_description: "Learn Kubernetes from the basics and manage containerized applications with K8s.",
    tags: [ "kubernetes", "containers", "microservices", "devops" ],
    published: true,
    view_count: rand(500..2000)
  }
]

# Design & UX posts
design_posts = [
  {
    title: "UI/UX Design: Basic Principles for Developers",
    body: "<h2>Design Thinking for Developers</h2><p>Developers need to understand design as well as code. A good product needs both functionality and usability.</p><h3>Basic UI/UX principles</h3><ul><li>User-centered design</li><li>Consistency</li><li>Accessibility</li><li>Performance</li><li>Mobile-first</li></ul><p>Let's see how to apply design thinking to development.</p>",
    meta_title: "UI/UX Design - Basic Principles for Developers",
    meta_description: "Learn the basics of UI/UX design: interface design principles for developers.",
    tags: [ "ui", "ux", "design", "frontend" ],
    published: true,
    view_count: rand(400..1600)
  },
  {
    title: "Figma for Developers: From Design to Code",
    body: "<h2>Figma: The Most Popular Design Tool</h2><p>Figma has become the most widely used design tool. Developers need to know Figma to understand a design and implement it accurately.</p><h3>Figma features for developers</h3><ul><li>Inspect mode</li><li>CSS properties</li><li>Assets export</li><li>Prototyping</li><li>Collaboration</li></ul><p>Learn to use Figma to work well with designers.</p>",
    meta_title: "Figma for Developers - From Design to Code",
    meta_description: "Learn Figma as a developer and turn designs into code efficiently.",
    tags: [ "figma", "design", "frontend", "collaboration" ],
    published: true,
    view_count: rand(300..1200)
  }
]

# Career & Learning posts
career_posts = [
  {
    title: "Web Development Roadmap: From Zero to Hero",
    body: "<h2>How to Learn Web Development</h2><p>Web development is one of the most sought-after skills today. But with so many technologies, where do you start?</p><h3>The roadmap</h3><ol><li>HTML & CSS basics</li><li>JavaScript fundamentals</li><li>A frontend framework (React/Vue)</li><li>Backend (Node.js/Python/Ruby)</li><li>Databases (SQL/NoSQL)</li><li>DevOps & Deployment</li></ol><p>This post lays out a clear learning path for you.</p>",
    meta_title: "Web Development Roadmap - From Zero to Hero",
    meta_description: "Learn web development from the basics to advanced topics, with a detailed roadmap for beginners.",
    tags: [ "web development", "learning", "career", "programming" ],
    published: true,
    view_count: rand(900..3500)
  },
  {
    title: "Developer Interviews: How to Prepare and Succeed",
    body: "<h2>Preparing for a Developer Interview</h2><p>Developer interviews usually have several parts: technical questions, coding challenges and system design. How do you prepare best?</p><h3>Types of interview questions</h3><ul><li>Algorithm & Data Structures</li><li>System Design</li><li>Behavioral Questions</li><li>Technical Deep Dive</li><li>Code Review</li></ul><p>Let's see how to prepare for each type of question.</p>",
    meta_title: "Developer Interviews - How to Prepare and Succeed",
    meta_description: "Prepare for developer interviews: the types of questions and how to answer them well.",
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
    title: "Draft: React vs Vue.js",
    body: "<h2>Comparing React and Vue.js</h2><p>This post is still being written...</p>",
    user: author1,
    published: false
  },
  {
    title: "Draft: Machine Learning Basics",
    body: "<h2>Machine Learning for Beginners</h2><p>Content in progress...</p>",
    user: author2,
    published: false
  },
  {
    title: "Draft: Blockchain and Cryptocurrency",
    body: "<h2>Blockchain technology</h2><p>This post is still being written...</p>",
    user: author3,
    published: false
  },
  {
    title: "Draft: Microservices Architecture",
    body: "<h2>Microservices for the Enterprise</h2><p>Content in progress...</p>",
    user: author4,
    published: false
  },
  {
    title: "Draft: GraphQL vs REST API",
    body: "<h2>Comparing GraphQL and REST</h2><p>This post is still being written...</p>",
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
  "Great and useful post! Thanks for sharing.",
  "I learned a lot from this post. Very detailed and easy to follow.",
  "Could you write more about this topic? I am very interested.",
  "Good post, but there are a few points I would like to discuss further.",
  "Thanks for sharing your experience. This is very helpful for a beginner like me.",
  "I tried it and it worked very well. Thank you!",
  "Nice post, though some of it could use an update.",
  "Very detailed and easy to understand. Bookmarking this one.",
  "Could you recommend more learning resources?",
  "Very practical, I can use this right away. Thanks!"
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
      "Thanks for your comment! I am glad the post helped.",
      "Could you share more about your experience?",
      "I will try to write more about this topic soon.",
      "Thanks for the feedback. I will improve in the next posts.",
      "Do you have any other questions about this topic?"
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
