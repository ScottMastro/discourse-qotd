# frozen_string_literal: true

module Qotd
  class EntriesController < ::ApplicationController
    requires_plugin Qotd::PLUGIN_NAME

    before_action :ensure_logged_in
    before_action :ensure_can_access, except: [:show_page]

    def show_page
      head :ok
    end

    def index
      entries = QotdEntry.order(:scheduled_on).all
      render json: {
               entries:
                 ActiveModel::ArraySerializer.new(
                   entries,
                   each_serializer: QotdEntrySerializer,
                 ).as_json,
               template: SiteSetting.qotd_template,
               title_template: SiteSetting.qotd_title_template,
               can_edit_template: guardian.can_edit_qotd_template?,
               settings: {
                 post_time: SiteSetting.qotd_post_time,
                 category_id: SiteSetting.qotd_category_id.presence&.to_i,
                 default_tags: SiteSetting.qotd_default_tags.to_s.split("|").reject(&:blank?),
               },
             }
    end

    def create
      attrs = entry_params
      attrs[:scheduled_on] ||= QotdEntry.next_available_date
      attrs[:created_by_id] = current_user.id
      entry = QotdEntry.create!(attrs)
      render json: QotdEntrySerializer.new(entry).as_json
    rescue ActiveRecord::RecordInvalid => e
      render_json_error(e.record.errors.full_messages, status: 422)
    end

    def update
      entry = QotdEntry.find(params[:id])
      entry.update!(entry_params)
      render json: QotdEntrySerializer.new(entry).as_json
    rescue ActiveRecord::RecordInvalid => e
      render_json_error(e.record.errors.full_messages, status: 422)
    end

    def destroy
      QotdEntry.find(params[:id]).destroy!
      render json: { ok: true }
    end

    def reorder
      entry = QotdEntry.find(params[:id])
      new_position = params.require(:new_position).to_i
      shift_to(entry, new_position)
      render json: { ok: true }
    end

    def fire_now
      entry = QotdEntry.find(params[:id])
      entry.update!(scheduled_on: Date.today) if entry.scheduled_on != Date.today
      result = Qotd::Poster.new(entry).post!
      render json: { ok: true, topic_id: result.topic_id }
    rescue => e
      render_json_error(e.message)
    end

    def suggest
      text = Qotd::AiSuggester.new(current_user).suggest
      render json: { text: text }
    rescue Qotd::AiSuggester::Error => e
      render_json_error(e.message, status: 422)
    end

    def update_template
      raise Discourse::InvalidAccess unless guardian.can_edit_qotd_template?
      SiteSetting.qotd_template = params[:template].to_s if params.key?(:template)
      SiteSetting.qotd_title_template = params[:title_template].to_s if params.key?(:title_template)
      render json: { ok: true }
    end

    def update_settings
      raise Discourse::InvalidAccess unless guardian.can_edit_qotd_template?
      SiteSetting.qotd_post_time = params[:post_time].to_s if params.key?(:post_time)
      SiteSetting.qotd_category_id = params[:category_id].to_s if params.key?(:category_id)
      if params.key?(:default_tags)
        tags = Array(params[:default_tags]).reject(&:blank?).join("|")
        SiteSetting.qotd_default_tags = tags
      end
      render json: { ok: true }
    end

    private

    def entry_params
      (params[:entry] || ActionController::Parameters.new)
        .permit(:scheduled_on, :question, :hint)
        .to_h
        .symbolize_keys
    end

    def ensure_can_access
      raise Discourse::InvalidAccess.new("qotd") unless guardian.can_access_qotd?
    end

    def shift_to(entry, new_position)
      ids = QotdEntry.order(:scheduled_on).pluck(:id)
      ids.delete(entry.id)
      new_position = new_position.clamp(0, ids.size)
      ids.insert(new_position, entry.id)

      QotdEntry.transaction do
        base = Date.today
        # two-pass to avoid unique index collisions
        QotdEntry.where(id: ids).update_all("scheduled_on = scheduled_on + interval '10000 days'")
        ids.each_with_index do |id, idx|
          QotdEntry.where(id: id).update_all(scheduled_on: base + idx)
        end
      end
    end
  end
end
