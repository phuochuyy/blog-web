xml.instruct! :xml, version: "1.0"
xml.rss version: "2.0", "xmlns:atom" => "http://www.w3.org/2005/Atom" do
  xml.channel do
    xml.title "BlogHub - Latest Comments"
    xml.description "Latest comments from BlogHub community"
    xml.link blog_posts_url
    xml.language "en"
    xml.managingEditor "admin@bloghub.com (BlogHub Team)"
    xml.webMaster "admin@bloghub.com (BlogHub Team)"
    xml.lastBuildDate @comments.first&.created_at&.rfc822
    xml.generator "BlogHub Rails Application"

    # Atom self link
    xml.atom :link, href: feeds_comments_url(format: :rss), rel: "self", type: "application/rss+xml"

    @comments.each do |comment|
      xml.item do
        xml.title "Comment on: #{comment.blog_post.title}"
        xml.description comment.content
        xml.pubDate comment.created_at.rfc822
        xml.link blog_post_url(comment.blog_post, anchor: "comment_#{comment.id}")
        xml.guid blog_post_url(comment.blog_post, anchor: "comment_#{comment.id}"), isPermaLink: true
        xml.author "#{comment.user.display_name} (#{comment.user.email})"

        # Add blog post information
        xml.blogPostTitle comment.blog_post.title
        xml.blogPostLink blog_post_url(comment.blog_post)
        xml.isReply comment.reply?
        xml.parentCommentId comment.parent_id if comment.reply?
      end
    end
  end
end
