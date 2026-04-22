# frozen_string_literal: true

module Qotd
  module GuardianExtensions
    def can_access_qotd?
      return false unless SiteSetting.qotd_enabled
      return false if !authenticated?
      return true if @user.staff?
      allowed_ids = SiteSetting.qotd_allowed_groups_map
      return false if allowed_ids.blank?
      (@user.group_ids & allowed_ids).any?
    end

    def can_edit_qotd_template?
      authenticated? && @user.staff?
    end
  end
end
