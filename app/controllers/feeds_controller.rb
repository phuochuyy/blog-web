class FeedsController < ApplicationController
  # RSS feeds don't need CSRF protection
  skip_before_action :verify_authenticity_token

  # GET /feeds/posts.rss
  def posts
    @blog_posts = BlogPost.includes(:user)
                          .published
                          .order(created_at: :desc)
                          .limit(20)

    respond_to do |format|
      format.rss { render layout: false }
    end
  end

  # GET /feeds/comments.rss
  def comments
    @comments = Comment.includes(:user, :blog_post)
                      .approved
                      .order(created_at: :desc)
                      .limit(20)

    respond_to do |format|
      format.rss { render layout: false }
    end
  end

  # GET /feeds/author/:id.rss
  def author
    @author = User.find(params[:id])
    @blog_posts = @author.blog_posts
                         .published
                         .order(created_at: :desc)
                         .limit(20)

    respond_to do |format|
      format.rss { render layout: false }
    end
  rescue ActiveRecord::RecordNotFound
    render plain: "Author not found", status: :not_found
  end
end
