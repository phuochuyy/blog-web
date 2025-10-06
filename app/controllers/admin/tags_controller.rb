class Admin::TagsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin
  before_action :set_tag, only: [ :show, :edit, :update, :destroy ]

  # GET /admin/tags
  def index
    @tags = Tag.includes(:blog_posts)
               .order(:name)
               .page(params[:page])
               .per(20)

    # Search functionality
    if params[:search].present?
      @tags = @tags.where("name ILIKE ? OR description ILIKE ?",
                         "%#{params[:search]}%", "%#{params[:search]}%")
    end

    # Filter by usage
    case params[:filter]
    when "popular"
      @tags = @tags.joins(:blog_posts).group("tags.id").order("COUNT(blog_posts.id) DESC")
    when "unused"
      @tags = @tags.left_joins(:blog_posts).where(blog_posts: { id: nil })
    when "recent"
      @tags = @tags.order(created_at: :desc)
    end
  end

  # GET /admin/tags/1
  def show
    @blog_posts = @tag.blog_posts.published
                      .includes(:user, :category)
                      .order(created_at: :desc)
                      .page(params[:page])
                      .per(10)
  end

  # GET /admin/tags/new
  def new
    @tag = Tag.new
  end

  # GET /admin/tags/1/edit
  def edit
  end

  # POST /admin/tags
  def create
    @tag = Tag.new(tag_params)

    respond_to do |format|
      if @tag.save
        format.html { redirect_to admin_tag_path(@tag), notice: "Tag was successfully created." }
        format.json { render :show, status: :created, location: @tag }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @tag.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /admin/tags/1
  def update
    respond_to do |format|
      if @tag.update(tag_params)
        format.html { redirect_to admin_tag_path(@tag), notice: "Tag was successfully updated." }
        format.json { render :show, status: :ok, location: @tag }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @tag.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /admin/tags/1
  def destroy
    @tag.destroy
    respond_to do |format|
      format.html { redirect_to admin_tags_path, notice: "Tag was successfully deleted." }
      format.json { head :no_content }
    end
  end

  # POST /admin/tags/bulk_action
  def bulk_action
    case params[:bulk_action]
    when "delete"
      Tag.where(id: params[:tag_ids]).destroy_all
      redirect_to admin_tags_path, notice: "Selected tags were deleted."
    when "merge"
      if params[:tag_ids].length > 1
        target_tag = Tag.find(params[:target_tag_id])
        source_tags = Tag.where(id: params[:tag_ids] - [ params[:target_tag_id] ])

        source_tags.each do |source_tag|
          # Move all blog post associations to target tag
          source_tag.blog_post_tags.update_all(tag_id: target_tag.id)
          source_tag.destroy
        end

        redirect_to admin_tag_path(target_tag), notice: "Tags were successfully merged."
      else
        redirect_to admin_tags_path, alert: "Please select at least 2 tags to merge."
      end
    else
      redirect_to admin_tags_path, alert: "Invalid action selected."
    end
  end

  private

  def set_tag
    @tag = Tag.find(params[:id])
  end

  def tag_params
    params.require(:tag).permit(:name, :description, :color)
  end

  def ensure_admin
    redirect_to root_path, alert: "Access denied." unless current_user&.admin?
  end
end
