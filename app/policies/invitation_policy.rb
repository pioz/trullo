class InvitationPolicy < ApplicationPolicy
  def create?
    user.present? && record.project.owner == user
  end

  def destroy?
    user.present? && record.project.owner == user
  end

  # Accept is handled separately (token-based, no auth required)
  def accept?
    true
  end
end
