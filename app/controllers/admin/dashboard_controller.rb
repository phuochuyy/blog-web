class Admin::DashboardController < ApplicationController
  before_action :require_admin!

  def index
    @users = User.all
    @blog_posts = BlogPost.all
    @total_users = User.count
    @total_posts = BlogPost.count
    @admin_count = User.where(role: "admin").count
    @author_count = User.where(role: "author").count
    @reader_count = User.where(role: "reader").count
  end
end
