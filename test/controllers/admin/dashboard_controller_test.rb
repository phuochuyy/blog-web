require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin_user = users(:two) # admin user
  end

  test "should get index when authenticated as admin" do
    sign_in @admin_user
    get admin_dashboard_url
    assert_response :success
  end

  test "should redirect to login when not authenticated" do
    get admin_dashboard_url
    assert_redirected_to new_user_session_url
  end
end
