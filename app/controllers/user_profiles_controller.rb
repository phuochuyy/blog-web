class UserProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [ :show, :edit, :update ]
  before_action :authorize_user!, only: [ :edit, :update ]

  # GET /users/:id/profile
  def show
    @user_posts = @user.blog_posts.published
                      .includes(:category, :tags, :likes)
                      .order(created_at: :desc)
                      .page(params[:page])
                      .per(12)

    @recent_comments = @user.comments.approved
                           .includes(:blog_post)
                           .order(created_at: :desc)
                           .limit(5)

    # Set SEO meta tags
    @page_title = "#{@user.display_name} - Profile"
    @meta_description = @user.full_bio
  end

  # GET /users/:id/profile/edit
  def edit
  end

  # PATCH/PUT /users/:id/profile
  def update
    respond_to do |format|
      if @user.update(user_profile_params)
        format.html {
          redirect_to profile_user_path(@user),
          notice: "Profile was successfully updated."
        }
        format.json { render :show, status: :ok, location: profile_user_path(@user) }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def authorize_user!
    unless current_user.can_edit_user?(@user)
      redirect_to root_path, alert: "You are not authorized to perform this action."
    end
  end

  def user_profile_params
    # Only allow profile fields, not sensitive fields like role, email, etc.
    params.require(:user).permit(
      :bio, :location, :website, :twitter, :linkedin, :github, :avatar
    )
  end
end
