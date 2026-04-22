# frozen_string_literal: true

require "rails_helper"

describe QotdEntry do
  it "requires a unique scheduled_on" do
    QotdEntry.create!(scheduled_on: Date.today + 1, title: "a", question: "q", hint: "h")
    dup = QotdEntry.new(scheduled_on: Date.today + 1, title: "b", question: "q2", hint: "h2")
    expect(dup).not_to be_valid
  end

  describe ".next_available_date" do
    it "returns tomorrow when empty" do
      expect(QotdEntry.next_available_date).to eq(Date.today + 1)
    end

    it "returns day after the latest entry" do
      QotdEntry.create!(scheduled_on: Date.today + 5, title: "x", question: "q", hint: "h")
      expect(QotdEntry.next_available_date).to eq(Date.today + 6)
    end
  end
end
