class InvitationsController < ApplicationController
  before_action :authenticate_user!, except: [:accept]
  before_action :set_project, except: [:accept]
  skip_after_action :verify_authorized, only: [:accept]

  def new
    @invitation = @project.invitations.new
    authorize @invitation
  end

  def create
    @invitation = @project.invitations.new(invitation_params)
    @invitation.invited_by = current_user
    authorize @invitation

    if @invitation.save
      InvitationMailer.invite(@invitation).deliver_later
      redirect_to @project, notice: "Invitation sent to #{@invitation.email}."
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    @invitation = @project.invitations.find(params[:id])
    authorize @invitation
    @invitation.destroy
    redirect_to @project, notice: "Invitation cancelled."
  end

  def accept
    @invitation = Invitation.find_by(token: params[:token])

    if @invitation.nil?
      redirect_to root_path, alert: "Invitation not found."
      return
    end

    unless user_signed_in?
      session[:pending_invitation_token] = params[:token]
      redirect_to root_path, notice: "Sign in with Google to accept the invitation."
      return
    end

    if @invitation.accept!(current_user)
      redirect_to @invitation.project, notice: "You have joined the project!"
    else
      redirect_to root_path, alert: "This invitation is not valid for your account (#{current_user.email})."
    end
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def invitation_params
    params.expect(invitation: [:email])
  end
end
