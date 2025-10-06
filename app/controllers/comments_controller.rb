class CommentsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :set_blog_post
  before_action :set_comment, only: [ :show, :edit, :update, :destroy, :approve, :disapprove ]
  before_action :authorize_comment!, only: [ :edit, :update, :destroy ]

  # GET /blog_posts/:blog_post_id/comments
  def index
    @comments = @blog_post.approved_comments
                          .includes(:user, :replies)
                          .top_level
                          .recent
                          .page(params[:page])
                          .per(10)
  end

  # GET /blog_posts/:blog_post_id/comments/1
  def show
  end

  # GET /blog_posts/:blog_post_id/comments/new
  def new
    @comment = @blog_post.comments.build
    @comment.parent_id = params[:parent_id] if params[:parent_id].present?
  end

  # GET /blog_posts/:blog_post_id/comments/1/edit
  def edit
  end

  # POST /blog_posts/:blog_post_id/comments
  def create
    @comment = @blog_post.comments.build(comment_params)
    @comment.user = current_user

    respond_to do |format|
      if @comment.save
        format.html {
          redirect_to @blog_post,
          notice: @comment.approved? ? "Comment was successfully created." : "Comment submitted for approval."
        }
        format.json { render :show, status: :created, location: [ @blog_post, @comment ] }
        format.turbo_stream
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @comment.errors, status: :unprocessable_entity }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("comment_form", partial: "comments/form", locals: { comment: @comment }) }
      end
    end
  end

  # PATCH/PUT /blog_posts/:blog_post_id/comments/1
  def update
    respond_to do |format|
      if @comment.update(comment_params)
        format.html { redirect_to @blog_post, notice: "Comment was successfully updated." }
        format.json { render :show, status: :ok, location: [ @blog_post, @comment ] }
        format.turbo_stream
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @comment.errors, status: :unprocessable_entity }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("comment_#{@comment.id}", partial: "comments/comment", locals: { comment: @comment }) }
      end
    end
  end

  # DELETE /blog_posts/:blog_post_id/comments/1
  def destroy
    @comment.destroy!

    respond_to do |format|
      format.html { redirect_to @blog_post, notice: "Comment was successfully deleted." }
      format.json { head :no_content }
      format.turbo_stream { render turbo_stream: turbo_stream.remove("comment_#{@comment.id}") }
    end
  end

  # PATCH /blog_posts/:blog_post_id/comments/1/approve
  def approve
    @comment.approve!

    respond_to do |format|
      format.html { redirect_to @blog_post, notice: "Comment approved and notification sent." }
      format.json { render json: { status: "approved" } }
      format.turbo_stream { render turbo_stream: turbo_stream.replace("comment_#{@comment.id}", partial: "comments/comment", locals: { comment: @comment }) }
    end
  end

  # PATCH /blog_posts/:blog_post_id/comments/1/disapprove
  def disapprove
    reason = params[:reason]
    @comment.reject!(reason)

    respond_to do |format|
      format.html { redirect_to @blog_post, notice: "Comment rejected and notification sent." }
      format.json { render json: { status: "rejected" } }
      format.turbo_stream { render turbo_stream: turbo_stream.replace("comment_#{@comment.id}", partial: "comments/comment", locals: { comment: @comment }) }
    end
  end

  private

  def set_blog_post
    @blog_post = BlogPost.find(params[:blog_post_id])
  end

  def set_comment
    @comment = @blog_post.comments.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:content, :parent_id)
  end

  def authorize_comment!
    unless @comment.can_be_edited_by?(current_user)
      redirect_to @blog_post, alert: "You are not authorized to perform this action."
    end
  end
end
