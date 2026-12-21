require "test_helper"

class PolarStyleGuideTest < ActionDispatch::IntegrationTest
  test "public style guide includes all seven sections and responsive assets" do
    get style_guide_path

    assert_response :success
    assert_select "meta[name=viewport][content=?]", "width=device-width, initial-scale=1"
    assert_select "link[href='/polar-style-guide/responsive.css']", count: 1
    assert_select "main.guide-content section", count: 7
    assert_select "header.site-header", count: 1
    assert_select "header.site-header details.mobile-menu summary[aria-label]", count: 1
    assert_select "header.site-header nav a[href=?]", articles_path
    assert_select "img[src^='/polar-style-guide/assets/']" do |elements|
      assert elements.all? { |img| Rails.root.join("public", img["src"].delete_prefix("/")).file? }
    end
  end

  test "old styleguide URL redirects to the canonical route" do
    get "/styleguide"
    assert_redirected_to style_guide_path
  end
end
