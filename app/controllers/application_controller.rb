class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include Pundit::Authorization

  around_action :set_current_request_id
  after_action :verify_authorized, unless: :devise_controller?

  helper_method :current_user, :user_signed_in?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def user_signed_in?
    current_user.present?
  end

  def authenticate_user!
    return if user_signed_in?

    session[:return_to] = request.url
    redirect_to root_path, alert: "You must be logged in to access this page."
  end

  def user_not_authorized
    redirect_to root_path, alert: "You are not authorized to perform this action."
  end

  def devise_controller?
    false
  end

  def set_current_request_id
    Current.request_id = request.request_id
    yield
  end
end
