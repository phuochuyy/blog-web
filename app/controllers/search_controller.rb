class SearchController < ApplicationController
  def suggestions
    query = params[:q]
    return render json: [] if query.blank? || query.length < 2
    
    suggestions = []
    
    # Get suggestions from blog post titles
    title_suggestions = BlogPost.published
                               .where("title ILIKE ?", "%#{query}%")
                               .limit(5)
                               .pluck(:title)
                               .map { |title| { text: title, type: "title" } }
    
    # Get suggestions from tags
    tag_suggestions = Tag.joins(:blog_posts)
                        .where("tags.name ILIKE ?", "%#{query}%")
                        .where(blog_posts: { published: true })
                        .distinct
                        .limit(5)
                        .pluck(:name)
                        .map { |name| { text: name, type: "tag" } }
    
    # Get suggestions from authors
    author_suggestions = User.joins(:blog_posts)
                            .where("users.name ILIKE ?", "%#{query}%")
                            .where(blog_posts: { published: true })
                            .distinct
                            .limit(5)
                            .pluck(:name)
                            .map { |name| { text: name, type: "author" } }
    
    suggestions = (title_suggestions + tag_suggestions + author_suggestions)
                 .uniq { |item| item[:text] }
                 .first(10)
    
    render json: suggestions
  end
end
