require "test_helper"

class SessionsTest < ActionDispatch::IntegrationTest
  test "login page renders and guests see a login link" do
    get login_path

    assert_response :success
    assert_select "form[action='#{login_path}'][method='post']"
    assert_select "input[name='email']"
    assert_select "input[name='password']"
    assert_select "a.nav-button[href='#{login_path}']", text: "Log in"
  end

  test "valid credentials sign the user in" do
    post login_path, params: { email: users(:maya).email, password: "password123" }

    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
    assert_select ".site-nav", text: /Maya Chen/
    assert_select ".flash--notice", text: /Signed in successfully/
  end

  test "invalid credentials return 422 with an alert" do
    post login_path, params: { email: users(:maya).email, password: "wrong-password" }

    assert_response :unprocessable_entity
    assert_select ".flash--alert", text: /Invalid email or password/
    assert_select "input[name='email'][value='maya@example.edu']"
  end

  test "login returns to the requested page" do
    get new_item_path
    assert_redirected_to login_path

    post login_path, params: { email: users(:maya).email, password: "password123" }

    assert_redirected_to new_item_path
  end

  test "signed in user is redirected away from the login page" do
    sign_in_as(users(:maya))

    get login_path

    assert_redirected_to root_path
  end

  test "logout ends the session" do
    sign_in_as(users(:maya))
    assert_redirected_to root_path

    delete logout_path

    assert_redirected_to root_path
    get claims_path
    assert_redirected_to login_path
  end
end
