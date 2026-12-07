# frozen_string_literal: true

module OpenFinance
  module BG
    class ConsentCreateEndpoint
      include Callable

      # param :redirect_url

      param :provider, default: -> { SaltEdge::Provider.new(code: "neema_sandbox") }
      param :client, default: -> { ClientFactory.with_provider(provider:) }

      def call
        response = client.post(
          "consents/account-access",
          headers: {
            "Client-Redirect-URI" => "https://example.com",
            "PSU-IP-Address" => "192.168.13.37"
          },
          body: {
            access: {
              payments: [
                {
                  rights: [ "accountDetails", "balances", "transactions" ]
                }
              ]
            },
            consentType: "aspspManaged",
            recurringIndicator: true,
            frequencyPerDay: 4,
            validTo: 30.days.from_now.utc.strftime("%Y-%m-%d") # "2026-04-30"
          }
        )

        # {
        #   consent_id: response["consentId"],
        #   consent_status: response["consentStatus"]
        # }
        response
      end
    end
  end
end
