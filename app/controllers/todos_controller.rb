class TodosController < ApplicationController
  before_action :set_todo, only: %i[edit update destroy toggle]

  def index
    @todos = Todo.all_todos
  end

  def new
    @todo = Todo.new
  end

  def create
    @todo = Todo.new
    @todo.id = SecureRandom.uuid
    @todo.title = todo_params[:title]
    @todo.completed = false
    @todo.created_at = Time.current.iso8601

    if @todo.title.present? && @todo.save
      redirect_to todos_path, notice: "Todo を作成しました。"
    else
      flash.now[:alert] = "タイトルを入力してください。"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    @todo.title = todo_params[:title]

    if @todo.title.present? && @todo.save
      redirect_to todos_path, notice: "Todo を更新しました。"
    else
      flash.now[:alert] = "タイトルを入力してください。"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @todo.delete!
    redirect_to todos_path, notice: "Todo を削除しました。"
  end

  def toggle
    @todo.completed = !@todo.completed
    @todo.save
    redirect_to todos_path
  end

  private

  def set_todo
    @todo = Todo.find(params[:id])
    redirect_to todos_path, alert: "Todo が見つかりません。" unless @todo
  end

  def todo_params
    params.require(:todo).permit(:title)
  end
end
