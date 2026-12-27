require 'openssl'
require 'base64'

module Stream
  class Signer
    @key = nil

    def initialize(key)
      @key = key.to_s
    end

    def self.create_user_token(user_id, payload = {}, api_secret)
      # A token whose user_id is missing or empty is not a user token.
      raise ArgumentError, 'user_id is required' if user_id.to_s.empty?

      # The API reads claim names ignoring case, so 'User_ID' is a second user id.
      other_user_id = payload.keys.any? { |name| name != 'user_id' && name.to_s.casecmp?('user_id') }
      raise ArgumentError, 'extra_data must not set user_id' if other_user_id

      payload['user_id'] = user_id
      JWT.encode(payload, api_secret, 'HS256')
    end

    def self.create_jwt_token(resource, action, api_secret, feed_id = nil, user_id = nil)
      payload = {
        resource: resource,
        action: action
      }
      payload['feed_id'] = feed_id if feed_id
      payload['user_id'] = user_id if user_id

      JWT.encode(payload, api_secret, 'HS256')
    end
  end
end
