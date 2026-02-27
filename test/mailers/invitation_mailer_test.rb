require "test_helper"

class InvitationMailerTest < ActionMailer::TestCase
  test "invite" do
    invitation = invitations(:one)
    mail = InvitationMailer.invite(invitation)

    assert_equal [invitation.email], mail.to
    assert_includes mail.subject, invitation.project.name
    assert_includes mail.subject, invitation.invited_by.name
    assert_match invitation.token, mail.body.encoded
  end
end
