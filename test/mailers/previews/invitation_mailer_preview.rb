# Preview all emails at http://localhost:3000/rails/mailers/invitation_mailer
class InvitationMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/invitation_mailer/invite
  def invite
    invitation = Invitation.first || Invitation.new(
      email: "preview@example.com",
      token: "preview_token_123",
      project: Project.first,
      invited_by: User.first
    )
    InvitationMailer.invite(invitation)
  end
end
