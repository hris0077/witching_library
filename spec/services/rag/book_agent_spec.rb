require "rails_helper"

RSpec.describe Rag::BookAgent do
  it "returns an answer and no books when it gives up" do
    tool_call = double(type: :function_call, name: "query", arguments: "{}", call_id: "1")
    response  = double(output: [ tool_call ])
    responses = double(create: response)
    client    = double(OpenAI::Client, responses: responses)

    allow(OpenAI::Client).to receive(:new).and_return(client)
    allow(Rag::Tools::BookSearchToolHandler).to receive(:call).and_return("some books")

    result = described_class.new({ query: "spells" }.to_json).run
    expect(result).to eq("answer" => "Reached max search attempts without a confident answer.", "sources_used" => [])
  end

  it "raises Ai::Error::Transient instead of OpenAI::Error when OpenAi is down" do
    openai_error = OpenAI::Errors::APIConnectionError.new(url: URI("https://api.openai.com"))
    responses = double
    allow(responses).to receive(:create).and_raise(openai_error)
    client = double(responses: responses)
    allow(OpenAI::Client).to receive(:new).and_return(client)

    expect { described_class.new({ query: "spells" }.to_json).run }.to raise_error(Ai::Error::TransientError)
  end
  it "raises Ai::Error::Transient instead of OpenAI::Error when OpenAiError should not be retried" do
    openai_error = OpenAI::Errors::InternalServerError.new(
      url: URI("https://api.openai.com"), status: 500,
      headers: {}, body: nil, request: nil, response: nil
    )
    responses = double
    allow(responses).to receive(:create).and_raise(openai_error)
    client = double(responses: responses)
    allow(OpenAI::Client).to receive(:new).and_return(client)

    expect { described_class.new({ query: "spells" }.to_json).run }.to raise_error(Ai::Error::TransientError)
  end
  it "raises Ai::Error::ProviderError instead of OpenAI::Error when OpenAiError should not be retried" do
    openai_error = OpenAI::Errors::AuthenticationError.new(
      url: URI("https://api.openai.com"), status: 401,
      headers: {}, body: nil, request: nil, response: nil
    )
    responses = double
    allow(responses).to receive(:create).and_raise(openai_error)
    client = double(responses: responses)
    allow(OpenAI::Client).to receive(:new).and_return(client)

    expect { described_class.new({ query: "spells" }.to_json).run }.to raise_error(Ai::Error::ProviderError)
  end
end
