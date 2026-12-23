# frozen_string_literal: true

module Priora
  module BG
    class ClientFactory
      def self.with_provider(provider:)
        build(
          Auth::TppSignatureMiddleware.new,
          uri_builder: UriBuilders.provider(
            base_uri: config[:base_uri],
            provider: provider.code
          )
        )
      end

      def self.global
        build(
          Auth::TppSignatureMiddleware.new,
          uri_builder: UriBuilders.global(base_uri: config[:base_uri])
        )
      end

      def self.build(auth, uri_builder:)
        ApiClient::Client.new(
          uri_builder: uri_builder,
          sender: ApiClient::MiddlewareSender.new(
            middlewares: [
              ApiClient::Errors::Middleware.new(error_parser: ErrorParser.new),
              auth,
              ApiClient::Logging::Middleware.new(logger: ApiClient::Logging::ApiRequestLogger.new)
            ],
            sender: ApiClient::Sender.new
          )
        )
      end

      def self.config
        Rails.configuration.salt_edge
      end
    end
  end
end
