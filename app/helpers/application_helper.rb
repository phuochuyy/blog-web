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
end
