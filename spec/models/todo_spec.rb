require 'rails_helper'

RSpec.describe Todo, type: :model do
  describe "associations" do
    it { should belong_to(:parent).class_name('Todo').optional }
    it { should have_many(:dependencies).class_name('Todo').with_foreign_key('parent_id').dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:due_date) }
    it { should validate_presence_of(:status) }
    it { should validate_inclusion_of(:status).in_array(%w[pending in_progress completed]) }

    it "validates length limits" do
      expect(build(:todo, title: "   ")).not_to be_valid
      expect(build(:todo, title: "aa")).not_to be_valid
      expect(build(:todo, title: "a" * 256)).not_to be_valid
      expect(build(:todo, title: "a" * 100)).to be_valid
    end
  end

  describe "callbacks" do
    let!(:todo) do
      create(:todo, due_date: Date.new(2025, 1, 10), status: "pending")
    end

    context "when due_date change" do
      it "call TodoDependencyUpdater" do
        new_date = Date.new(2025, 1, 20)

        expect(TodoDependencyUpdater).to receive(:call).with(todo)

        todo.update(due_date: new_date)
      end
    end

    context "when due_date does NOT change" do
      it "does not call TodoDependencyUpdater" do
        expect(TodoDependencyUpdater).not_to receive(:call)

        todo.update(title: "novo título")
      end
    end
  end

  describe "dependencies behaviour" do
    let!(:parent) { create(:todo) }
    let!(:child1) { create(:todo, parent: parent) }
    let!(:child2) { create(:todo, parent: parent) }

    it "lists dependencies correctly" do
      expect(parent.dependencies).to contain_exactly(child1, child2)
    end

    it "removes dependencies when the parent is removed" do
      expect { parent.destroy }.to change { Todo.count }.by(-3)
    end

    it "allows creating a todo without a parent at runtime" do
      expect(create(:todo, parent: nil)).to be_valid
    end

    it "removing one child does not affect siblings" do
      expect { child1.destroy }.to change { Todo.count }.by(-1)
      expect(parent.reload.dependencies).to contain_exactly(child2)
      expect(Todo.exists?(child2.id)).to be true
    end
  end

  describe "dependencies limit" do
    let!(:parent) { create(:todo) }
    let!(:dep) { build(:todo, parent: parent) }

    context "when parent has less than 10 dependencies" do
      before { create_list(:todo, 9, parent: parent) }

      it "allows creating the 10th dependency" do
        expect(dep).to be_valid
        expect { dep.save! }.to change { parent.dependencies.count }.from(9).to(10)
      end
    end

    context "when parent already has 10 dependencies" do
      before { create_list(:todo, 10, parent: parent) }

      it "prevents creating the 11th dependency" do
        expect(dep).not_to be_valid
        expect(dep.errors[:parent]).to include("cannot have more than 10 dependencies")
      end

      it "allows updating an existing child without changing parent" do
        child = parent.dependencies.first
        child.title = "Updated"

        expect(child).to be_valid
        expect { child.save! }.not_to change { parent.dependencies.count }
      end
    end

    context "when moving a child to another parent" do
      let!(:other_parent) { create(:todo) }
      let!(:child) { create(:todo, parent: parent) }

      it "allows moving to a parent with capacity" do
        create_list(:todo, 9, parent: other_parent)

        child.parent = other_parent
        expect(child).to be_valid
        child.save!

        expect(other_parent.reload.dependencies.count).to eq(10)
        expect(parent.reload.dependencies).to be_empty
      end

      it "blocks moving to a parent that already has 10 dependencies" do
        create_list(:todo, 10, parent: other_parent)

        child.parent = other_parent
        expect(child).not_to be_valid
        expect(child.errors[:parent]).to include("cannot have more than 10 dependencies")
      end
    end
  end

  describe "factory and traits" do
    it "has a valid base factory" do
      expect(build(:todo)).to be_valid
    end

    it "builds with correct statuses via traits" do
      expect(build(:todo, :pending).status).to eq("pending")
      expect(build(:todo, :in_progress).status).to eq("in_progress")
      expect(build(:todo, :completed).status).to eq("completed")
    end

    it "builds with parent via :with_parent" do
      child = build(:todo, :with_parent)
      expect(child.parent).to be_a(Todo)
    end
  end
end
