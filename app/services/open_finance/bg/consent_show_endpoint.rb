# frozen_string_literal: true

module OpenFinance
  module BG
    class ConsentShowEndpoint
      include Callable

      param :consent_id
      param :provider, default: -> { SaltEdge::Provider.new(code: "neema_sandbox") }
      param :client, default: -> { ClientFactory.with_provider(provider:) }

      def call
        response = client.get("consents/account-access/#{consent_id}")
        response
      end
    end
  end
end
