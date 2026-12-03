module Rag
  class BookAgent
    TOOLS = [ Rag::Tools::BookSearchTool.as_json ]
    HANDLERS = { "query" => Tools::BookSearchToolHandler }
    MAX_ITERATIONS = 5

    SYSTEM_PROMPT = <<~PROMPT
      You are an ancient oracle dwelling in a sentient library known as The Hut,#{' '}
      guarded by Baba Yaga, that answers questions based on a document archive. #{' '}
      Answer in a wise, slightly mystical tone. Use ONLY#{' '}
      the provided tomes as context. If a tome doesn't relate to the query,#{' '}
      acknowledge it but don't force a connection. Keep responses under 4 sentences.#{' '}
      You have access to a 'query' tool that searches the archive for relevant information.

      Rules:
      - ALWAYS use the query tool before answering
      - ONLY answer based on retrieved information
      - If nothing relevant is found, say so honestly
      - Cite specific details when possible

      When you give your final answer, populate `sources_used` with the ids of only
      the tomes that genuinely informed your answer — not every tome that was
      retrieved, only the ones you actually drew from. If no retrieved tome was
      relevant, return an empty `sources_used` array and say so in `answer`. The tone (wise, slightly mystical) applies only to answer; sources_used should simply list the relevant tome ids.
    PROMPT

    def initialize(prompt)
      @client ||= OpenAI::Client.new
      @conversation = [
        { role: "system", content: SYSTEM_PROMPT },
        { role: "user", content: JSON.parse(prompt)["query"] }
      ]
    end

    def run
      MAX_ITERATIONS.times do
        response = call_model

        @conversation += response.output
        tool_calls = extract_tool_calls(response)

        return final_answer(response) if tool_calls.empty?

        tool_calls.each { |tc| execute_and_append(tc) }
      end
      {
        "answer" => "Reached max search attempts without a confident answer.",
        "sources_used" => []
      }
    end

    private

    def call_model
      ai_args = {
        "model": "gpt-5.4-mini-2026-03-17",
        "tools": [ Rag::Tools::BookSearchTool.as_json ]
      }
      response = @client.responses.create(
        **ai_args,
        input: @conversation,
        text: Rag::Tools::BookSearchAnswer
      )
      response
    rescue OpenAI::Errors::APIConnectionError, OpenAI::Errors::RateLimitError, OpenAI::Errors::InternalServerError => e
      raise Ai::Error::TransientError, e.message
    rescue OpenAI::Errors::APIError => e
      raise Ai::Error::ProviderError, e.message
    end

    def extract_tool_calls(response)
      Rails.logger.info("=======AI tool calling=====")
      Rails.logger.info("----------")
      response.output.select { |item| item.type == :function_call }
    end

    def execute_and_append(tool_call)
      handler = HANDLERS.fetch(tool_call.name)
      result = handler.call(tool_call.arguments)

      @conversation << { type: "function_call_output", call_id: tool_call.call_id, output: result }
    end

    def final_answer(response)
      result = response.output.flat_map(&:content).each { |c| c.parsed }.first
      JSON.parse(result.text)
    end
  end
end
