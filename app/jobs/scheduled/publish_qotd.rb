# frozen_string_literal: true

module Jobs
  class PublishQotd < ::Jobs::Scheduled
    every 5.minutes

    def execute(_args)
      return unless SiteSetting.qotd_enabled
      return unless time_reached?

      entry = QotdEntry.due(Date.today).order(:scheduled_on).first
      return unless entry

      Qotd::Poster.new(entry).post!
    rescue => e
      Rails.logger.warn("PublishQotd failed: #{e.class}: #{e.message}")
    end

    def time_reached?
      target = SiteSetting.qotd_post_time.to_s
      return true if target.blank?
      hh, mm = target.split(":").map(&:to_i)
      now = Time.zone.now
      (now.hour > hh) || (now.hour == hh && now.min >= mm)
    end
  end
end
