# frozen_string_literal: true

# name: discourse-qotd
# about: Schedule and publish a daily Question of the Day.
# version: 1.3
# authors: Scott Mastromatteo
# url: https://github.com/ScottMastro/discourse-qotd

enabled_site_setting :qotd_enabled

register_asset "stylesheets/qotd.scss"

%w[bolt wand-magic-sparkles trash-can arrow-up arrow-down plus check circle-question].each do |i|
  register_svg_icon(i)
end

module ::Qotd
  PLUGIN_NAME = "discourse-qotd"
end

require_relative "lib/qotd/engine"

after_initialize do
  require_relative "lib/qotd/guardian_extensions"
  require_relative "lib/qotd/poster"
  require_relative "lib/qotd/ai_suggester"
  require_relative "app/jobs/scheduled/publish_qotd"

  reloadable_patch { Guardian.prepend(Qotd::GuardianExtensions) }

  add_to_serializer(:current_user, :can_access_qotd) { scope.can_access_qotd? }
end
