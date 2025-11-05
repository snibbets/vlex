require "test_helper"

class StylePresenceTest < ActionDispatch::IntegrationTest
  test "root page includes app-shell wrapper and global header" do
    get root_path
    assert_response :success
    assert_includes @response.body, 'class="app-shell"'
    assert_includes @response.body, "global-header"
    assert_includes @response.body, "vLex License Manager"
  end
end
