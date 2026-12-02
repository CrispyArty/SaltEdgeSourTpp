# frozen_string_literal: true

module OpenFinance
  module BG
    module UriBuilders
      def self.provider(base_uri:, provider:)
        ApiClient::UriBuilders::Template.new(
          pattern: "#{base_uri}/#{provider}/api/v2/%{endpoint}"
        )
      end
    end
  end
end
