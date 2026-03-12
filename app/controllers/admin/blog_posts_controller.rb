# frozen_string_literal: true

class Admin::BlogPostsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_blog_post, only: [ :show, :destroy, :publish, :unpublish ]

  # GET /admin/posts
  def index
    @blog_posts = BlogPost.includes(:user, :category)
                          .order(created_at: :desc)
                          .page(params[:page])
                          .per(20)

    if params[:q].present?
      term = "%#{params[:q]}%"
      @blog_posts = @blog_posts.where("title ILIKE ? OR meta_description ILIKE ?", term, term)
    end

    case params[:status]
    when "published"
      @blog_posts = @blog_posts.published
    when "draft"
      @blog_posts = @blog_posts.draft
    end

    if params[:author].present?
      @blog_posts = @blog_posts.joins(:user).where(users: { id: params[:author] })
    end
  end

  # GET /admin/posts/:id
  def show
    @comments = @blog_post.comments.includes(:user).order(created_at: :desc).limit(50)
  end

  # PATCH /admin/posts/:id/publish
  def publish
    if @blog_post.update(published: true)
      redirect_to admin_blog_post_path(@blog_post), notice: "Post was published."
    else
      redirect_to admin_blog_post_path(@blog_post), alert: "Could not publish post."
    end
  end

  # PATCH /admin/posts/:id/unpublish
  def unpublish
    if @blog_post.update(published: false)
      redirect_to admin_blog_post_path(@blog_post), notice: "Post was unpublished (hidden)."
    else
      redirect_to admin_blog_post_path(@blog_post), alert: "Could not unpublish post."
    end
  end

  # DELETE /admin/posts/:id
  def destroy
    title = @blog_post.title
    @blog_post.destroy
    redirect_to admin_blog_posts_path, notice: "Post \"#{title}\" was deleted."
  end

  private

  def set_blog_post
    @blog_post = BlogPost.find(params[:id])
  end
end
