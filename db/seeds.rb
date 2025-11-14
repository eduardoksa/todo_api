design_ui = Todo.create!(
  title: "Design da Interface do Usuário",
  due_date: Date.parse("2025-12-01"),
  status: "completed"
)

Todo.create!(
  title: "Desenvolvimento Frontend",
  due_date: Date.parse("2025-12-05"),
  status: "in_progress",
  parent_id: design_ui.id
)

Todo.create!(
  title: "Desenvolvimento da API Backend",
  due_date: Date.parse("2025-12-03"),
  status: "pending",
  parent_id: design_ui.id
)
