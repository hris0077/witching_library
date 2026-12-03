require "rails_helper"

RSpec.describe Rag::BookAgent do
  it "returns an answer and no books when it gives up" do
    # 1. Prepare: a model that always asks for another search
    tool_call = double(type: :function_call, name: "query", arguments: "{}", call_id: "1")
    response  = double(output: [ tool_call ])
    responses = double(create: response)
    client    = double(OpenAI::Client, responses: responses)

    allow(OpenAI::Client).to receive(:new).and_return(client)
    allow(Rag::Tools::BookSearchToolHandler).to receive(:call).and_return("some books")

    # 2. Act
    result = described_class.new({ query: "spells" }.to_json).run

    # 3. Check: the same shape as a normal answer
    expect(result).to eq("answer" => "Reached max search attempts without a confident answer.", "sources_used" => [])
  end
end
