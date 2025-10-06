module ApplicationHelper
  # RSS Feed helpers
  def rss_feed_links
    content_tag :div, class: "rss-feeds" do
      concat auto_discovery_link_tag(:rss, feeds_posts_path, title: "Latest Posts RSS Feed")
      concat auto_discovery_link_tag(:rss, feeds_comments_path, title: "Latest Comments RSS Feed")
    end
  end

  def rss_feed_urls
    {
      posts: feeds_posts_url,
      comments: feeds_comments_url
    }
  end

  def author_rss_feed_url(author)
    feeds_author_url(author)
  end

  # Search helpers
  def has_active_filters?
    params[:author].present? ||
    params[:category].present? ||
    params[:tags].present? ||
    params[:date_from].present? ||
    params[:date_to].present? ||
    params[:min_views].present? ||
    params[:max_reading_time].present?
  end

  def remove_filter_path(filter_name, value = nil)
    new_params = params.except(:controller, :action, :page)

    case filter_name
    when :author, :category, :min_views, :max_reading_time
      new_params.delete(filter_name)
    when :tags
      if value
        new_params[:tags] = new_params[:tags]&.reject { |tag| tag == value }
        new_params.delete(:tags) if new_params[:tags].empty?
      else
        new_params.delete(:tags)
      end
    when :date_range
      new_params.delete(:date_from)
      new_params.delete(:date_to)
    end

    search_blog_posts_path(new_params)
  end

  def search_highlight(text, query)
    return text unless query.present?

    highlighted = text.gsub(/(#{Regexp.escape(query)})/i, '<mark>\1</mark>')
    highlighted.html_safe
  end

  def search_result_excerpt(text, query, length = 200)
    return truncate(text, length: length) unless query.present?

    # Find the position of the query in the text
    position = text.downcase.index(query.downcase)

    if position
      # Extract text around the query
      start_pos = [ position - length/2, 0 ].max
      end_pos = [ position + query.length + length/2, text.length ].min

      excerpt = text[start_pos..end_pos]
      excerpt = "..." + excerpt if start_pos > 0
      excerpt = excerpt + "..." if end_pos < text.length

      search_highlight(excerpt, query)
    else
      truncate(text, length: length)
    end
  end
end
