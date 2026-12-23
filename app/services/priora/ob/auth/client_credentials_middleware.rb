# frozen_string_literal: true

module Priora
  module OB
    module Auth
      class ClientCredentialsMiddleware
        attr_reader :credentials, :provider

        def initialize(provider:, credentials: Credentials.default)
          @credentials = credentials
          @provider = provider
        end

        def call(data)
          yield(data.with(headers: data.headers.merge(
            "Authorization" => "Bearer #{create_token}"
          )))
        end

        private

        def create_token
          TokenClientCredentialsEndpoint.call(credentials:, provider:)
        end
      end
    end
  end
end
