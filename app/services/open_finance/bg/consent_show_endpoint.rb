# frozen_string_literal: true

module OpenFinance
  module BG
    class ConsentShowEndpoint
      include Callable

      param :consent_id
      param :provider, default: -> { OpenFinance::Provider.bg }
      param :client, default: -> { ClientFactory.with_provider(provider:) }

      def call
        response = client.get("consents/#{consent_id}")

        {
          consent_status: response["consentStatus"],
          sca_redirect_link: response.dig("_links", "scaRedirect", "href")
        }
      end
    end
  end
end
