class CreateTodos < ActiveRecord::Migration[7.2]
  def change
    create_table :todos do |t|
      t.string :title, null: false
      t.date :due_date, null: false
      t.string :status, default: 'pending', null: false
      t.integer :parent_id

      t.timestamps
    end

    add_index :todos, :parent_id
    add_index :todos, :status
    add_foreign_key :todos, :todos, column: :parent_id, on_delete: :cascade
  end
end
