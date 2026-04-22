# frozen_string_literal: true

class CreateQotdEntries < ActiveRecord::Migration[7.0]
  def change
    create_table :qotd_entries do |t|
      t.date :scheduled_on, null: false
      t.text :question, null: false, default: ""
      t.text :hint, null: false, default: ""
      t.string :status, null: false, default: "scheduled"
      t.integer :published_topic_id
      t.integer :created_by_id
      t.timestamps
    end
    add_index :qotd_entries, :scheduled_on, unique: true
    add_index :qotd_entries, :status
  end
end
