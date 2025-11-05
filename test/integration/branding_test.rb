require "test_helper"

class BrandingTest < ActionDispatch::IntegrationTest
  test "layout uses vLex brand" do
    puts "Running branding test" if ENV["CI"].nil?
    get root_path
    assert_response :success
    assert_includes @response.body, 'meta name="application-name" content="vLex"'
    assert_includes @response.body, "<title>vLex"
  end
end
