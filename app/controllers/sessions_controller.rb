class SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: :create
  skip_after_action :verify_authorized

  def create
    auth = request.env["omniauth.auth"]
    user = User.find_or_create_from_omniauth(auth)
    session[:user_id] = user.id

    project = process_pending_invitation(user)

    redirect_to(project || session.delete(:return_to) || projects_path, notice: "Signed in as #{user.name}.")
  end

  def destroy
    session[:user_id] = nil
    redirect_to root_path, notice: "Signed out successfully."
  end

  def failure
    redirect_to root_path, alert: "Authentication failed: #{params[:message]&.humanize}."
  end

  private

  def process_pending_invitation(user)
    token = session.delete(:pending_invitation_token)
    return unless token

    invitation = Invitation.find_by(token: token)
    return unless invitation

    if invitation.accept!(user)
      invitation.project
    else
      flash[:alert] = "The invitation is not valid for your account (#{user.email})."
      nil
    end
  end
end
