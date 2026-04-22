# frozen_string_literal: true

require "rails_helper"

describe Qotd::EntriesController do
  before { SiteSetting.qotd_enabled = true }

  let(:admin) { Fabricate(:admin) }
  let(:user) { Fabricate(:user) }

  it "forbids anonymous" do
    get "/qotd/list.json"
    expect(response.status).to eq(403).or eq(404)
  end

  it "allows staff" do
    sign_in(admin)
    get "/qotd/list.json"
    expect(response.status).to eq(200)
  end

  it "forbids regular user without group membership" do
    sign_in(user)
    get "/qotd/list.json"
    expect(response.status).to eq(403)
  end

  it "allows members of qotd_allowed_groups" do
    group = Fabricate(:group)
    group.add(user)
    SiteSetting.qotd_allowed_groups = group.id.to_s
    sign_in(user)
    get "/qotd/list.json"
    expect(response.status).to eq(200)
  end

  it "creates an entry" do
    sign_in(admin)
    post "/qotd/entries.json", params: { entry: { title: "t", question: "q", hint: "h" } }
    expect(response.status).to eq(200)
    expect(QotdEntry.count).to eq(1)
  end
end
