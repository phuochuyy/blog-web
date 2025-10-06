class AddCheckConstraints < ActiveRecord::Migration[8.0]
  def up
    # Blog Posts constraints
    execute <<-SQL
      ALTER TABLE blog_posts#{' '}
      ADD CONSTRAINT check_blog_posts_view_count_positive#{' '}
      CHECK (view_count >= 0);
    SQL

    execute <<-SQL
      ALTER TABLE blog_posts#{' '}
      ADD CONSTRAINT check_blog_posts_likes_count_positive#{' '}
      CHECK (likes_count >= 0);
    SQL

    execute <<-SQL
      ALTER TABLE blog_posts#{' '}
      ADD CONSTRAINT check_blog_posts_title_not_empty#{' '}
      CHECK (length(trim(title)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE blog_posts#{' '}
      ADD CONSTRAINT check_blog_posts_meta_title_length#{' '}
      CHECK (meta_title IS NULL OR length(meta_title) <= 255);
    SQL

    execute <<-SQL
      ALTER TABLE blog_posts#{' '}
      ADD CONSTRAINT check_blog_posts_meta_description_length#{' '}
      CHECK (meta_description IS NULL OR length(meta_description) <= 500);
    SQL

    # Comments constraints
    execute <<-SQL
      ALTER TABLE comments#{' '}
      ADD CONSTRAINT check_comments_content_not_empty#{' '}
      CHECK (length(trim(content)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE comments#{' '}
      ADD CONSTRAINT check_comments_content_length#{' '}
      CHECK (length(content) <= 1000);
    SQL

    execute <<-SQL
      ALTER TABLE comments#{' '}
      ADD CONSTRAINT check_comments_no_self_reply#{' '}
      CHECK (parent_id IS NULL OR parent_id != id);
    SQL

    # Users constraints
    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_name_not_empty#{' '}
      CHECK (name IS NULL OR length(trim(name)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_name_length#{' '}
      CHECK (name IS NULL OR length(name) <= 50);
    SQL

    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_role_valid#{' '}
      CHECK (role IN ('admin', 'author', 'reader'));
    SQL

    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_failed_attempts_positive#{' '}
      CHECK (failed_attempts IS NULL OR failed_attempts >= 0);
    SQL

    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_bio_length#{' '}
      CHECK (bio IS NULL OR length(bio) <= 500);
    SQL

    execute <<-SQL
      ALTER TABLE users#{' '}
      ADD CONSTRAINT check_users_location_length#{' '}
      CHECK (location IS NULL OR length(location) <= 100);
    SQL

    # Tags constraints
    execute <<-SQL
      ALTER TABLE tags#{' '}
      ADD CONSTRAINT check_tags_name_not_empty#{' '}
      CHECK (length(trim(name)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE tags#{' '}
      ADD CONSTRAINT check_tags_slug_not_empty#{' '}
      CHECK (length(trim(slug)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE tags#{' '}
      ADD CONSTRAINT check_tags_color_format#{' '}
      CHECK (color ~ '^#[0-9A-Fa-f]{6}$');
    SQL

    # Categories constraints
    execute <<-SQL
      ALTER TABLE categories#{' '}
      ADD CONSTRAINT check_categories_name_not_empty#{' '}
      CHECK (length(trim(name)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE categories#{' '}
      ADD CONSTRAINT check_categories_slug_not_empty#{' '}
      CHECK (length(trim(slug)) > 0);
    SQL

    execute <<-SQL
      ALTER TABLE categories#{' '}
      ADD CONSTRAINT check_categories_color_format#{' '}
      CHECK (color ~ '^#[0-9A-Fa-f]{6}$');
    SQL

    execute <<-SQL
      ALTER TABLE categories#{' '}
      ADD CONSTRAINT check_categories_no_self_parent#{' '}
      CHECK (parent_id IS NULL OR parent_id != id);
    SQL

    # Blog Post Tags constraints
    execute <<-SQL
      ALTER TABLE blog_post_tags#{' '}
      ADD CONSTRAINT check_blog_post_tags_no_duplicate#{' '}
      CHECK (blog_post_id != tag_id);
    SQL
  end

  def down
    # Remove all check constraints
    execute <<-SQL
      ALTER TABLE blog_posts DROP CONSTRAINT IF EXISTS check_blog_posts_view_count_positive;
      ALTER TABLE blog_posts DROP CONSTRAINT IF EXISTS check_blog_posts_likes_count_positive;
      ALTER TABLE blog_posts DROP CONSTRAINT IF EXISTS check_blog_posts_title_not_empty;
      ALTER TABLE blog_posts DROP CONSTRAINT IF EXISTS check_blog_posts_meta_title_length;
      ALTER TABLE blog_posts DROP CONSTRAINT IF EXISTS check_blog_posts_meta_description_length;
    SQL

    execute <<-SQL
      ALTER TABLE comments DROP CONSTRAINT IF EXISTS check_comments_content_not_empty;
      ALTER TABLE comments DROP CONSTRAINT IF EXISTS check_comments_content_length;
      ALTER TABLE comments DROP CONSTRAINT IF EXISTS check_comments_no_self_reply;
    SQL

    execute <<-SQL
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_name_not_empty;
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_name_length;
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_role_valid;
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_failed_attempts_positive;
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_bio_length;
      ALTER TABLE users DROP CONSTRAINT IF EXISTS check_users_location_length;
    SQL

    execute <<-SQL
      ALTER TABLE tags DROP CONSTRAINT IF EXISTS check_tags_name_not_empty;
      ALTER TABLE tags DROP CONSTRAINT IF EXISTS check_tags_slug_not_empty;
      ALTER TABLE tags DROP CONSTRAINT IF EXISTS check_tags_color_format;
    SQL

    execute <<-SQL
      ALTER TABLE categories DROP CONSTRAINT IF EXISTS check_categories_name_not_empty;
      ALTER TABLE categories DROP CONSTRAINT IF EXISTS check_categories_slug_not_empty;
      ALTER TABLE categories DROP CONSTRAINT IF EXISTS check_categories_color_format;
      ALTER TABLE categories DROP CONSTRAINT IF EXISTS check_categories_no_self_parent;
    SQL

    execute <<-SQL
      ALTER TABLE blog_post_tags DROP CONSTRAINT IF EXISTS check_blog_post_tags_no_duplicate;
    SQL
  end
end
