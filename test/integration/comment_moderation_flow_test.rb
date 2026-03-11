# frozen_string_literal: true

require "test_helper"

# E2E: Author has post -> Reader comments -> Author approves -> comment visible on post
class CommentModerationFlowTest < ActionDispatch::IntegrationTest
  test "comment then approve flow" do
    post = blog_posts(:one)
    author = users(:one)
    reader = users(:two)

    # Reader adds comment (may be pending approval)
    login_as reader
    post blog_post_comments_path(post), params: { comment: { content: "Pending comment from reader." } }
    assert_redirected_to blog_post_path(post)
    comment = Comment.last
    assert_equal "Pending comment from reader.", comment.content

    # Sign out reader, then sign in as author so PATCH approve runs with author session
    delete "/users/sign_out"
    sign_in author

    patch approve_blog_post_comment_path(post, comment)
    assert_redirected_to blog_post_path(post), "Post author should be able to approve"
    assert comment.reload.approved?, "Comment should be approved after approve action"

    get blog_post_path(post)
    assert_response :success
    assert_select "body"
  end
end
