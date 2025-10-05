class AddLikesCountToBlogPosts < ActiveRecord::Migration[8.0]
  def change
    add_column :blog_posts, :likes_count, :integer, default: 0, null: false
  end
end
