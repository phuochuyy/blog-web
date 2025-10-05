xml.instruct! :xml, version: "1.0"
xml.rss version: "2.0", "xmlns:atom" => "http://www.w3.org/2005/Atom" do
  xml.channel do
    xml.title "BlogHub - Posts by #{@author.display_name}"
    xml.description "Latest blog posts by #{@author.display_name} on BlogHub"
    xml.link user_url(@author)
    xml.language "en"
    xml.managingEditor "#{@author.email} (#{@author.display_name})"
    xml.webMaster "admin@bloghub.com (BlogHub Team)"
    xml.lastBuildDate @blog_posts.first&.created_at&.rfc822
    xml.generator "BlogHub Rails Application"

    # Atom self link
    xml.atom :link, href: feeds_author_url(@author, format: :rss), rel: "self", type: "application/rss+xml"

    @blog_posts.each do |post|
      xml.item do
        xml.title post.title
        xml.description truncate(strip_tags(post.body.to_s), length: 300)
        xml.pubDate post.created_at.rfc822
        xml.link blog_post_url(post)
        xml.guid blog_post_url(post), isPermaLink: true
        xml.author "#{@author.display_name} (#{@author.email})"
        xml.category post.tags if post.tags.present?

        # Add view count and like count as custom elements
        xml.viewCount post.view_count
        xml.likeCount post.like_count
        xml.commentCount post.approved_comments.count
      end
    end
  end
end
