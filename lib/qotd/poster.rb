# frozen_string_literal: true

module Qotd
  class Poster
    PLACEHOLDERS = %w[question hint].freeze

    def initialize(entry)
      @entry = entry
    end

    def post!
      raise "already published" if @entry.status == "published"

      category_id = SiteSetting.qotd_category_id.presence&.to_i
      raise "qotd_category_id not configured" if category_id.blank?

      tags = SiteSetting.qotd_default_tags.to_s.split("|").reject(&:blank?)

      user = poster_user

      result =
        PostCreator.create!(
          user,
          title: render_title,
          raw: render_body,
          category: category_id,
          tags: tags,
          skip_validations: false,
        )

      @entry.update!(status: "published", published_topic_id: result.topic_id)
      result
    end

    def render_title
      substitute(SiteSetting.qotd_title_template.to_s).strip
    end

    def render_body
      substitute(SiteSetting.qotd_template.to_s)
    end

    private

    def substitute(template)
      PLACEHOLDERS.reduce(template) do |acc, key|
        acc.gsub("{{#{key}}}", @entry.public_send(key).to_s)
      end
    end

    def poster_user
      User.find_by(id: @entry.created_by_id) || Discourse.system_user
    end
  end
end
