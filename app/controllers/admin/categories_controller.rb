class Admin::CategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin
  before_action :set_category, only: [ :show, :edit, :update, :destroy ]

  # GET /admin/categories
  def index
    @categories = Category.includes(:parent, :children, :blog_posts)
                         .order(:name)
                         .page(params[:page])
                         .per(20)

    # Search functionality
    if params[:search].present?
      @categories = @categories.where("name ILIKE ? OR description ILIKE ?",
                                    "%#{params[:search]}%", "%#{params[:search]}%")
    end

    # Filter by type
    case params[:filter]
    when "root"
      @categories = @categories.root_categories
    when "subcategories"
      @categories = @categories.subcategories
    when "popular"
      @categories = @categories.joins(:blog_posts).group("categories.id").order("COUNT(blog_posts.id) DESC")
    when "unused"
      @categories = @categories.left_joins(:blog_posts).where(blog_posts: { id: nil })
    end
  end

  # GET /admin/categories/1
  def show
    @blog_posts = @category.all_blog_posts.published
                          .includes(:user, :tags)
                          .order(created_at: :desc)
                          .page(params[:page])
                          .per(10)
  end

  # GET /admin/categories/new
  def new
    @category = Category.new
    @parent_categories = Category.root_categories.order(:name)
  end

  # GET /admin/categories/1/edit
  def edit
    @parent_categories = Category.root_categories.where.not(id: @category.id).order(:name)
  end

  # POST /admin/categories
  def create
    @category = Category.new(category_params)

    respond_to do |format|
      if @category.save
        format.html { redirect_to admin_category_path(@category), notice: "Category was successfully created." }
        format.json { render :show, status: :created, location: @category }
      else
        @parent_categories = Category.root_categories.order(:name)
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @category.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /admin/categories/1
  def update
    respond_to do |format|
      if @category.update(category_params)
        format.html { redirect_to admin_category_path(@category), notice: "Category was successfully updated." }
        format.json { render :show, status: :ok, location: @category }
      else
        @parent_categories = Category.root_categories.where.not(id: @category.id).order(:name)
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @category.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /admin/categories/1
  def destroy
    # Check if category has children
    if @category.children.any?
      redirect_to admin_categories_path, alert: "Cannot delete category with subcategories. Please delete subcategories first."
      return
    end

    # Check if category has blog posts
    if @category.blog_posts.any?
      redirect_to admin_categories_path, alert: "Cannot delete category with blog posts. Please reassign posts first."
      return
    end

    @category.destroy
    respond_to do |format|
      format.html { redirect_to admin_categories_path, notice: "Category was successfully deleted." }
      format.json { head :no_content }
    end
  end

  # POST /admin/categories/bulk_action
  def bulk_action
    case params[:bulk_action]
    when "delete"
      categories = Category.where(id: params[:category_ids])
      categories.each do |category|
        if category.children.empty? && category.blog_posts.empty?
          category.destroy
        end
      end
      redirect_to admin_categories_path, notice: "Selected categories were deleted (excluding those with children or posts)."
    when "move_posts"
      if params[:category_ids].length > 1
        target_category = Category.find(params[:target_category_id])
        source_categories = Category.where(id: params[:category_ids] - [ params[:target_category_id] ])

        source_categories.each do |source_category|
          source_category.blog_posts.update_all(category_id: target_category.id)
        end

        redirect_to admin_category_path(target_category), notice: "Posts were successfully moved to target category."
      else
        redirect_to admin_categories_path, alert: "Please select at least 2 categories to move posts."
      end
    else
      redirect_to admin_categories_path, alert: "Invalid action selected."
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description, :color, :parent_id)
  end

  def ensure_admin
    redirect_to root_path, alert: "Access denied." unless current_user&.admin?
  end
end
