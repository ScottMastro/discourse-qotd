# frozen_string_literal: true

Qotd::Engine.routes.draw do
  get "/qotd" => "entries#show_page"
  get "/qotd/list" => "entries#index"
  post "/qotd/entries" => "entries#create"
  put "/qotd/entries/:id" => "entries#update"
  delete "/qotd/entries/:id" => "entries#destroy"
  put "/qotd/entries/:id/reorder" => "entries#reorder"
  post "/qotd/entries/:id/fire_now" => "entries#fire_now"
  post "/qotd/suggest" => "entries#suggest"
  put "/qotd/template" => "entries#update_template"
  put "/qotd/settings" => "entries#update_settings"
end

Discourse::Application.routes.append { mount ::Qotd::Engine, at: "/" }
