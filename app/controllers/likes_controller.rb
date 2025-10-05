class LikesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_blog_post

  # POST /blog_posts/:blog_post_id/like
  def create
    @like = @blog_post.likes.build(user: current_user)

    respond_to do |format|
      if @like.save
        format.html { redirect_to @blog_post, notice: 'Post liked successfully!' }
        format.json { render json: { status: 'liked', count: @blog_post.like_count } }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace("like_button_#{@blog_post.id}", 
            partial: 'likes/like_button', 
            locals: { blog_post: @blog_post }) 
        }
      else
        format.html { redirect_to @blog_post, alert: 'Unable to like this post.' }
        format.json { render json: { error: @like.errors.full_messages }, status: :unprocessable_entity }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace("like_button_#{@blog_post.id}", 
            partial: 'likes/like_button', 
            locals: { blog_post: @blog_post }) 
        }
      end
    end
  end

  # DELETE /blog_posts/:blog_post_id/like
  def destroy
    @like = @blog_post.likes.find_by(user: current_user)
    
    respond_to do |format|
      if @like&.destroy
        format.html { redirect_to @blog_post, notice: 'Post unliked successfully!' }
        format.json { render json: { status: 'unliked', count: @blog_post.like_count } }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace("like_button_#{@blog_post.id}", 
            partial: 'likes/like_button', 
            locals: { blog_post: @blog_post }) 
        }
      else
        format.html { redirect_to @blog_post, alert: 'Unable to unlike this post.' }
        format.json { render json: { error: 'Like not found' }, status: :not_found }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace("like_button_#{@blog_post.id}", 
            partial: 'likes/like_button', 
            locals: { blog_post: @blog_post }) 
        }
      end
    end
  end

  private

  def set_blog_post
    @blog_post = BlogPost.find(params[:blog_post_id])
  end
end
