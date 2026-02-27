class ProjectPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present? && (record.owner == user || record.member?(user))
  end

  def create?
    user.present?
  end

  def update?
    user.present? && record.owner == user
  end

  def destroy?
    user.present? && record.owner == user
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:project_memberships).where(project_memberships: { user_id: user.id })
    end
  end
end
