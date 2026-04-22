# frozen_string_literal: true

module Qotd
  class AiSuggester
    class Error < StandardError
    end

    def initialize(user)
      @user = user
    end

    def suggest
      agent_id = SiteSetting.qotd_ai_agent_id.to_i
      raise Error, I18n.t("qotd.ai_not_configured") if agent_id <= 0
      raise Error, I18n.t("qotd.ai_plugin_missing") unless defined?(::DiscourseAi)

      history = recent_history
      prompt = build_prompt(history)
      call_agent(agent_id, prompt)
    end

    private

    def recent_history
      QotdEntry
        .where(status: "published")
        .order(scheduled_on: :desc)
        .limit(SiteSetting.qotd_ai_history_samples.to_i)
        .pluck(:question, :hint)
        .map { |q, h| { question: q, hint: h } }
    end

    def build_prompt(history)
      n = SiteSetting.qotd_ai_suggestions_count.to_i
      <<~PROMPT
        You are proposing new Questions of the Day for a community forum.
        Here are the #{history.size} most recent published QOTDs (newest first):

        #{history.map.with_index { |h, i| "#{i + 1}. question=#{h[:question].inspect} hint=#{h[:hint].inspect}" }.join("\n")}

        Propose #{n} new, creative, non-duplicate QOTDs. For each, give a short
        question and an optional hint. Keep it conversational and readable —
        no code fences, no JSON, just prose the admin will skim.
      PROMPT
    end

    def call_agent(agent_id, prompt)
      agent_klass = ::DiscourseAi::Agents::Agent.find_by(id: agent_id, user: @user)
      raise Error, I18n.t("qotd.ai_not_configured") unless agent_klass

      bot = ::DiscourseAi::Agents::Bot.as(@user, agent: agent_klass.new)
      context =
        ::DiscourseAi::Agents::BotContext.new(
          user: @user,
          messages: [{ type: :user, content: prompt }],
        )

      response = +""
      bot.reply(context) do |partial, _cancel, _placeholder, type|
        response << partial if type.blank?
      end
      response
    end
  end
end
