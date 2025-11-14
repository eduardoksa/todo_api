class TodoDependencyUpdater
  def initialize(todo)
    @todo = todo
  end

  def self.call(todo)
    new(todo).call
  end

  def call
    return unless has_dependencies?
    return if date_difference.zero?

    @todo.dependencies.each { |dep| dep.update!(due_date: dep.due_date + date_difference) }
  end

  private

  def has_dependencies?
    @todo.dependencies.any?
  end

  def date_difference
    return 0 unless @todo.due_date && @todo.due_date_before_last_save
    @todo.due_date - @todo.due_date_before_last_save
  end
end
