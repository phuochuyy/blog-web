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
      if @user.update(user_params)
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
      params.require(:user).permit(:name, :email, :role)
    else
      params.require(:user).permit(:name, :email)
    end
  end

  def authorize_user!
    unless current_user.admin? || current_user == @user
      redirect_to users_path, alert: "You are not authorized to perform this action."
    end
  end
end
