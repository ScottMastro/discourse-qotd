# frozen_string_literal: true

module Qotd
  class Engine < ::Rails::Engine
    engine_name Qotd::PLUGIN_NAME
    isolate_namespace Qotd
    config.autoload_paths << File.join(config.root, "lib")
  end
end
