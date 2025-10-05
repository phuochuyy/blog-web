# Create sample categories
# First create parent categories
parent_categories = [
  { name: "Technology", description: "Posts about technology, programming, and software development", color: "#3b82f6" },
  { name: "Design", description: "UI/UX design, graphic design, and design principles", color: "#8b5cf6" },
  { name: "Business", description: "Entrepreneurship, marketing, and business strategies", color: "#ef4444" },
  { name: "Lifestyle", description: "Personal development, productivity, and life tips", color: "#06b6d4" },
  { name: "Tutorials", description: "Step-by-step guides and how-to articles", color: "#84cc16" }
]

created_categories = {}
parent_categories.each do |cat_data|
  category = Category.create!(
    name: cat_data[:name],
    description: cat_data[:description],
    color: cat_data[:color]
  )
  created_categories[cat_data[:name]] = category
  puts "Created parent category: #{category.name}"
end

# Then create child categories
child_categories = [
  { name: "Web Development", description: "Frontend and backend web development topics", color: "#10b981", parent: "Technology" },
  { name: "Mobile Development", description: "iOS, Android, and cross-platform mobile development", color: "#f59e0b", parent: "Technology" }
]

child_categories.each do |cat_data|
  parent = created_categories[cat_data[:parent]]
  category = Category.create!(
    name: cat_data[:name],
    description: cat_data[:description],
    color: cat_data[:color],
    parent: parent
  )
  created_categories[cat_data[:name]] = category
  puts "Created child category: #{category.name}"
end

# Create sample tags
tags = [
  { name: "Ruby on Rails", description: "Ruby on Rails framework", color: "#dc2626" },
  { name: "JavaScript", description: "JavaScript programming language", color: "#f59e0b" },
  { name: "React", description: "React.js library", color: "#61dafb" },
  { name: "Vue.js", description: "Vue.js framework", color: "#4fc08d" },
  { name: "Node.js", description: "Node.js runtime", color: "#339933" },
  { name: "Python", description: "Python programming language", color: "#3776ab" },
  { name: "Docker", description: "Containerization with Docker", color: "#2496ed" },
  { name: "AWS", description: "Amazon Web Services", color: "#ff9900" },
  { name: "Git", description: "Version control with Git", color: "#f05032" },
  { name: "CSS", description: "Cascading Style Sheets", color: "#1572b6" },
  { name: "HTML", description: "HyperText Markup Language", color: "#e34f26" },
  { name: "Database", description: "Database design and management", color: "#336791" },
  { name: "API", description: "Application Programming Interface", color: "#6b7280" },
  { name: "Testing", description: "Software testing practices", color: "#059669" },
  { name: "DevOps", description: "Development and operations", color: "#7c3aed" },
  { name: "Security", description: "Web security and best practices", color: "#dc2626" },
  { name: "Performance", description: "Performance optimization", color: "#0891b2" },
  { name: "Tutorial", description: "Step-by-step learning content", color: "#16a34a" },
  { name: "Tips", description: "Quick tips and tricks", color: "#ca8a04" },
  { name: "News", description: "Latest industry news", color: "#9333ea" }
]

tags.each do |tag_data|
  tag = Tag.create!(tag_data)
  puts "Created tag: #{tag.name}"
end

puts "\n✅ Successfully created #{Category.count} categories and #{Tag.count} tags!"
