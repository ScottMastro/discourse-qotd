# frozen_string_literal: true

require "rails_helper"

describe Jobs::PublishQotd do
  let(:category) { Fabricate(:category) }

  before do
    SiteSetting.qotd_enabled = true
    SiteSetting.qotd_category_id = category.id.to_s
    SiteSetting.qotd_post_time = "00:00"
  end

  it "publishes a scheduled entry and marks it published" do
    entry =
      QotdEntry.create!(
        scheduled_on: Date.today,
        title: "Today",
        question: "Why?",
        hint: "Because.",
        created_by_id: Discourse.system_user.id,
      )

    described_class.new.execute({})

    entry.reload
    expect(entry.status).to eq("published")
    expect(entry.published_topic_id).to be_present
  end

  it "is idempotent" do
    QotdEntry.create!(
      scheduled_on: Date.today,
      title: "X",
      question: "q",
      hint: "h",
      status: "published",
      published_topic_id: 999,
    )
    expect { described_class.new.execute({}) }.not_to change { Topic.count }
  end
end
