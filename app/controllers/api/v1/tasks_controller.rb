class Api::V1::TasksController < BaseController
  before_action :set_project

  def index
    tasks = @project.tasks.map do |t|
      { id: t.id, title: t.title, status: t.status, labels: t.labels,
        created_at: t.created_at }
    end
    render json: tasks
  end

  def create
    task = @project.tasks.new(task_params)
    task.created_by = current_api_user

    if task.save
      render json: { id: task.id, title: task.title, status: task.status,
                     labels: task.labels }, status: :created
    else
      render json: { errors: task.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def task_params
    params.expect(task: [:title, :description, { labels: [] }])
  end
end
