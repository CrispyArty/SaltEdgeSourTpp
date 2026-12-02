# frozen_string_literal: true

module SaltEdge
  module BG
    class ClientFactory
      def self.with_provider(provider:)
        build(
          Auth::TppSignatureAuth.new,
          uri_builder: UriBuilders.provider(
            base_uri: config[:base_uri],
            provider: provider.code
          )
        )
      end

      def self.global
        build(
          Auth::TppSignatureAuth.new,
          uri_builder: UriBuilders.global(base_uri: config[:base_uri])
        )
      end

      def self.build(auth, uri_builder:)
        ApiClient::Client.new(
          uri_builder: uri_builder,
          sender: ApiClient::SenderChain.new([
            ApiClient::Errors::Sender.new(error_parser: ErrorParser.new),
            auth,
            ApiClient::Logging::Sender.new(logger: ApiClient::Logging::ApiRequestLogger.new),
            ApiClient::Sender.new
          ])
        )
      end

      def self.config
        Rails.configuration.salt_edge
      end
    end
  end
end
