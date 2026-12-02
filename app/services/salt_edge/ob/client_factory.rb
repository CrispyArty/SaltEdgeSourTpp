# frozen_string_literal: true

module SaltEdge
  module OB
    class ClientFactory
      def self.base
        build(
          UriBuilders.base(base_uri: config[:base_uri])
        )
      end

      def self.authorized(token_provider:, provider:)
        build(
          UriBuilders.provider(base_uri: config[:base_uri], provider: provider.code),
          auth: Auth::AccessTokenAuth.new(token_provider: token_provider)
        )
      end

      def self.client_token_auth(provider:)
        build(
          UriBuilders.provider(base_uri: config[:base_uri], provider: provider.code),
          auth: Auth::ClientCredentialsAuth.new(provider: provider)
        )
      end

      def self.oidc(provider:)
        build(
          UriBuilders.oidc(base_uri: config[:base_uri], provider: provider.code),
          error_parser: ErrorParsers::Oidc.new
        )
      end

      def self.build(uri_builder, auth: nil, error_parser: ErrorParsers::OpenBanking.new)
        ApiClient::Client.new(
          uri_builder: uri_builder,
          sender: ApiClient::SenderChain.new([
            ApiClient::Errors::Sender.new(error_parser: error_parser),
            auth,
            ApiClient::Logging::Sender.new(logger: ApiClient::Logging::ApiRequestLogger.new),
            ApiClient::Sender.new
          ].compact)
        )
      end

      def self.config
        Rails.configuration.salt_edge
      end
    end
  end
end
