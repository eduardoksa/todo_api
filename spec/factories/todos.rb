FactoryBot.define do
  factory :todo do
    title { Faker::Lorem.sentence(word_count: 3) }
    due_date { Faker::Date.forward(days: 30) }
    status { %w[pending in_progress completed].sample }

    trait :pending do
      status { "pending" }
    end

    trait :in_progress do
      status { "in_progress" }
    end

    trait :completed do
      status { "completed" }
    end

    trait :with_parent do
      association :parent, factory: :todo
    end

    trait :future_date do
      due_date { 1.week.from_now.to_date }
    end

    trait :past_date do
      due_date { 1.week.ago.to_date }
    end

    factory :todo_with_dependencies do
      after(:create) do |todo|
        create_list(:todo, 2, parent: todo)
      end
    end

    factory :todo_hierarchy do
      after(:create) do |parent|
        child1 = create(:todo, parent: parent, due_date: parent.due_date + 1.day)
        child2 = create(:todo, parent: parent, due_date: parent.due_date + 2.days)

        create(:todo, parent: child1, due_date: child1.due_date + 1.day)
        create(:todo, parent: child2, due_date: child2.due_date + 1.day)
      end
    end
  end
end
