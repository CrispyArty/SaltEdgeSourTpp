# frozen_string_literal: true

module OpenFinance
  module BG
    class AccountsEndpoint
      include Callable

      param :consent_id
      param :provider, default: -> { SaltEdge::Provider.new(code: "yeepay_eu_sandbox") }
      param :client, default: -> { ClientFactory.with_provider(provider:) }

      def call
        data = client.get(
          "accounts",
          headers: { "Consent-Id" => consent_id },
        )

        data
        # data.with_indifferent_access
      end
    end
  end
end
