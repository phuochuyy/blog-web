class BlogPostsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :set_blog_post, only: %i[ show edit update destroy ]
  before_action :authorize_user!, only: [ :edit, :update, :destroy ]
  before_action :require_author_or_admin!, only: [ :new, :create ]

  # GET /blog_posts or /blog_posts.json
  def index
    # Initialize search and filter parameters
    @search = BlogPost.includes(:user).published.ransack(params[:q])
    @blog_posts = @search.result.order(created_at: :desc)
    
    # Apply additional filters
    if params[:author].present?
      @blog_posts = @blog_posts.joins(:user).where(users: { name: params[:author] })
    end
    
    if params[:date].present?
      case params[:date]
      when 'today'
        @blog_posts = @blog_posts.where(created_at: Date.current.all_day)
      when 'week'
        @blog_posts = @blog_posts.where(created_at: 1.week.ago..Time.current)
      when 'month'
        @blog_posts = @blog_posts.where(created_at: 1.month.ago..Time.current)
      when 'year'
        @blog_posts = @blog_posts.where(created_at: 1.year.ago..Time.current)
      end
    end
    
    if params[:sort].present?
      case params[:sort]
      when 'popular'
        @blog_posts = @blog_posts.order(view_count: :desc)
      when 'oldest'
        @blog_posts = @blog_posts.order(created_at: :asc)
      when 'title'
        @blog_posts = @blog_posts.order(:title)
      else
        @blog_posts = @blog_posts.order(created_at: :desc)
      end
    end
    
    # Pagination
    @blog_posts = @blog_posts.page(params[:page]).per(12)
    
    # Get unique authors for filter dropdown
    @authors = User.joins(:blog_posts).where(blog_posts: { published: true }).distinct.pluck(:name).compact.sort
    
    # Set SEO meta tags
    if params[:q] && params[:q][:title_or_body_cont].present?
      @page_title = "Search Results for '#{params[:q][:title_or_body_cont]}' - BlogHub"
      @meta_description = "Search results for '#{params[:q][:title_or_body_cont]}' on BlogHub. Find relevant blog posts and articles."
    else
      @page_title = "Latest Blog Posts - BlogHub"
      @meta_description = "Discover the latest blog posts from our community of writers. Read engaging articles on various topics."
    end
    
    # Cache the query result (only for non-paginated results)
    unless params[:page].present?
      cache_key = "blog_posts_index_#{params[:q]}_#{params[:author]}_#{params[:date]}_#{params[:sort]}_#{@blog_posts.maximum(:updated_at)}"
      @blog_posts = Rails.cache.fetch(cache_key, expires_in: 5.minutes) do
        @blog_posts.to_a
      end
    end
  end

  # GET /blog_posts/1 or /blog_posts/1.json
  def show
    # Set SEO meta tags for individual blog post
    @page_title = @blog_post.meta_title.presence || @blog_post.title
    @meta_description = @blog_post.meta_description.presence || truncate(strip_tags(@blog_post.body), length: 160)
    
    # Set Open Graph and Twitter meta tags
    content_for :og_title, @page_title
    content_for :og_description, @meta_description
    content_for :og_type, "article"
    content_for :og_image, @blog_post.banner_image.present? ? url_for(@blog_post.banner_image) : asset_url("books.jpg")
    
    # Increment view count
    @blog_post.increment_view_count!
    
    # Load comments for the blog post
    @comments = @blog_post.approved_comments
                          .includes(:user, :replies)
                          .top_level
                          .order(:created_at)
    
    # Cache the blog post with its associations
    cache_key = "blog_post_#{@blog_post.id}_#{@blog_post.updated_at.to_i}"
    @blog_post = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      BlogPost.includes(:user, :approved_comments).find(@blog_post.id)
    end
  end

  # GET /blog_posts/new
  def new
    @blog_post = BlogPost.new
  end

  # GET /blog_posts/1/edit
  def edit
  end

  # POST /blog_posts or /blog_posts.json
  def create
    @blog_post = current_user.blog_posts.build(blog_post_params)

    respond_to do |format|
      if @blog_post.save
        format.html { redirect_to @blog_post, notice: "Blog post was successfully created." }
        format.json { render :show, status: :created, location: @blog_post }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @blog_post.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /blog_posts/1 or /blog_posts/1.json
  def update
    respond_to do |format|
      if @blog_post.update(blog_post_params)
        format.html { redirect_to @blog_post, notice: "Blog post was successfully updated." }
        format.json { render :show, status: :ok, location: @blog_post }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @blog_post.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /blog_posts/1 or /blog_posts/1.json
  def destroy
    @blog_post.destroy!

    respond_to do |format|
      format.html { redirect_to blog_posts_path, status: :see_other, notice: "Blog post was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_blog_post
      # Optimize query with includes to avoid N+1 problems
      @blog_post = BlogPost.includes(:user).find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def blog_post_params
      params.expect(blog_post: [ :title, :body, :meta_description, :meta_title, :meta_image, :banner_image, :tags ])
    end

    # Check if user is authorized to perform action on blog post
    def authorize_user!
      unless current_user&.can_edit_post?(@blog_post)
        redirect_to blog_posts_path, alert: "You are not authorized to perform this action."
      end
    end

    # Check if user can create posts
    def require_author_or_admin!
      unless current_user&.can_create_posts?
        redirect_to blog_posts_path, alert: "You are not authorized to create blog posts."
      end
    end
end
