class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [ :show, :edit, :update, :destroy ]
  before_action :require_admin!, only: [ :index, :destroy ]
  before_action :authorize_user!, only: [ :edit, :update ]

  # GET /users
  def index
    @users = User.all.order(:name)
  end

  # GET /users/1
  def show
    @blog_posts = @user.blog_posts.order(created_at: :desc)
  end

  # GET /users/1/edit
  def edit
  end

  # PATCH/PUT /users/1
  def update
    respond_to do |format|
      # Update basic user info
      basic_params = user_params
      role_changes = role_params

      # Combine params safely
      update_params = basic_params.merge(role_changes)

      if @user.update(update_params)
        format.html { redirect_to @user, notice: "User was successfully updated." }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy!
    respond_to do |format|
      format.html { redirect_to users_path, status: :see_other, notice: "User was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    if current_user.admin?
      # Admin can only edit basic info, not role (role changes require special process)
      params.require(:user).permit(:name, :email)
    else
      # Regular users can only edit their own basic info
      params.require(:user).permit(:name, :email)
    end
  end

  # Separate method for role changes (admin only, with additional validation)
  def role_params
    return {} unless current_user.admin?

    # Additional validation for role changes
    new_role = params.require(:user).permit(:role)[:role]
    if %w[admin author reader].include?(new_role)
      { role: new_role }
    else
      {}
    end
  end

  def authorize_user!
    unless current_user.admin? || current_user == @user
      redirect_to users_path, alert: "You are not authorized to perform this action."
    end
  end
end
