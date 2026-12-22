class OBApiTokenAuthAdapter
  def initialize(record) = @record = record

  delegate :expired?, :access_token, to: :@record

  def refresh!
    @record.update!(
      Priora::OB::TokenRefreshEndpoint.call(
        refresh_token: @record.refresh_token,
        provider: Priora::Provider.new(code: @record.ob_consent.provider_code)
      ).attributes.compact
    )
  end
end
