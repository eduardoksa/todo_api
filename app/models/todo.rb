class Todo < ApplicationRecord
  belongs_to :parent, class_name: 'Todo', optional: true
  has_many :dependencies, class_name: 'Todo', foreign_key: 'parent_id', dependent: :destroy

  enum :status, { pending: "pending", in_progress: "in_progress", completed: "completed" }, validate: true

  validates :title, presence: true, length: { minimum: 3, maximum: 255 }
  validates :due_date, presence: true
  validates :status, presence: true
  validates_with DependenciesLimitValidator

  after_update :update_dependent_dates, if: :saved_change_to_due_date?

  private

  def update_dependent_dates
    TodoDependencyUpdater.call(self)
  end
end
