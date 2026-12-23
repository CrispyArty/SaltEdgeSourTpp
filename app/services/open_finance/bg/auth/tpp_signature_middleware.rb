# frozen_string_literal: true

module OpenFinance
  module BG
    module Auth
      class DetachedJws < JWT::Token
        def encoded_payload = payload
      end

      class TppSignatureMiddleware
        attr_reader :cert, :private_key

        def initialize(credentials: ::Priora::CertCredentials.qseal)
          @private_key = credentials.private_key
          @cert = credentials.cert
        end

        def call(data)
          request_id = SecureRandom.uuid
          body_digest = digest(data.body || "")

          yield(data.with(headers: data.headers.merge(
            "Accept" => "application/json",
            "X-Request-ID" => request_id,
            "Digest" => body_digest,
            "x-jws-signature" => jws_signature(data.method, URI(data.url).path, request_id, body_digest)
          )))
        end

        private

        def jws_signature(method, path, request_id, digest)
          header = {
            typ: "JOSE",
            b64: false,
            crit: %w[b64 sigT sigD],
            alg: "RS256",
            x5c: [ Base64.strict_encode64(cert.to_pem) ],
            aud: "#{method.upcase} #{path.sub(%r{\A.*?(?=/v2/)}, "")}",
            sigT: Time.now.utc.iso8601,
            sigD: {
              pars: [ "x-request-id", "digest" ],
              mId: "http://uri.etsi.org/19182/HttpHeaders"
            }
          }

          payload = "x-request-id: #{request_id}\ndigest: #{digest}"
          token = DetachedJws.new(payload: payload, header: header)
          token.sign!(key: private_key, algorithm: "RS256")
          token.detach_payload!
          token.jwt
        end

        def digest(body)
          digest = OpenSSL::Digest.new("SHA256")
          hash = digest.digest(body)
          "SHA-256=#{Base64.strict_encode64(hash)}"
        end
      end
    end
  end
end
