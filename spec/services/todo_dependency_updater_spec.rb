require 'rails_helper'

RSpec.describe TodoDependencyUpdater, type: :service do
  describe ".call" do
    it "instantiates and calls the service" do
      todo = create(:todo)
      service = instance_double(described_class)

      expect(described_class).to receive(:new).with(todo).and_return(service)
      expect(service).to receive(:call)

      described_class.call(todo)
    end
  end

  describe "#call" do
    let!(:todo) { create(:todo, due_date: Date.new(2025, 1, 10)) }
    let!(:dep1) { create(:todo, due_date: Date.new(2025, 1, 11)) }
    let!(:dep2) { create(:todo, due_date: Date.new(2025, 1, 12)) }
    let(:service) { described_class.new(todo) }

    before do
      todo.dependencies << dep1
      todo.dependencies << dep2
    end

    context "when todo dont have any dependency" do
      it "dont update" do
        todo = create(:todo)
        service = described_class.new(todo)

        expect(todo.dependencies).to be_empty
        expect_any_instance_of(Todo).not_to receive(:update!)

        service.call
      end
    end

    context "when there are dependencies" do
      it "updates each dependency with the correct delta" do
        todo.assign_attributes(due_date: Date.new(2025, 1, 15))
        allow(todo).to receive(:due_date_before_last_save).and_return(Date.new(2025, 1, 10))

        expect(dep1).to receive(:update!).with(due_date: dep1.due_date + 5)
        expect(dep2).to receive(:update!).with(due_date: dep2.due_date + 5)

        service.call
      end
    end
  end

  describe "#date_difference" do
    let(:todo) { build(:todo, due_date: Date.new(2025, 1, 20)) }
    let(:service) { described_class.new(todo) }

    it "returns the delta when both dates exist" do
      allow(todo).to receive(:due_date_before_last_save).and_return(Date.new(2025, 1, 15))
      expect(service.send(:date_difference)).to eq(5)
    end

    it "returns 0 if due_date is nil" do
      todo.due_date = nil
      allow(todo).to receive(:due_date_before_last_save).and_return(Date.new(2025, 1, 15))
      expect(service.send(:date_difference)).to eq(0)
    end

    it "returns 0 if due_date_before_last_save is nil" do
      allow(todo).to receive(:due_date_before_last_save).and_return(nil)
      expect(service.send(:date_difference)).to eq(0)
    end
  end
end
