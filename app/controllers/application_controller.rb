class ApplicationController < ActionController::Base
  layout :polar_layout
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def after_sign_in_path_for(resource)
    resource.access_role_admin? ? admin_root_path : super
  end

  def polar_layout
    devise_controller? || %w[articles mood_entries screening_tests accounts registration_verifications].include?(controller_name) ? "polar" : "application"
  end
end
