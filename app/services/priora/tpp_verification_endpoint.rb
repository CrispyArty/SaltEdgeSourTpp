module Priora
  class TppVerificationEndpoint
    include Callable

    config = Rails.configuration.salt_edge
    CLIENT = ApiClient::Client.new(
      uri_builder: ApiClient::UriBuilders.base(base_uri: config[:base_uri]),
      sender: ApiClient::MiddlewareSender.new(
        middlewares: [
          ApiClient::Auth::AppCredsMiddleware.new(
            app_id: config[:tpp_verifier][:app_id],
            app_secret: config[:tpp_verifier][:app_secret]
          ),
          ApiClient::Logging::Middleware.new(logger: ApiClient::Logging::ApiRequestLogger.new)
        ],
        sender: ApiClient::Sender.new
      )
    )

    param :client, default: CLIENT

    def call
      test_cert = ::File.read(Rails.root.join("storage/certificates/client_signed_certificate.crt").to_s)

      client.post(
        "tpp_verifiers/v2/certificates",
        body: {
          data: {
            certificate: test_cert
          }
        },
      )
    end
  end
end
