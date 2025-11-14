class Api::V1::TodosController < ApplicationController
  before_action :set_todo, only: [:show, :update, :destroy]

  def index
    page = [params[:page].to_i, 1].max
    per_page = params.fetch(:per_page, 20).to_i.clamp(1, 100)

    todos = Todo.includes(:parent, dependencies: :parent)
                .order(created_at: :desc)
                .page(page)
                .per(per_page)

    render json: {
      data: todos.map { |todo| todo_with_dependencies(todo) },
      pagination: pagination_meta(todos)
    }
  end

  def show
    render json: todo_with_dependencies(@todo)
  end

  def create
    todo = Todo.new(todo_params)

    if todo.save
      render json: todo_with_dependencies(todo), status: :created
    else
      render json: { errors: todo.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @todo.update(todo_params)
      render json: todo_with_dependencies(@todo)
    else
      render json: { errors: @todo.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @todo.destroy
    head :no_content
  end

  private

  def set_todo
    @todo = Todo.find(params[:id])
  end

  def todo_params
    params.require(:todo).permit(:title, :due_date, :status, :parent_id)
  end

  def todo_with_dependencies(todo)
    {
      id: todo.id,
      title: todo.title,
      due_date: todo.due_date,
      status: todo.status,
      parent_id: todo.parent_id,
      parent: todo.parent ? { id: todo.parent.id, title: todo.parent.title } : nil,
      dependencies: todo.dependencies.map { |dep| { id: dep.id, title: dep.title, due_date: dep.due_date, status: dep.status } },
      created_at: todo.created_at,
      updated_at: todo.updated_at
    }
  end

  def pagination_meta(collection)
    {
      current_page: collection.current_page,
      next_page: collection.next_page,
      prev_page: collection.prev_page,
      total_pages: collection.total_pages,
      total_count: collection.total_count,
      per_page: collection.limit_value
    }
  end
end
