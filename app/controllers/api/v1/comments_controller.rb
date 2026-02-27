class Api::V1::CommentsController < BaseController
  before_action :set_project_and_task

  def create
    comment = @task.comments.new(comment_params)
    comment.user = current_api_user

    if comment.save
      render json: { id: comment.id, body: comment.body.to_plain_text,
                     created_at: comment.created_at }, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def set_project_and_task
    project = Project.find(params[:project_id])
    @task   = project.tasks.find(params[:task_id])
  end

  def comment_params
    params.expect(comment: [:body])
  end
end
