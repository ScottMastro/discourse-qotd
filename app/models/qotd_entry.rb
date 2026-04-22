# frozen_string_literal: true

class QotdEntry < ActiveRecord::Base
  self.table_name = "qotd_entries"

  STATUSES = %w[scheduled published skipped].freeze

  belongs_to :created_by, class_name: "User", optional: true

  validates :scheduled_on, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
  validates :question, presence: true

  scope :upcoming, -> { where("scheduled_on >= ?", Date.today).order(:scheduled_on) }
  scope :due, ->(date = Date.today) { where(scheduled_on: date, status: "scheduled") }

  def self.next_available_date
    last = order(:scheduled_on).last&.scheduled_on
    base = [last, Date.today].compact.max
    base + 1
  end
end
