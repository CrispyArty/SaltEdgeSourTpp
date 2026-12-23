# frozen_string_literal: true

module Priora
  module OB
    module Auth
      class AccessTokenMiddleware
        def initialize(token_provider:)
          @token_provider = token_provider
        end

        def call(data)
          @token_provider.refresh! if @token_provider.expired?

          yield(data.with(headers: data.headers.merge(
            "Authorization" => "Bearer #{@token_provider.access_token}"
          )))
        end
      end
    end
  end
end
