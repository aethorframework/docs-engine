# frozen_string_literal: true

AethorDocs::Engine.routes.draw do
  root to: "pages#show"
  get "openapi/:version.json", to: "pages#document", as: :document, format: false, constraints: { version: /v\d+/ }
  mount AethorDocs::AssetServer.new, at: "/assets/#{AethorDocs::VERSION}"
end
