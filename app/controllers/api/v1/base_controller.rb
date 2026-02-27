class Api::V1::BaseController < ActionController::API
  before_action :authenticate!

  private

  def authenticate!
    token = request.headers["Authorization"]&.delete_prefix("Bearer ")
    @current_api_user = User.find_by(api_token: token) if token.present?
    head :unauthorized unless @current_api_user
  end

  attr_reader :current_api_user
end
