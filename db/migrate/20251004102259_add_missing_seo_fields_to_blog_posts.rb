class AddMissingSeoFieldsToBlogPosts < ActiveRecord::Migration[8.0]
  def change
    add_column :blog_posts, :published, :boolean, default: true, null: false
    add_column :blog_posts, :slug, :string
    add_column :blog_posts, :view_count, :integer, default: 0, null: false

    # Add indexes for better query performance
    add_index :blog_posts, :published
    add_index :blog_posts, :slug, unique: true
    add_index :blog_posts, :view_count
    add_index :blog_posts, [ :published, :created_at ]
    add_index :blog_posts, [ :user_id, :published ]
  end
end
