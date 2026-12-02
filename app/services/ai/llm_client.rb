require "faraday"

module Ai
  class LlmClient
    attr_reader :query, :source_sentence, :sentences

    def self.call(query:, source_sentence:, sentences:)
      new(query: query, source_sentence: source_sentence, sentences: sentences).generate_text_response
    end

    def initialize(query:, source_sentence:, sentences:)
      @query = query
      @source_sentence = source_sentence
      @sentences = sentences
    end


    def generate_text_response
      Rails.cache.fetch("llm_response_#{Digest::MD5.hexdigest(query)}", expires_in: 1.day) do
        response = Ai::RetryPolicy.execute do
          get_response
        end
        handle_response(response)
      end
    end


    def get_response
      Rails.logger.info("Crunching sentences from llm_client...")
      connection.post do |req|
        req.body = {
          model: Ai::Config.llm_model_path,
          messages: build_messages,
          max_tokens: Ai::Config.llm_max_tokens
        }.to_json
      end

    rescue Faraday::ConnectionFailed, Faraday::ServerError, Faraday::TimeoutError => e
      raise Ai::Error::TransientError, e.message
    rescue Faraday::TooManyRequestsError => e
      raise Ai::Error::TransientError, "rate limit reached"
    rescue Faraday::ClientError => e
      raise Ai::Error::ProviderError, e.message
    end

    def handle_response(response)
      unless response.success?
        raise Error::ProviderError, "Unexpected response: #{response.status}"
      end

      content = response.body.dig("choices", 0, "message", "content")

      raise Error::ProviderError, "Response did not contain generated text" if content.blank?

      content.strip
    end

    private

    def build_messages
      [
        {
          role: "system",
          content: source_sentence
        },
        {
          role: "user",
          content: sentences
        }
      ]
    end

    def self.connection
      @connection ||= Faraday.new(Ai::Config.llm_base_url) do |conn|
        conn.request :authorization, :Bearer, ENV["HF_API_KEY"]
        conn.request :json
        # No conn.request :retry here — Ai::RetryPolicy owns retries; stacking both would multiply requests.
        # conn.request :retry
        conn.response :json, content_type: "application/json"
        conn.response :raise_error
        conn.adapter Faraday.default_adapter
      end
    end

    def connection
      self.class.connection
    end
  end
end
