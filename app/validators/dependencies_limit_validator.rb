class DependenciesLimitValidator < ActiveModel::Validator
  def validate(record)
    return unless record.parent_id.present?
    return unless record.new_record? || record.will_save_change_to_parent_id?

    record.errors.add(:parent, "cannot have more than 10 dependencies") if reach_limit?(record)
  end

  private

  def reach_limit?(record)
    record.parent&.dependencies.count.to_i >= 10
  end
end
