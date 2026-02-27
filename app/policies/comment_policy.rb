class CommentPolicy < ApplicationPolicy
  def create?
    user.present? && record.task.project.member?(user)
  end

  def destroy?
    user.present? && record.user == user
  end
end
