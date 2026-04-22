# frozen_string_literal: true

class QotdEntrySerializer < ApplicationSerializer
  attributes :id,
             :scheduled_on,
             :question,
             :hint,
             :status,
             :published_topic_id,
             :created_by_id,
             :created_at,
             :updated_at
end
