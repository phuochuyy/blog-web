class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [ :show, :edit, :update, :destroy, :lock, :unlock ]
  before_action :authorize_user_record!, only: [ :show, :edit, :update, :destroy ]
  before_action :require_admin!, only: [ :lock, :unlock ]

  def index
    authorize User
    @users = User.all.order(:name)
  end

  def show
    @blog_posts = @user.blog_posts.order(created_at: :desc)
  end

  def edit
  end

  def update
    respond_to do |format|
      basic_params = user_params
      role_changes = role_params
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

  def destroy
    @user.destroy!
    respond_to do |format|
      format.html { redirect_to users_path, status: :see_other, notice: "User was successfully deleted." }
      format.json { head :no_content }
    end
  end

  def lock
    if @user == current_user
      redirect_to @user, alert: "You cannot lock your own account."
      return
    end
    @user.deactivate_with_cleanup
    redirect_to @user, notice: "The account has been locked."
  end

  def unlock
    @user.reactivate_account
    redirect_to @user, notice: "The account has been unlocked."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:name, :email)
  end

  def role_params
    return {} unless current_user.admin?

    new_role = params.require(:user).permit(:role)[:role]
    if %w[admin author reader].include?(new_role)
      { role: new_role }
    else
      {}
    end
  end

  def authorize_user_record!
    authorize @user
  end
end
