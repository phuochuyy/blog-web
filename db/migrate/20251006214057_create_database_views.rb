class CreateDatabaseViews < ActiveRecord::Migration[8.0]
  def up
    # View for blog post statistics
    execute <<-SQL
      CREATE VIEW blog_post_stats AS
      SELECT#{' '}
        bp.id,
        bp.title,
        bp.slug,
        bp.published,
        bp.view_count,
        bp.likes_count,
        bp.created_at,
        bp.updated_at,
        u.name as author_name,
        u.email as author_email,
        c.name as category_name,
        COUNT(DISTINCT cm.id) as comments_count,
        COUNT(DISTINCT cm_approved.id) as approved_comments_count,
        COUNT(DISTINCT l.id) as total_likes,
        COUNT(DISTINCT bt.tag_id) as tags_count,
        CASE#{' '}
          WHEN bp.view_count > 1000 THEN 'viral'
          WHEN bp.view_count > 500 THEN 'popular'
          WHEN bp.view_count > 100 THEN 'trending'
          ELSE 'normal'
        END as popularity_level,
        CASE#{' '}
          WHEN bp.likes_count > 50 THEN 'high_engagement'
          WHEN bp.likes_count > 10 THEN 'medium_engagement'
          WHEN bp.likes_count > 0 THEN 'low_engagement'
          ELSE 'no_engagement'
        END as engagement_level
      FROM blog_posts bp
      LEFT JOIN users u ON bp.user_id = u.id
      LEFT JOIN categories c ON bp.category_id = c.id
      LEFT JOIN comments cm ON bp.id = cm.blog_post_id
      LEFT JOIN comments cm_approved ON bp.id = cm_approved.blog_post_id AND cm_approved.approved = true
      LEFT JOIN likes l ON bp.id = l.blog_post_id
      LEFT JOIN blog_post_tags bt ON bp.id = bt.blog_post_id
      GROUP BY bp.id, bp.title, bp.slug, bp.published, bp.view_count, bp.likes_count,#{' '}
               bp.created_at, bp.updated_at, u.name, u.email, c.name;
    SQL

    # View for user statistics
    execute <<-SQL
      CREATE VIEW user_stats AS
      SELECT#{' '}
        u.id,
        u.name,
        u.email,
        u.role,
        u.created_at,
        u.updated_at,
        u.locked_at,
        u.failed_attempts,
        COUNT(DISTINCT bp.id) as total_posts,
        COUNT(DISTINCT bp_published.id) as published_posts,
        COUNT(DISTINCT bp_draft.id) as draft_posts,
        COUNT(DISTINCT cm.id) as total_comments,
        COUNT(DISTINCT cm_approved.id) as approved_comments,
        COUNT(DISTINCT l.id) as total_likes_given,
        COALESCE(SUM(bp_published.view_count), 0) as total_views_received,
        COALESCE(SUM(bp_published.likes_count), 0) as total_likes_received,
        CASE#{' '}
          WHEN u.role = 'admin' THEN 'administrator'
          WHEN u.role = 'author' THEN 'content_creator'
          WHEN u.role = 'reader' THEN 'community_member'
          ELSE 'unknown'
        END as user_type,
        CASE#{' '}
          WHEN u.locked_at IS NOT NULL THEN 'locked'
          WHEN u.failed_attempts > 3 THEN 'suspicious'
          WHEN COUNT(DISTINCT bp_published.id) > 10 THEN 'active_author'
          WHEN COUNT(DISTINCT cm_approved.id) > 20 THEN 'active_commenter'
          ELSE 'regular_user'
        END as user_status
      FROM users u
      LEFT JOIN blog_posts bp ON u.id = bp.user_id
      LEFT JOIN blog_posts bp_published ON u.id = bp_published.user_id AND bp_published.published = true
      LEFT JOIN blog_posts bp_draft ON u.id = bp_draft.user_id AND bp_draft.published = false
      LEFT JOIN comments cm ON u.id = cm.user_id
      LEFT JOIN comments cm_approved ON u.id = cm_approved.user_id AND cm_approved.approved = true
      LEFT JOIN likes l ON u.id = l.user_id
      GROUP BY u.id, u.name, u.email, u.role, u.created_at, u.updated_at, u.locked_at, u.failed_attempts;
    SQL

    # View for category statistics
    execute <<-SQL
      CREATE VIEW category_stats AS
      SELECT#{' '}
        c.id,
        c.name,
        c.slug,
        c.description,
        c.color,
        c.parent_id,
        parent_c.name as parent_name,
        COUNT(DISTINCT bp.id) as total_posts,
        COUNT(DISTINCT bp_published.id) as published_posts,
        COUNT(DISTINCT bp_draft.id) as draft_posts,
        COALESCE(SUM(bp_published.view_count), 0) as total_views,
        COALESCE(SUM(bp_published.likes_count), 0) as total_likes,
        COALESCE(AVG(bp_published.view_count), 0) as avg_views_per_post,
        COALESCE(AVG(bp_published.likes_count), 0) as avg_likes_per_post,
        COUNT(DISTINCT child_c.id) as subcategories_count,
        CASE#{' '}
          WHEN COUNT(DISTINCT bp_published.id) > 20 THEN 'very_popular'
          WHEN COUNT(DISTINCT bp_published.id) > 10 THEN 'popular'
          WHEN COUNT(DISTINCT bp_published.id) > 5 THEN 'moderate'
          WHEN COUNT(DISTINCT bp_published.id) > 0 THEN 'low_activity'
          ELSE 'inactive'
        END as activity_level
      FROM categories c
      LEFT JOIN categories parent_c ON c.parent_id = parent_c.id
      LEFT JOIN categories child_c ON c.id = child_c.parent_id
      LEFT JOIN blog_posts bp ON c.id = bp.category_id
      LEFT JOIN blog_posts bp_published ON c.id = bp_published.category_id AND bp_published.published = true
      LEFT JOIN blog_posts bp_draft ON c.id = bp_draft.category_id AND bp_draft.published = false
      GROUP BY c.id, c.name, c.slug, c.description, c.color, c.parent_id, parent_c.name;
    SQL

    # View for tag statistics
    execute <<-SQL
      CREATE VIEW tag_stats AS
      SELECT#{' '}
        t.id,
        t.name,
        t.slug,
        t.description,
        t.color,
        COUNT(DISTINCT bpt.blog_post_id) as usage_count,
        COUNT(DISTINCT bp_published.id) as published_posts_count,
        COALESCE(SUM(bp_published.view_count), 0) as total_views,
        COALESCE(SUM(bp_published.likes_count), 0) as total_likes,
        COALESCE(AVG(bp_published.view_count), 0) as avg_views_per_post,
        COALESCE(AVG(bp_published.likes_count), 0) as avg_likes_per_post,
        CASE#{' '}
          WHEN COUNT(DISTINCT bp_published.id) > 15 THEN 'trending'
          WHEN COUNT(DISTINCT bp_published.id) > 8 THEN 'popular'
          WHEN COUNT(DISTINCT bp_published.id) > 3 THEN 'moderate'
          WHEN COUNT(DISTINCT bp_published.id) > 0 THEN 'occasional'
          ELSE 'unused'
        END as popularity_level
      FROM tags t
      LEFT JOIN blog_post_tags bpt ON t.id = bpt.tag_id
      LEFT JOIN blog_posts bp_published ON bpt.blog_post_id = bp_published.id AND bp_published.published = true
      GROUP BY t.id, t.name, t.slug, t.description, t.color;
    SQL

    # View for daily activity statistics
    execute <<-SQL
      CREATE VIEW daily_activity_stats AS
      SELECT#{' '}
        DATE(bp.created_at) as activity_date,
        COUNT(DISTINCT bp.id) as posts_created,
        COUNT(DISTINCT bp_published.id) as posts_published,
        COUNT(DISTINCT cm.id) as comments_created,
        COUNT(DISTINCT cm_approved.id) as comments_approved,
        COUNT(DISTINCT l.id) as likes_given,
        COUNT(DISTINCT u.id) as new_users,
        COALESCE(SUM(bp_published.view_count), 0) as total_views,
        COALESCE(SUM(bp_published.likes_count), 0) as total_likes
      FROM blog_posts bp
      LEFT JOIN blog_posts bp_published ON bp.id = bp_published.id AND bp_published.published = true
      LEFT JOIN comments cm ON DATE(cm.created_at) = DATE(bp.created_at)
      LEFT JOIN comments cm_approved ON DATE(cm_approved.created_at) = DATE(bp.created_at) AND cm_approved.approved = true
      LEFT JOIN likes l ON DATE(l.created_at) = DATE(bp.created_at)
      LEFT JOIN users u ON DATE(u.created_at) = DATE(bp.created_at)
      GROUP BY DATE(bp.created_at)
      ORDER BY activity_date DESC;
    SQL

    # View for monthly trends
    execute <<-SQL
      CREATE VIEW monthly_trends AS
      SELECT#{' '}
        DATE_TRUNC('month', bp.created_at) as month,
        COUNT(DISTINCT bp.id) as posts_created,
        COUNT(DISTINCT bp_published.id) as posts_published,
        COUNT(DISTINCT cm.id) as comments_created,
        COUNT(DISTINCT l.id) as likes_given,
        COUNT(DISTINCT u.id) as new_users,
        COALESCE(SUM(bp_published.view_count), 0) as total_views,
        COALESCE(SUM(bp_published.likes_count), 0) as total_likes,
        COALESCE(AVG(bp_published.view_count), 0) as avg_views_per_post,
        COALESCE(AVG(bp_published.likes_count), 0) as avg_likes_per_post
      FROM blog_posts bp
      LEFT JOIN blog_posts bp_published ON bp.id = bp_published.id AND bp_published.published = true
      LEFT JOIN comments cm ON DATE_TRUNC('month', cm.created_at) = DATE_TRUNC('month', bp.created_at)
      LEFT JOIN likes l ON DATE_TRUNC('month', l.created_at) = DATE_TRUNC('month', bp.created_at)
      LEFT JOIN users u ON DATE_TRUNC('month', u.created_at) = DATE_TRUNC('month', bp.created_at)
      GROUP BY DATE_TRUNC('month', bp.created_at)
      ORDER BY month DESC;
    SQL

    # View for top performing content
    execute <<-SQL
      CREATE VIEW top_performing_content AS
      SELECT#{' '}
        bp.id,
        bp.title,
        bp.slug,
        bp.view_count,
        bp.likes_count,
        bp.created_at,
        u.name as author_name,
        c.name as category_name,
        COUNT(DISTINCT cm_approved.id) as comments_count,
        (bp.view_count + bp.likes_count * 5 + COUNT(DISTINCT cm_approved.id) * 3) as engagement_score,
        RANK() OVER (ORDER BY (bp.view_count + bp.likes_count * 5 + COUNT(DISTINCT cm_approved.id) * 3) DESC) as performance_rank
      FROM blog_posts bp
      LEFT JOIN users u ON bp.user_id = u.id
      LEFT JOIN categories c ON bp.category_id = c.id
      LEFT JOIN comments cm_approved ON bp.id = cm_approved.blog_post_id AND cm_approved.approved = true
      WHERE bp.published = true
      GROUP BY bp.id, bp.title, bp.slug, bp.view_count, bp.likes_count, bp.created_at, u.name, c.name
      ORDER BY engagement_score DESC;
    SQL
  end

  def down
    # Drop all views
    execute <<-SQL
      DROP VIEW IF EXISTS blog_post_stats;
      DROP VIEW IF EXISTS user_stats;
      DROP VIEW IF EXISTS category_stats;
      DROP VIEW IF EXISTS tag_stats;
      DROP VIEW IF EXISTS daily_activity_stats;
      DROP VIEW IF EXISTS monthly_trends;
      DROP VIEW IF EXISTS top_performing_content;
    SQL
  end
end
