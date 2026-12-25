# frozen_string_literal: true

require "active_support/security_utils"

module AethorDocs
  module Access
    # Who may read the page, by the app's environment: anyone in development and test; with HTTP basic in staging,
    # when `DOCS_BASIC_AUTH_USER` and `DOCS_BASIC_AUTH_PASSWORD` are set (else nobody); nobody in production.
    # Nobody means a 404, so a production app does not even say it has the page.
    #
    # An access policy is anything that answers `call(controller)`; it lets the request through by returning, or
    # stops it by rendering (`controller.head(:not_found)`) or asking for credentials.
    class Environment
      USER = "DOCS_BASIC_AUTH_USER"
      PASSWORD = "DOCS_BASIC_AUTH_PASSWORD"
      REALM = "API docs"

      # @param environment [#call] the app's environment (`Rails.env` by default)
      # @param env [#fetch] where the credentials are (`ENV` by default)
      def initialize(environment: -> { Rails.env }, env: ENV)
        @environment = environment
        @env = env
      end

      # @param controller [ActionController::Base]
      # @return [void]
      def call(controller)
        case decision
        when :hide then controller.head(:not_found)
        when :ask then authenticate(controller)
        end
      end

      private

      # @return [Symbol] :open, :ask (for the credentials) or :hide
      def decision
        environment = @environment.call.to_s
        return :hide if environment == "production"
        return :open unless environment == "staging"

        credentials.any?(&:empty?) ? :hide : :ask
      end

      def credentials
        [@env.fetch(USER, "").to_s, @env.fetch(PASSWORD, "").to_s]
      end

      def authenticate(controller)
        user, password = credentials
        controller.authenticate_or_request_with_http_basic(REALM) do |given_user, given_password|
          user_ok = ActiveSupport::SecurityUtils.secure_compare(given_user, user)
          password_ok = ActiveSupport::SecurityUtils.secure_compare(given_password, password)
          user_ok & password_ok
        end
      end
    end
  end
end
