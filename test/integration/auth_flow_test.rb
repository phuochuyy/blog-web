# frozen_string_literal: true

require "test_helper"

class AuthFlowTest < ActionDispatch::IntegrationTest
  test "sign up with valid data creates user and redirects" do
    get new_user_registration_path
    assert_response :success

    assert_difference "User.count", 1 do
      post user_registration_path, params: {
        user: {
          email: "newuser@example.com",
          name: "New User",
          password: "password123",
          password_confirmation: "password123",
          role: "reader"
        }
      }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
    assert_select "body" # page loads
  end

  test "login with valid credentials signs in and redirects" do
    user = users(:one)
    get new_user_session_path
    assert_response :success

    post user_session_path, params: { user: { email: user.email, password: "password123" } }
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "login with invalid password does not sign in" do
    user = users(:one)
    post user_session_path, params: { user: { email: user.email, password: "wrongpassword" } }
    assert_response :unprocessable_entity
  end

  test "logout signs out and redirects" do
    login_as users(:one)
    delete destroy_user_session_path
    assert_redirected_to root_path
  end
end
