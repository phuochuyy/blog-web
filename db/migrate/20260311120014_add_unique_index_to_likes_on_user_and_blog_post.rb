class AddUniqueIndexToLikesOnUserAndBlogPost < ActiveRecord::Migration[8.0]
  def change
    # Remove duplicate likes (keep oldest per user+blog_post) before adding unique index
    reversible do |dir|
      dir.up do
        execute <<-SQL.squish
          DELETE FROM likes a
          USING likes b
          WHERE a.user_id = b.user_id
            AND a.blog_post_id = b.blog_post_id
            AND a.id > b.id
        SQL
      end
    end

    add_index :likes, [ :user_id, :blog_post_id ], unique: true
  end
end
