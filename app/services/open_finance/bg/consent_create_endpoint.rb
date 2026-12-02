# frozen_string_literal: true

module OpenFinance
  module BG
    class ConsentCreateEndpoint
      include Callable

      # param :redirect_url

      param :provider, default: -> { OpenFinance::Provider.bg }
      param :client, default: -> { ClientFactory.with_provider(provider:) }

      def call
        response = client.post(
          "consents/account-access",
          headers: {
            "Client-Redirect-URI" => "https://examle.com",
            "PSU-IP-Address" => "192.168.13.37"
          },
          body: {
            access: {
              payments: [
                {
                  rights: [ "accountDetails", "balances", "ownerName" ]
                }
              ]
            },
            consentType: "accountList",
            recurringIndicator: true,
            frequencyPerDay: 4,
            validTo: 30.days.from_now.utc.strftime("%Y-%m-%d") # "2026-04-30"
          }
        )

        {
          consent_id: response["consentId"],
          consent_status: response["consentStatus"]
        }
      end
    end
  end
end
